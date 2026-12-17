import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

const _accessTokenKey = 'linkora_access_token';
const _refreshTokenKey = 'linkora_refresh_token';
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8080/api/v1',
);

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(
    baseUri: Uri.parse(apiBaseUrl),
    storage: const FlutterSecureStorage(),
  );
  ref.onDispose(client.close);
  return client;
});

class ApiClient {
  final Uri baseUri;
  final FlutterSecureStorage storage;
  final http.Client _httpClient;
  Future<bool>? _refreshInProgress;

  ApiClient({
    required this.baseUri,
    required this.storage,
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  void close() => _httpClient.close();

  Future<bool> get hasSession async =>
      await storage.read(key: _refreshTokenKey) != null;

  Future<Object?> get(
    String path, {
    Map<String, String> query = const {},
    bool authenticated = true,
  }) {
    return _request('GET', path, query: query, authenticated: authenticated);
  }

  Future<Object?> post(
    String path, {
    Map<String, Object?> body = const {},
    bool authenticated = true,
  }) {
    return _request('POST', path, body: body, authenticated: authenticated);
  }

  Future<Object?> put(
    String path, {
    Map<String, Object?> body = const {},
    bool authenticated = true,
  }) {
    return _request('PUT', path, body: body, authenticated: authenticated);
  }

  Future<Object?> delete(String path) {
    return _request('DELETE', path);
  }

  Future<bool> healthCheck() async {
    final apiPath = baseUri.path.replaceFirst(RegExp(r'/api/v1/?$'), '');
    final uri = baseUri.replace(path: '$apiPath/health', query: null);
    final response = await _httpClient
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 20));
    final data = _decodeResponse(response);
    return data is Map<String, dynamic> && data['status'] == 'ok';
  }

  Future<void> saveTokens(Map<String, dynamic> tokens) async {
    final accessToken = tokens['access_token'];
    final refreshToken = tokens['refresh_token'];
    if (accessToken is! String || refreshToken is! String) {
      throw const FormatException(
        'The API returned an invalid token response.',
      );
    }
    await storage.write(key: _accessTokenKey, value: accessToken);
    await storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  Future<String?> readRefreshToken() => storage.read(key: _refreshTokenKey);

  Future<void> clearSession() async {
    await storage.delete(key: _accessTokenKey);
    await storage.delete(key: _refreshTokenKey);
  }

  Future<Object?> _request(
    String method,
    String path, {
    Map<String, String> query = const {},
    Map<String, Object?>? body,
    bool authenticated = true,
    bool retryAfterRefresh = true,
  }) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) {
      headers['Content-Type'] = 'application/json';
    }

    if (authenticated) {
      final accessToken = await storage.read(key: _accessTokenKey);
      if (accessToken == null) {
        throw const ApiException(
          'Please sign in to continue.',
          code: 'unauthorized',
          statusCode: 401,
        );
      }
      headers['Authorization'] = 'Bearer $accessToken';
    }

    final request = http.Request(method, _buildUri(path, query))
      ..headers.addAll(headers);
    if (body != null) {
      request.body = jsonEncode(body);
    }

    final streamedResponse = await _httpClient
        .send(request)
        .timeout(const Duration(seconds: 20));
    final response = await http.Response.fromStream(streamedResponse);

    if (authenticated &&
        response.statusCode == 401 &&
        retryAfterRefresh &&
        await _refreshTokens()) {
      return _request(
        method,
        path,
        query: query,
        body: body,
        authenticated: true,
        retryAfterRefresh: false,
      );
    }

    return _decodeResponse(response);
  }

  Uri _buildUri(String path, Map<String, String> query) {
    final root = baseUri.toString().replaceFirst(RegExp(r'/$'), '');
    return Uri.parse(
      '$root/$path',
    ).replace(queryParameters: query.isEmpty ? null : query);
  }

  Future<bool> _refreshTokens() {
    return _refreshInProgress ??= _performRefresh().whenComplete(() {
      _refreshInProgress = null;
    });
  }

  Future<bool> _performRefresh() async {
    final refreshToken = await storage.read(key: _refreshTokenKey);
    if (refreshToken == null) {
      await clearSession();
      return false;
    }

    final request = http.Request('POST', _buildUri('auth/refresh', const {}))
      ..headers['Accept'] = 'application/json'
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode({'refresh_token': refreshToken});
    final streamedResponse = await _httpClient
        .send(request)
        .timeout(const Duration(seconds: 20));
    final response = await http.Response.fromStream(streamedResponse);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      await clearSession();
      return false;
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> ||
        decoded['data'] is! Map<String, dynamic>) {
      await clearSession();
      throw const FormatException(
        'The API returned an invalid refresh response.',
      );
    }
    await saveTokens(decoded['data'] as Map<String, dynamic>);
    return true;
  }

  Object? _decodeResponse(http.Response response) {
    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw ApiException(
        'The server returned an invalid response.',
        code: 'invalid_response',
        statusCode: response.statusCode,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw ApiException(
        'The server returned an unexpected response.',
        code: 'invalid_response',
        statusCode: response.statusCode,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded['error'];
      final code = decoded['code'];
      throw ApiException(
        message is String ? message : 'The request failed.',
        code: code is String ? code : 'request_failed',
        statusCode: response.statusCode,
      );
    }
    if (!decoded.containsKey('data')) {
      throw const FormatException(
        'The API response is missing its data field.',
      );
    }
    return decoded['data'];
  }
}

class ApiException implements Exception {
  final String message;
  final String code;
  final int statusCode;

  const ApiException(
    this.message, {
    required this.code,
    required this.statusCode,
  });

  @override
  String toString() => message;
}
