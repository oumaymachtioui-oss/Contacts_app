import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';

import '../models/contact.dart';
import '../services/contact_repository.dart';
import '../services/offline_first_contact_repository.dart';

class ContactsModel extends ChangeNotifier with WidgetsBindingObserver {
  ContactsModel(this.repository) {
    WidgetsBinding.instance.addObserver(this);
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
      _onConnectivityChanged,
    );
  }

  final ContactRepository repository;
  late final StreamSubscription<List<ConnectivityResult>>
  _connectivitySubscription;

  List<Contact> contacts = [];
  bool loading = false;
  Object? error;
  bool offline = false;
  int pendingSyncCount = 0;
  bool _reloadRequested = false;

  Future<void> load() async {
    if (loading) {
      _reloadRequested = true;
      return;
    }
    loading = true;
    error = null;
    notifyListeners();
    try {
      contacts = await repository.lister();
    } catch (value) {
      error = value;
    } finally {
      final offlineRepository = repository;
      if (offlineRepository is OfflineFirstContactRepository) {
        offline = offlineRepository.isOffline;
        try {
          pendingSyncCount = await offlineRepository.pendingCount;
        } catch (value) {
          error ??= value;
        }
      }
      loading = false;
      notifyListeners();
      if (_reloadRequested) {
        _reloadRequested = false;
        unawaited(load());
      }
    }
  }

  Future<Contact> add(Contact contact) async {
    final savedContact = await repository.ajouter(contact);
    await load();
    return savedContact;
  }

  Future<Contact> update(Contact contact) async {
    final updatedContact = await repository.modifier(contact);
    await load();
    return updatedContact;
  }

  Future<void> delete(int id) async {
    await repository.supprimer(id);
    await load();
  }

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    if (results.isEmpty || results.contains(ConnectivityResult.none)) return;
    unawaited(load());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(load());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_connectivitySubscription.cancel());
    super.dispose();
  }
}
