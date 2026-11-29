import 'dart:convert';

import 'api_client.dart';

class AuthService {
  AuthService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<bool> hasSession() async {
    final token = await _client.readToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> register({
    required String prenom,
    required String nom,
    required String email,
    required String password,
  }) async {
    await _client.post(
      '/inscription',
      authenticated: false,
      body: {
        'prenom': prenom,
        'nom': nom,
        'email': email,
        'password': password,
      },
    );
  }

  Future<void> login({required String email, required String password}) async {
    final response = await _client.post(
      '/login',
      authenticated: false,
      body: {'email': email, 'password': password},
    );
    final data = jsonDecodeResponse(response.bodyBytes);
    final token = data['token'];
    if (token is! String || token.isEmpty) {
      throw const ApiException(
        'La réponse du serveur ne contient pas de jeton.',
      );
    }
    await _client.saveToken(token);
  }

  Future<void> logout() => _client.clearToken();

  Future<void> forgotPassword({required String email}) async {
    await _client.post(
      '/mot-de-passe-oublie',
      authenticated: false,
      body: {'email': email.trim().toLowerCase()},
    );
  }
}

Map<String, dynamic> jsonDecodeResponse(List<int> bodyBytes) {
  final decoded = jsonDecode(utf8.decode(bodyBytes));
  if (decoded is! Map<String, dynamic>) {
    throw const ApiException('Réponse inattendue du serveur.');
  }
  return decoded;
}
