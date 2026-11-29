import 'dart:convert';

import '../models/contact.dart';
import 'api_client.dart';
import 'contact_repository.dart';

class RestRepository implements ContactRepository {
  RestRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  @override
  Future<List<Contact>> lister() async {
    final response = await _client.get('/personnes');
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) {
      throw const ApiException('La liste reçue du serveur est invalide.');
    }
    return decoded
        .map((item) => Contact.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Contact> ajouter(Contact contact) async {
    final response = await _client.post('/personnes', body: _payload(contact));
    return Contact.fromJson(
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
    );
  }

  @override
  Future<Contact> modifier(Contact contact) async {
    final id = contact.id;
    if (id == null) {
      throw ArgumentError(
        'Un identifiant est requis pour modifier un contact.',
      );
    }
    final response = await _client.put(
      '/personnes/$id',
      body: _payload(contact),
    );
    return Contact.fromJson(
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
    );
  }

  @override
  Future<void> supprimer(int id) async {
    await _client.delete('/personnes/$id');
  }

  Map<String, dynamic> _payload(Contact contact) => {
    'nom': contact.nom,
    'prenom': contact.prenom,
    'telephone': contact.telephone,
    'email': contact.email,
    'is_favorite': contact.isFavorite,
    if (contact.createdAt != null)
      'created_at': contact.createdAt!.toUtc().toIso8601String(),
    if (contact.updatedAt != null)
      'updated_at': contact.updatedAt!.toUtc().toIso8601String(),
  };
}
