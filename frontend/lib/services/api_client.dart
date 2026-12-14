import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Klien HTTP tunggal untuk seluruh pemanggilan API Laravel.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  static const Duration _timeout = Duration(seconds: 20);

  /// Token Sanctum milik pengguna yang sedang login.
  String? token;

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final params = <String, String>{};
    query?.forEach((key, value) {
      if (value != null && value.toString().isNotEmpty) {
        params[key] = value.toString();
      }
    });
    return Uri.parse('${AppConfig.baseUrl}$path')
        .replace(queryParameters: params.isEmpty ? null : params);
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) {
    return _send(() => http.get(_uri(path, query), headers: _headers));
  }

  Future<dynamic> post(String path, [Map<String, dynamic>? body]) {
    return _send(() => http.post(
          _uri(path),
          headers: _headers,
          body: jsonEncode(body ?? {}),
        ));
  }

  /// Unggah satu berkas (multipart) ke endpoint POST.
  Future<dynamic> postFile(
    String path,
    String field,
    List<int> bytes,
    String filename,
  ) {
    return _send(() async {
      final request = http.MultipartRequest('POST', _uri(path))
        ..headers.addAll({
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        })
        ..files.add(http.MultipartFile.fromBytes(
          field,
          bytes,
          filename: filename,
        ));
      final streamed = await request.send();
      return http.Response.fromStream(streamed);
    });
  }

  Future<dynamic> put(String path, [Map<String, dynamic>? body]) {
    return _send(() => http.put(
          _uri(path),
          headers: _headers,
          body: jsonEncode(body ?? {}),
        ));
  }

  Future<dynamic> delete(String path) {
    return _send(() => http.delete(_uri(path), headers: _headers));
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    http.Response response;
    try {
      response = await request().timeout(_timeout);
    } catch (_) {
      throw ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi atau alamat API.',
      );
    }

    dynamic data;
    try {
      data = response.bodyBytes.isEmpty
          ? null
          : jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      data = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    var message = 'Terjadi kesalahan (${response.statusCode}).';
    if (data is Map<String, dynamic>) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        message = first is List && first.isNotEmpty
            ? first.first.toString()
            : first.toString();
      } else if (data['message'] != null) {
        message = data['message'].toString();
      }
    }
    throw ApiException(message, statusCode: response.statusCode);
  }
}
