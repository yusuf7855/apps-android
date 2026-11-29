import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:shelf/shelf.dart';

class ApiError implements Exception {
  ApiError(this.status, this.message);
  final int status;
  final String message;

  @override
  String toString() => 'ApiError($status, $message)';
}

Response jsonResponse(
  Object? body, {
  int status = 200,
  Map<String, String> headers = const {},
}) => Response(
  status,
  body: jsonEncode(body, toEncodable: _encode),
  headers: {
    'content-type': 'application/json; charset=utf-8',
    'cache-control': 'no-store',
    ...headers,
  },
);

Object? _encode(Object? v) {
  if (v is DateTime) return v.toUtc().toIso8601String();
  return v.toString();
}

/// Reads a JSON object body, enforcing [maxBytes].
Future<Map<String, dynamic>> readJsonObject(
  Request request, {
  int maxBytes = 64 * 1024,
}) async {
  final declared = request.contentLength;
  if (declared != null && declared > maxBytes) {
    throw ApiError(413, 'payload too large');
  }
  final bytes = <int>[];
  await for (final chunk in request.read()) {
    bytes.addAll(chunk);
    if (bytes.length > maxBytes) throw ApiError(413, 'payload too large');
  }
  try {
    final decoded = jsonDecode(utf8.decode(bytes));
    if (decoded is Map<String, dynamic>) return decoded;
  } catch (_) {}
  throw ApiError(400, 'invalid json body');
}

/// Converts errors to JSON responses and logs unexpected ones.
Middleware errorHandler() =>
    (inner) => (request) async {
      try {
        return await inner(request);
      } on ApiError catch (e) {
        return jsonResponse({'error': e.message}, status: e.status);
      } catch (e, st) {
        stderr.writeln(
          '[error] ${request.method} ${request.requestedUri.path}: $e\n$st',
        );
        return jsonResponse({'error': 'internal error'}, status: 500);
      }
    };

/// One-line access log without query strings (no PII in logs).
Middleware accessLog() =>
    (inner) => (request) async {
      final watch = Stopwatch()..start();
      final response = await inner(request);
      stdout.writeln(
        '${DateTime.now().toUtc().toIso8601String()} ${request.method} '
        '${request.requestedUri.path} ${response.statusCode} '
        '${watch.elapsedMilliseconds}ms',
      );
      return response;
    };

Middleware securityHeaders() =>
    (inner) => (request) async {
      final response = await inner(request);
      return response.change(
        headers: {
          'x-content-type-options': 'nosniff',
          'x-frame-options': 'DENY',
          'referrer-policy': 'no-referrer',
        },
      );
    };

Middleware cors(String? origin) =>
    (inner) => (request) async {
      if (origin == null) return inner(request);
      final headers = {
        'access-control-allow-origin': origin,
        'access-control-allow-methods': 'GET, POST, OPTIONS',
        'access-control-allow-headers': 'content-type, accept, x-app-id, x-platform, x-app-version, x-app-build',
        'access-control-max-age': '600',
      };
      if (request.method == 'OPTIONS') return Response(204, headers: headers);
      final response = await inner(request);
      return response.change(headers: headers);
    };

String clientIp(Request request, {required bool trustProxy}) {
  if (trustProxy) {
    final forwarded = request.headers['x-forwarded-for'];
    if (forwarded != null && forwarded.isNotEmpty) {
      return forwarded.split(',').first.trim();
    }
  }
  final info = request.context['shelf.io.connection_info'];
  if (info is HttpConnectionInfo) return info.remoteAddress.address;
  return 'unknown';
}

/// Token-bucket rate limiter keyed by client IP and bucket name.
/// In-memory: fine for one instance; use Redis if you scale out.
class RateLimiter {
  RateLimiter({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final _buckets = <String, ({double tokens, DateTime at})>{};
  int _calls = 0;

  /// Returns true if allowed. [perMinute] tokens refill continuously.
  bool allow(String key, {required int perMinute, int? burst}) {
    final now = _clock();
    final capacity = (burst ?? perMinute).toDouble();
    final current = _buckets[key];
    var tokens = capacity;
    if (current != null) {
      final elapsed = now.difference(current.at).inMilliseconds / 60000;
      tokens = (current.tokens + elapsed * perMinute)
          .clamp(0, capacity)
          .toDouble();
    }
    if (++_calls % 1000 == 0) _cleanup(now);
    if (tokens < 1) {
      _buckets[key] = (tokens: tokens, at: now);
      return false;
    }
    _buckets[key] = (tokens: tokens - 1, at: now);
    return true;
  }

  void _cleanup(DateTime now) {
    _buckets.removeWhere(
      (_, b) => now.difference(b.at) > const Duration(minutes: 10),
    );
  }
}

/// Constant-time comparison for secrets.
bool secureEquals(String a, String b) {
  final ha = sha256.convert(utf8.encode(a)).bytes;
  final hb = sha256.convert(utf8.encode(b)).bytes;
  var diff = 0;
  for (var i = 0; i < ha.length; i++) {
    diff |= ha[i] ^ hb[i];
  }
  return diff == 0;
}
