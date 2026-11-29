import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/contact.dart';
import 'api_client.dart';
import 'contact_repository.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  Future<Database>? _database;

  Future<Database> get database => _database ??= _openDatabase();

  Future<Database> _openDatabase() async {
    final directory = await getDatabasesPath();
    return openDatabase(
      join(directory, 'contacts.db'),
      version: 3,
      onCreate: (db, version) => _createOfflineTable(db),
      onUpgrade: (db, oldVersion, newVersion) async {
        await _createOfflineTable(db);
        if (oldVersion < 3) {
          await db.execute(
            'ALTER TABLE offline_contacts ADD COLUMN photo_data TEXT',
          );
        }
      },
    );
  }

  Future<void> _createOfflineTable(Database db) => db.execute(
    'CREATE TABLE IF NOT EXISTS offline_contacts('
    'local_id INTEGER PRIMARY KEY AUTOINCREMENT, '
    'server_id INTEGER, '
    'account_id TEXT NOT NULL, '
    'nom TEXT NOT NULL, '
    'prenom TEXT NOT NULL, '
    'telephone TEXT NOT NULL, '
    'email TEXT, '
    'photo_data TEXT, '
    'is_favorite INTEGER NOT NULL DEFAULT 0, '
    'created_at TEXT NOT NULL, '
    'updated_at TEXT NOT NULL, '
    "sync_state TEXT NOT NULL DEFAULT 'synced', "
    'is_deleted INTEGER NOT NULL DEFAULT 0, '
    'UNIQUE(account_id, server_id), '
    'UNIQUE(account_id, telephone))',
  );
}

class PendingContact {
  const PendingContact({
    required this.localId,
    required this.state,
    required this.contact,
  });

  final int localId;
  final String state;
  final Contact contact;
}

class SqliteRepository implements ContactRepository {
  factory SqliteRepository(
    Database database, {
    required Future<String> Function() accountKey,
  }) => SqliteRepository._(database, accountKey);

  SqliteRepository._(this._database, this._accountKey);

  final Database _database;
  final Future<String> Function() _accountKey;

  @override
  Future<List<Contact>> lister() async {
    final accountId = await _accountKey();
    final rows = await _database.query(
      'offline_contacts',
      where: 'account_id = ? AND is_deleted = 0',
      whereArgs: [accountId],
      orderBy: 'nom COLLATE NOCASE, prenom COLLATE NOCASE',
    );
    return rows.map(_fromRow).toList();
  }

