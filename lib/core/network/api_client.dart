import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:library_app/core/constants/api_constants.dart';
import 'package:library_app/core/error/exceptions.dart';
import 'package:library_app/core/network/token_storage.dart';

/// Thin HTTP wrapper shared by every data source. Responsibilities:
///  1. Prefix the base URL.
///  2. Attach `Authorization: Bearer <token>` when [requiresAuth] is true.
///  3. Decode the backend's `{ success, message, data }` envelope.
///  4. Convert any failure (transport or HTTP) into a single [ApiException]
///     type, so repository implementations only ever handle one exception.
class ApiClient {
  final http.Client _client;
  final TokenStorage _tokenStorage;

  ApiClient({required TokenStorage tokenStorage, http.Client? client})
      : _tokenStorage = tokenStorage,
        _client = client ?? http.Client();

  Future<Map<String, dynamic>> get(String path, {bool requiresAuth = true}) {
    return _send('GET', path, requiresAuth: requiresAuth);
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) {
    return _send('POST', path, body: body, requiresAuth: requiresAuth);
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    required bool requiresAuth,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$path');
    final headers = <String, String>{'Content-Type': 'application/json'};

    if (requiresAuth) {
      final token = await _tokenStorage.getToken();
      if (token == null) {
        throw const ApiException(message: 'Not authenticated', statusCode: 401);
      }
      headers['Authorization'] = 'Bearer $token';
    }

    try {
      final http.Response response;
      switch (method) {
        case 'GET':
          response = await _client.get(uri, headers: headers).timeout(ApiConstants.timeout);
          break;
        case 'POST':
          response = await _client
              .post(uri, headers: headers, body: body != null ? jsonEncode(body) : null)
              .timeout(ApiConstants.timeout);
          break;
        default:
          throw UnsupportedError('Unsupported method: $method');
      }
      return _handleResponse(response);
    } on SocketException {
      throw const ApiException(message: 'No internet connection');
    } on TimeoutException {
      throw const ApiException(message: 'Request timed out');
    } on FormatException {
      throw const ApiException(message: 'Malformed response from server');
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    final Map<String, dynamic> decoded =
        response.body.isNotEmpty ? jsonDecode(response.body) as Map<String, dynamic> : {};

    final statusCode = response.statusCode;

    if (statusCode >= 200 && statusCode < 300) {
      return decoded;
    }

    // Backend always returns { success: false, message: "..." } on error.
    final message = decoded['message'] as String? ?? 'Something went wrong';
    throw ApiException(message: message, statusCode: statusCode);
  }
}
