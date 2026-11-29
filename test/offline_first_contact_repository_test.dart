import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mon_repertoire/models/contact.dart';
import 'package:mon_repertoire/services/api_client.dart';
import 'package:mon_repertoire/services/offline_first_contact_repository.dart';
import 'package:mon_repertoire/services/rest_repository.dart';
import 'package:mon_repertoire/services/sqlite_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _offlineContactsSchema = '''
CREATE TABLE offline_contacts(
  local_id INTEGER PRIMARY KEY AUTOINCREMENT,
  server_id INTEGER,
  account_id TEXT NOT NULL,
  nom TEXT NOT NULL,
  prenom TEXT NOT NULL,
  telephone TEXT NOT NULL,
  email TEXT,
  photo_data TEXT,
  is_favorite INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  sync_state TEXT NOT NULL DEFAULT 'synced',
  is_deleted INTEGER NOT NULL DEFAULT 0,
  UNIQUE(account_id, server_id),
  UNIQUE(account_id, telephone)
)
''';

void main() {
  late Database database;
  late _FakeServer server;
  late OfflineFirstContactRepository repository;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    database = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) => db.execute(_offlineContactsSchema),
      ),
    );
    server = _FakeServer();
    final apiClient = ApiClient(
      httpClient: MockClient(server.handle),
      secureStorage: const _MemorySecureStorage(),
      baseUrl: 'http://example.test',
    );
    repository = OfflineFirstContactRepository(
      local: SqliteRepository(database, accountKey: apiClient.accountKey),
      remote: RestRepository(client: apiClient),
    );
  });

  tearDown(() => database.close());

  test(
    'an offline creation stays queued and syncs when connectivity returns',
    () async {
      server.online = false;

      final saved = await repository.ajouter(
        const Contact(nom: 'Lovelace', prenom: 'Ada', telephone: '555-123'),
      );

      expect(saved.id, isNegative);
      expect(repository.isOffline, isTrue);
      expect(await repository.pendingCount, 1);
      expect((await repository.lister()).single.telephone, '555-123');

      server.online = true;
      await repository.synchronize();

      expect(await repository.pendingCount, 0);
      expect((await repository.lister()).single.id, 1);
      expect(server.contacts, hasLength(1));
    },
  );

  test(
    'a local contact photo is retained during server synchronization',
    () async {
      server.online = false;
      final saved = await repository.ajouter(
        const Contact(
          nom: 'Lovelace',
          prenom: 'Ada',
          telephone: '555-123',
          photoData: 'AQID',
        ),
      );

      server.online = true;
      await repository.synchronize();
      final synced = (await repository.lister()).single;

      expect(saved.photoData, 'AQID');
      expect(synced.photoData, 'AQID');
      expect(server.contacts.values.single.photoData, isNull);
    },
  );

  test(
    'an offline deletion hides the contact until its queued delete syncs',
    () async {
      server.contacts[42] = _contact(
        id: 42,
        updatedAt: DateTime.utc(2025, 1, 1),
      );
      await repository.lister();

      server.online = false;
      await repository.supprimer(42);

      expect(await repository.pendingCount, 1);
      expect(await repository.lister(), isEmpty);

      server.online = true;
      await repository.synchronize();

      expect(await repository.pendingCount, 0);
      expect(server.contacts, isEmpty);
      expect(await repository.lister(), isEmpty);
    },
  );

  test('a newer local duplicate replaces the older server contact', () async {
    server.contacts[42] = _contact(id: 42, updatedAt: DateTime.utc(2025, 1, 1));

    final saved = await repository.ajouter(
      Contact(
        nom: 'Lovelace',
        prenom: 'Augusta',
        telephone: '555-123',
        updatedAt: DateTime.utc(2025, 2, 1),
      ),
    );

    expect(await repository.pendingCount, 0);
    expect(saved.id, 42);
    expect((await repository.lister()).single.prenom, 'Augusta');
    expect(server.contacts[42]?.prenom, 'Augusta');
  });
}

Contact _contact({required int id, required DateTime updatedAt}) => Contact(
  id: id,
  nom: 'Lovelace',
  prenom: 'Ada',
  telephone: '555-123',
  createdAt: DateTime.utc(2024, 1, 1),
  updatedAt: updatedAt,
);

class _MemorySecureStorage extends FlutterSecureStorage {
  const _MemorySecureStorage();

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => 'header.eyJzdWIiOiJ0ZXN0LXVzZXIifQ.signature';
}

class _FakeServer {
  final Map<int, Contact> contacts = {};
  int _nextId = 1;
  bool online = true;

  Future<http.Response> handle(http.BaseRequest request) async {
    if (!online) throw const SocketException('Network unavailable');
    if (request is! http.Request) {
      throw StateError('Expected an HTTP request with a body.');
    }

    final path = request.url.path;
    if (path == '/personnes' && request.method == 'GET') {
      return _response(200, contacts.values.toList());
    }
    if (path == '/personnes' && request.method == 'POST') {
      final values = jsonDecode(request.body) as Map<String, dynamic>;
      if (contacts.values.any(
        (contact) => contact.telephone == values['telephone'],
      )) {
        return _response(400, {'detail': 'Duplicate phone number'});
      }
      final contact = Contact.fromJson({...values, 'id': _nextId++});
      contacts[contact.id!] = contact;
      return _response(201, contact);
    }

    final id = int.parse(path.split('/').last);
    if (request.method == 'PUT') {
      final current = contacts[id];
      if (current == null) return _response(404, {'detail': 'Not found'});
      final values = jsonDecode(request.body) as Map<String, dynamic>;
      final updated = Contact.fromJson({...values, 'id': id});
      contacts[id] = updated.copyWith(createdAt: current.createdAt);
      return _response(200, contacts[id]!);
    }
    if (request.method == 'DELETE') {
      if (contacts.remove(id) == null) {
        return _response(404, {'detail': 'Not found'});
      }
      return _response(204, null);
    }
    return _response(404, {'detail': 'Not found'});
  }

  http.Response _response(int statusCode, Object? body) => http.Response(
    body == null ? '' : jsonEncode(body is Contact ? body.toJson() : body),
    statusCode,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}
