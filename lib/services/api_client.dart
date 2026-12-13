import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  static const Duration _timeout = Duration(seconds: 15);

  String? _token;

  String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }

    return 'http://localhost:3000';
  }

  bool get hasToken => _token != null;

  void setToken(String? token) {
    _token = token;
  }

  Map<String, String> _headers({bool json = true}) {
    return {
      if (json) 'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  Future<Map<String, dynamic>> _send(http.BaseRequest request) async {
    http.Response response;

    try {
      final streamed = await request.send().timeout(_timeout);
      response = await http.Response.fromStream(streamed);
    } catch (_) {
      throw const ApiException('Impossible de joindre le serveur.');
    }

    Map<String, dynamic> json;

    try {
      json =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException(
        'Réponse invalide du serveur.',
        statusCode: response.statusCode,
      );
    }

    final ok =
        response.statusCode >= 200 &&
        response.statusCode < 300 &&
        json['success'] == true;

    if (!ok) {
      throw ApiException(
        json['message']?.toString() ?? 'Erreur du serveur.',
        statusCode: response.statusCode,
      );
    }

    return (json['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> _call(
    String method,
    String path, {
    Object? body,
  }) {
    final request = http.Request(method, Uri.parse('$baseUrl$path'));

    request.headers.addAll(_headers());

    if (body != null) {
      request.body = jsonEncode(body);
    }

    return _send(request);
  }

  Future<Map<String, dynamic>> get(String path) => _call('GET', path);

  Future<Map<String, dynamic>> post(String path, {Object? body}) =>
      _call('POST', path, body: body);

  Future<Map<String, dynamic>> put(String path, {Object? body}) =>
      _call('PUT', path, body: body);

  Future<Map<String, dynamic>> patch(String path, {Object? body}) =>
      _call('PATCH', path, body: body);

  Future<Map<String, dynamic>> delete(String path) => _call('DELETE', path);

  Future<String> uploadImage(String path, Uint8List bytes) async {
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl$path'));

    request.headers.addAll(_headers(json: false));
    request.files.add(
      http.MultipartFile.fromBytes('image', bytes, filename: 'image'),
    );

    final data = await _send(request);

    return data['image'] as String;
  }

  Future<Uint8List?> downloadBytes(String path) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl$path'))
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return response.bodyBytes;
      }

      return null;
    } catch (_) {
      return null;
    }
  }
}