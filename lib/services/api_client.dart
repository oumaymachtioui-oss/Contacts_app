import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.unauthorized = false,
    this.networkUnavailable = false,
    this.statusCode,
  });

  final String message;
  final bool unauthorized;
  final bool networkUnavailable;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({
    http.Client? httpClient,
    FlutterSecureStorage? secureStorage,
    String? baseUrl,
  }) : _httpClient = httpClient ?? http.Client(),
       _secureStorage = secureStorage ?? const FlutterSecureStorage(),
       _baseUrl = (baseUrl ?? defaultBaseUrl).replaceFirst(RegExp(r'/$'), '');

  static const _tokenKey = 'jwt';

  static String get defaultBaseUrl {
    if (kIsWeb) return 'http://localhost:8000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  final http.Client _httpClient;
  final FlutterSecureStorage _secureStorage;
  final String _baseUrl;

  Future<String?> readToken() => _secureStorage.read(key: _tokenKey);

  Future<void> saveToken(String token) =>
      _secureStorage.write(key: _tokenKey, value: token);

  Future<void> clearToken() => _secureStorage.delete(key: _tokenKey);

  Future<String> accountKey() async {
    final token = await readToken();
    if (token == null || token.isEmpty) {
      throw const ApiException(
        'Veuillez vous connecter pour continuer.',
        unauthorized: true,
      );
    }

    try {
      final payload = token.split('.')[1];
      final decoded = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(payload))),
      );
      final userId = decoded is Map<String, dynamic> ? decoded['sub'] : null;
      if (userId is String && userId.isNotEmpty) return userId;
      throw const FormatException('Le jeton ne contient pas de compte.');
    } on FormatException {
      throw const ApiException(
        'La session locale est invalide. Veuillez vous reconnecter.',
        unauthorized: true,
      );
    } on RangeError {
      throw const ApiException(
        'La session locale est invalide. Veuillez vous reconnecter.',
        unauthorized: true,
      );
    }
  }

  Future<http.Response> get(String path, {bool authenticated = true}) {
    return _send('GET', path, authenticated: authenticated);
  }

  Future<http.Response> post(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) {
    return _send('POST', path, body: body, authenticated: authenticated);
  }

  Future<http.Response> put(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) {
    return _send('PUT', path, body: body, authenticated: authenticated);
  }

  Future<http.Response> delete(String path, {bool authenticated = true}) {
    return _send('DELETE', path, authenticated: authenticated);
  }

  Future<http.Response> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    required bool authenticated,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (authenticated) {
      final token = await readToken();
      if (token == null || token.isEmpty) {
        throw const ApiException(
          'Veuillez vous connecter pour continuer.',
          unauthorized: true,
        );
      }
      headers['Authorization'] = 'Bearer $token';
    }

    final uri = Uri.parse('$_baseUrl$path');
    final encodedBody = body == null ? null : jsonEncode(body);
    late final http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await _httpClient
              .get(uri, headers: headers)
              .timeout(const Duration(seconds: 10));
        case 'POST':
          response = await _httpClient
              .post(uri, headers: headers, body: encodedBody)
              .timeout(const Duration(seconds: 10));
        case 'PUT':
          response = await _httpClient
              .put(uri, headers: headers, body: encodedBody)
              .timeout(const Duration(seconds: 10));
        case 'DELETE':
          response = await _httpClient
              .delete(uri, headers: headers)
              .timeout(const Duration(seconds: 10));
        default:
          throw ArgumentError.value(method, 'method', 'Méthode HTTP inconnue');
      }
    } on SocketException {
      throw const ApiException(
        'Serveur injoignable. Vérifiez que FastAPI est démarré.',
        networkUnavailable: true,
      );
    } on TimeoutException {
      throw const ApiException(
        'Le serveur met trop de temps à répondre.',
        networkUnavailable: true,
      );
    } on http.ClientException {
      throw const ApiException(
        'La connexion au serveur a échoué.',
        networkUnavailable: true,
      );
    }

    if (response.statusCode == 401) {
      if (authenticated) await clearToken();
      throw const ApiException(
        'Votre session a expiré. Veuillez vous reconnecter.',
        unauthorized: true,
        statusCode: 401,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _errorMessage(response),
        statusCode: response.statusCode,
      );
    }
    return response;
  }

  String _errorMessage(http.Response response) {
    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final detail = data is Map<String, dynamic> ? data['detail'] : null;
      if (detail is String && detail.isNotEmpty) return detail;
      if (detail is List && detail.isNotEmpty) {
        final firstError = detail.first;
        if (firstError is Map && firstError['msg'] is String) {
          return firstError['msg'] as String;
        }
      }
    } on FormatException {
      return 'Le serveur a répondu avec une erreur (${response.statusCode}).';
    }
    return 'Le serveur a répondu avec une erreur (${response.statusCode}).';
  }
}
