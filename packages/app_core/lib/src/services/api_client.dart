import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'platform_info.dart';

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);

  /// HTTP status, or 0 for network errors/timeouts.
  final int statusCode;
  final String message;

  bool get isNetwork => statusCode == 0;
  bool get isNotFound => statusCode == 404;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Minimal JSON client for the portfolio backend.
///
/// Every request carries the app id, platform and version so the backend
/// can serve per-app config and segment analytics.
class ApiClient {
  ApiClient({
    required this.baseUrl,
    required this.appId,
    required this.info,
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String appId;
  final PlatformInfo info;
  final Duration timeout;
  final http.Client _client;

  bool get isEnabled => baseUrl.isNotEmpty;

  Map<String, String> get _headers => {
    'content-type': 'application/json',
    'accept': 'application/json',
    'x-app-id': appId,
    'x-platform': info.platform,
    'x-app-version': info.version,
    'x-app-build': '${info.buildNumber}',
  };

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse('$base$path').replace(queryParameters: query);
  }

  Future<Object?> getJson(String path, {Map<String, String>? query}) =>
      _send(() => _client.get(_uri(path, query), headers: _headers));

  Future<Object?> postJson(String path, Object body) => _send(
    () => _client.post(_uri(path), headers: _headers, body: jsonEncode(body)),
  );

  Future<Object?> _send(Future<http.Response> Function() request) async {
    if (!isEnabled) throw ApiException(0, 'API disabled');
    http.Response res;
    try {
      res = await request().timeout(timeout);
    } on TimeoutException {
      throw ApiException(0, 'timeout');
    } catch (e) {
      throw ApiException(0, e.toString());
    }
    if (res.statusCode < 200 || res.statusCode >= 300) {
      String message = res.reasonPhrase ?? 'error';
      try {
        final body = jsonDecode(res.body);
        if (body is Map && body['error'] is String) {
          message = body['error'] as String;
        }
      } catch (_) {}
      throw ApiException(res.statusCode, message);
    }
    if (res.body.isEmpty) return null;
    return jsonDecode(utf8.decode(res.bodyBytes));
  }

  void close() => _client.close();
}
