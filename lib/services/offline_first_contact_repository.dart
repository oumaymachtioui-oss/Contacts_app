import '../models/contact.dart';
import 'api_client.dart';
import 'contact_repository.dart';
import 'rest_repository.dart';
import 'sqlite_repository.dart';

class OfflineFirstContactRepository implements ContactRepository {
  factory OfflineFirstContactRepository({
    required SqliteRepository local,
    required RestRepository remote,
  }) => OfflineFirstContactRepository._(local, remote);

  OfflineFirstContactRepository._(this._local, this._remote);

  final SqliteRepository _local;
  final RestRepository _remote;
  Future<void>? _syncFuture;

  bool isOffline = false;

  Future<int> get pendingCount async => (await _local.pending()).length;

  @override
  Future<List<Contact>> lister() async {
    final cachedContacts = await _local.lister();
    try {
      await synchronize();
      isOffline = false;
      return await _local.lister();
    } on ApiException catch (error) {
      if (!error.networkUnavailable) rethrow;
      isOffline = true;
      return cachedContacts;
    }
  }

  @override
  Future<Contact> ajouter(Contact contact) async {
    final now = DateTime.now().toUtc();
    final localContact = await _local.ajouter(
      contact.copyWith(
        createdAt: contact.createdAt ?? now,
        updatedAt: contact.updatedAt ?? now,
      ),
    );
    try {
      await synchronize();
      final contacts = await _local.lister();
      return contacts.firstWhere(
        (item) => item.telephone == localContact.telephone,
        orElse: () => localContact,
      );
    } on ApiException catch (error) {
      if (error.networkUnavailable) {
        isOffline = true;
        return localContact;
      }
      if (localContact.id != null && localContact.id! < 0) {
        await _local.supprimer(localContact.id!);
      }
      rethrow;
    }
  }

  @override
  Future<Contact> modifier(Contact contact) async {
    final localContact = await _local.modifier(
      contact.copyWith(updatedAt: DateTime.now().toUtc()),
    );
    try {
      await synchronize();
      final contacts = await _local.lister();
      return contacts.firstWhere(
        (item) => item.id == localContact.id,
        orElse: () => localContact,
      );
    } on ApiException catch (error) {
      if (error.networkUnavailable) {
        isOffline = true;
        return localContact;
      }
      rethrow;
    }
  }

  @override
  Future<void> supprimer(int id) async {
    await _local.supprimer(id);
    try {
      await synchronize();
    } on ApiException catch (error) {
      if (!error.networkUnavailable) rethrow;
      isOffline = true;
    }
  }

  Future<void> synchronize() async {
    final inProgress = _syncFuture;
    if (inProgress != null) return inProgress;
    final current = _synchronize();
    _syncFuture = current;
    try {
      await current;
    } finally {
      _syncFuture = null;
    }
  }

  Future<void> _synchronize() async {
    final pending = await _local.pending();
    for (final item in pending) {
      switch (item.state) {
        case 'create':
          final remoteContact = await _createOrResolveDuplicate(item.contact);
          await _local.markSynced(item.localId, remoteContact);
        case 'update':
          final serverId = item.contact.id;
          if (serverId == null || serverId < 1) {
            throw const ApiException(
              'Identifiant serveur invalide pour la synchronisation.',
            );
          }
          try {
            final remoteContact = await _remote.modifier(item.contact);
            await _local.markSynced(item.localId, remoteContact);
          } on ApiException catch (error) {
            if (error.statusCode != 404) rethrow;
            await _local.removeLocal(item.localId);
          }
        case 'delete':
          final serverId = item.contact.id;
          if (serverId != null && serverId > 0) {
            try {
              await _remote.supprimer(serverId);
            } on ApiException catch (error) {
              if (error.statusCode != 404) rethrow;
            }
          }
          await _local.removeLocal(item.localId);
        default:
          throw StateError('État de synchronisation inconnu : ${item.state}');
      }
    }

    final serverContacts = await _remote.lister();
    for (final serverContact in serverContacts) {
      await _local.mergeRemote(serverContact);
    }
    await _local.removeSyncedContactsMissingFrom(
      serverContacts.map((contact) => contact.id!).toSet(),
    );
  }

  Future<Contact> _createOrResolveDuplicate(Contact localContact) async {
    try {
      return await _remote.ajouter(localContact);
    } on ApiException catch (error) {
      if (error.statusCode != 400) rethrow;
      final serverContacts = await _remote.lister();
      Contact? duplicate;
      for (final contact in serverContacts) {
        if (contact.telephone == localContact.telephone) {
          duplicate = contact;
          break;
        }
      }
      if (duplicate == null || !_isNewer(localContact, duplicate)) rethrow;
      return _remote.modifier(
        Contact(
          id: duplicate.id,
          nom: localContact.nom,
          prenom: localContact.prenom,
          telephone: localContact.telephone,
          email: localContact.email,
          isFavorite: localContact.isFavorite,
          createdAt: duplicate.createdAt,
          updatedAt: localContact.updatedAt,
        ),
      );
    }
  }

  bool _isNewer(Contact local, Contact remote) {
    final localUpdated = local.updatedAt?.toUtc();
    final remoteUpdated = remote.updatedAt?.toUtc();
    if (localUpdated == null) return false;
    if (remoteUpdated == null) return true;
    return localUpdated.isAfter(remoteUpdated);
  }
}