  @override
  Future<Contact> ajouter(Contact contact) async {
    final accountId = await _accountKey();
    final now = DateTime.now().toUtc();
    final stamped = contact.copyWith(
      createdAt: contact.createdAt ?? now,
      updatedAt: contact.updatedAt ?? now,
    );
    try {
      final localId = await _database.insert(
        'offline_contacts',
        _values(stamped, accountId, syncState: 'create'),
      );
      return stamped.copyWith(id: -localId);
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw const ApiException('Ce numéro de téléphone existe déjà.');
      }
      rethrow;
    }
  }

  @override
  Future<Contact> modifier(Contact contact) async {
    final accountId = await _accountKey();
    final row = await _findRow(accountId, contact.id);
    if (row == null) throw const ApiException('Contact introuvable.');
    final current = _fromRow(row);
    if (row['sync_state'] == 'delete') {
      throw const ApiException('Ce contact est en attente de suppression.');
    }

    final updated = contact.copyWith(
      id: current.id,
      createdAt: current.createdAt,
      updatedAt: DateTime.now().toUtc(),
    );
    final syncState = row['sync_state'] == 'create' ? 'create' : 'update';
    try {
      await _database.update(
        'offline_contacts',
        {
          ..._values(updated, accountId, syncState: syncState),
          'server_id': current.id != null && current.id! > 0
              ? current.id
              : null,
        },
        where: 'local_id = ? AND account_id = ?',
        whereArgs: [row['local_id'], accountId],
      );
      return updated;
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw const ApiException('Ce numéro de téléphone existe déjà.');
      }
      rethrow;
    }
  }

  @override
  Future<void> supprimer(int id) async {
    final accountId = await _accountKey();
    final row = await _findRow(accountId, id);
    if (row == null) return;
    if (row['sync_state'] == 'create' || row['server_id'] == null) {
      await _database.delete(
        'offline_contacts',
        where: 'local_id = ? AND account_id = ?',
        whereArgs: [row['local_id'], accountId],
      );
      return;
    }
    await _database.update(
      'offline_contacts',
      {'sync_state': 'delete', 'is_deleted': 1},
      where: 'local_id = ? AND account_id = ?',
      whereArgs: [row['local_id'], accountId],
    );
  }

  Future<List<PendingContact>> pending() async {
    final accountId = await _accountKey();
    final rows = await _database.query(
      'offline_contacts',
      where: "account_id = ? AND sync_state != 'synced'",
      whereArgs: [accountId],
      orderBy: 'updated_at',
    );
    return rows
        .map(
          (row) => PendingContact(
            localId: row['local_id'] as int,
            state: row['sync_state'] as String,
            contact: _fromRow(row),
          ),
        )
        .toList();
  }

  Future<void> markSynced(int localId, Contact remoteContact) async {
    final accountId = await _accountKey();
    final rows = await _database.query(
      'offline_contacts',
      columns: ['photo_data'],
      where: 'local_id = ? AND account_id = ?',
      whereArgs: [localId, accountId],
      limit: 1,
    );
    final localPhoto = rows.isEmpty
        ? null
        : rows.first['photo_data'] as String?;
    final syncedContact = remoteContact.copyWith(photoData: localPhoto);
    await _database.update(
      'offline_contacts',
      {
        ..._values(syncedContact, accountId, syncState: 'synced'),
        'server_id': remoteContact.id,
        'is_deleted': 0,
      },
      where: 'local_id = ? AND account_id = ?',
      whereArgs: [localId, accountId],
    );
  }

  Future<void> insertRemote(Contact contact) async {
    final accountId = await _accountKey();
    final now = DateTime.now().toUtc();
    final remote = contact.copyWith(
      createdAt: contact.createdAt ?? now,
      updatedAt: contact.updatedAt ?? contact.createdAt ?? now,
    );
    await _database.insert('offline_contacts', {
      ..._values(remote, accountId, syncState: 'synced'),
      'server_id': remote.id,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> mergeRemote(Contact contact) async {
    final accountId = await _accountKey();
    final row = await _findRow(accountId, contact.id);
    if (row == null) {
      await insertRemote(contact);
      return;
    }
    if (row['sync_state'] != 'synced') return;
    await replaceWithRemote(row['local_id'] as int, contact);
  }

  Future<void> replaceWithRemote(int localId, Contact remoteContact) async {
    final accountId = await _accountKey();
    final rows = await _database.query(
      'offline_contacts',
      columns: ['photo_data'],
      where: 'local_id = ? AND account_id = ?',
      whereArgs: [localId, accountId],
      limit: 1,
    );
    final localPhoto = rows.isEmpty
        ? null
        : rows.first['photo_data'] as String?;
    final now = DateTime.now().toUtc();
    final remote = remoteContact.copyWith(
      createdAt: remoteContact.createdAt ?? now,
      updatedAt: remoteContact.updatedAt ?? now,
      photoData: localPhoto,
    );
    await _database.update(
      'offline_contacts',
      {
        ..._values(remote, accountId, syncState: 'synced'),
        'server_id': remote.id,
        'is_deleted': 0,
      },
      where: 'local_id = ? AND account_id = ?',
      whereArgs: [localId, accountId],
    );
  }

  Future<void> removeLocal(int localId) async {
    final accountId = await _accountKey();
    await _database.delete(
      'offline_contacts',
      where: 'local_id = ? AND account_id = ?',
      whereArgs: [localId, accountId],
    );
  }

  Future<void> removeSyncedContactsMissingFrom(Set<int> serverIds) async {
    final accountId = await _accountKey();
    final rows = await _database.query(
      'offline_contacts',
      columns: ['local_id', 'server_id'],
      where: "account_id = ? AND sync_state = 'synced'",
      whereArgs: [accountId],
    );
    for (final row in rows) {
      final serverId = row['server_id'] as int?;
      if (serverId != null && !serverIds.contains(serverId)) {
        await removeLocal(row['local_id'] as int);
      }
    }
  }

  Future<Map<String, Object?>?> _findRow(String accountId, int? id) async {
    if (id == null) return null;
    final rows = await _database.query(
      'offline_contacts',
      where: id > 0
          ? 'account_id = ? AND server_id = ?'
          : 'account_id = ? AND local_id = ?',
      whereArgs: [accountId, id > 0 ? id : -id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Map<String, Object?> _values(
    Contact contact,
    String accountId, {
    required String syncState,
  }) => {
    'account_id': accountId,
    'nom': contact.nom,
    'prenom': contact.prenom,
    'telephone': contact.telephone,
    'email': contact.email,
    'photo_data': contact.photoData,
    'is_favorite': contact.isFavorite ? 1 : 0,
    'created_at': (contact.createdAt ?? DateTime.now())
        .toUtc()
        .toIso8601String(),
    'updated_at': (contact.updatedAt ?? DateTime.now())
        .toUtc()
        .toIso8601String(),
    'sync_state': syncState,
  };

  Contact _fromRow(Map<String, Object?> row) {
    final serverId = row['server_id'] as int?;
    final localId = row['local_id'] as int;
    return Contact(
      id: serverId ?? -localId,
      nom: row['nom'] as String,
      prenom: row['prenom'] as String,
      telephone: row['telephone'] as String,
      email: row['email'] as String?,
      photoData: row['photo_data'] as String?,
      isFavorite: row['is_favorite'] == 1,
      createdAt: DateTime.tryParse(row['created_at'] as String),
      updatedAt: DateTime.tryParse(row['updated_at'] as String),
    );
  }
}
