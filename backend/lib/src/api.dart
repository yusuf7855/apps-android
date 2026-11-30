import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'config.dart';
import 'http_utils.dart';
import 'legal.dart';
import 'store.dart';
import 'validation.dart';

/// Builds the HTTP handler. Public endpoints are rate limited per IP;
/// admin endpoints require `Authorization: Bearer <ADMIN_TOKEN>`.
Handler buildHandler(Store store, ServerConfig config, {RateLimiter? limiter}) {
  final rate = limiter ?? RateLimiter();
  final appCache = <String, ({Map<String, dynamic>? doc, DateTime at})>{};

  Future<Map<String, dynamic>> activeApp(String appId) async {
    final cached = appCache[appId];
    Map<String, dynamic>? doc;
    if (cached != null &&
        DateTime.now().difference(cached.at) < const Duration(seconds: 60)) {
      doc = cached.doc;
    } else {
      doc = await store.findApp(appId);
      appCache[appId] = (doc: doc, at: DateTime.now());
    }
    if (doc == null || doc['active'] == false) {
      throw ApiError(404, 'unknown app');
    }
    return doc;
  }

  void limit(Request req, String bucket, int perMinute) {
    final ip = clientIp(req, trustProxy: config.trustProxy);
    if (!rate.allow('$bucket:$ip', perMinute: perMinute)) {
      throw ApiError(429, 'too many requests');
    }
  }

  void requireAdmin(Request req) {
    final header = req.headers['authorization'] ?? '';
    final token = header.startsWith('Bearer ') ? header.substring(7) : '';
    if (token.isEmpty || !secureEquals(token, config.adminToken)) {
      throw ApiError(401, 'unauthorized');
    }
  }

  // Privacy policy, terms and support pages for the store listings.
  Future<Response> legalPage(
    Request req,
    String appId,
    String? lang,
    String Function(Map<String, dynamic>, String, LegalInfo) render,
  ) async {
    limit(req, 'legal', 120);
    if (lang != null && !legalLanguages.contains(lang)) {
      throw ApiError(404, 'unknown language');
    }
    final app = await activeApp(appIdOf(appId));
    final html = render(
      app,
      legalLanguage(lang, req.headers['accept-language']),
      config.legal,
    );
    return Response.ok(
      html,
      headers: {
        'content-type': 'text/html; charset=utf-8',
        'cache-control': 'public, max-age=3600',
        'x-content-type-options': 'nosniff',
        'content-security-policy':
            "default-src 'none'; style-src 'unsafe-inline'; base-uri 'none'",
        if (lang == null) 'vary': 'accept-language',
      },
    );
  }

  final router = Router()
    ..get('/health', (Request req) async {
      final ok = await store.ping();
      return jsonResponse({'ok': ok}, status: ok ? 200 : 503);
    })
    ..get(
      '/privacy/<appId>',
      (Request req, String appId) => legalPage(req, appId, null, renderPrivacy),
    )
    ..get(
      '/privacy/<appId>/<lang>',
      (Request req, String appId, String lang) =>
          legalPage(req, appId, lang, renderPrivacy),
    )
    ..get(
      '/terms/<appId>',
      (Request req, String appId) => legalPage(req, appId, null, renderTerms),
    )
    ..get(
      '/terms/<appId>/<lang>',
      (Request req, String appId, String lang) =>
          legalPage(req, appId, lang, renderTerms),
    )
    ..get(
      '/support/<appId>',
      (Request req, String appId) => legalPage(req, appId, null, renderSupport),
    )
    ..get(
      '/support/<appId>/<lang>',
      (Request req, String appId, String lang) =>
          legalPage(req, appId, lang, renderSupport),
    )
    // Remote config + cross-promo list for one app.
    ..get('/v1/apps/<appId>/config', (Request req, String appId) async {
      limit(req, 'config', 120);
      final app = await activeApp(appIdOf(appId));
      final platform = req.url.queryParameters['platform'];
      final portfolio = [
        for (final a in await store.listApps(activeOnly: true))
          if (a['_id'] != appId && a['promote'] != false)
            if (platform == 'ios'
                ? a['iosAppId'] != null
                : a['androidPackage'] != null)
              {
                'id': a['_id'],
                'name': a['name'],
                'tagline': a['tagline'],
                'iconUrl': a['iconUrl'],
                'iosAppId': a['iosAppId'],
                'androidPackage': a['androidPackage'],
                'color': a['color'],
              },
      ];
      return jsonResponse(
        {'config': app['config'] ?? {}, 'portfolio': portfolio},
        headers: {'cache-control': 'public, max-age=300'},
      );
    })
    // Analytics batch.
    ..post('/v1/events', (Request req) async {
      limit(req, 'events', 60);
      final body = await readJsonObject(req, maxBytes: 256 * 1024);
      final appId = appIdOf(body['appId']);
      await activeApp(appId);
      final installId = field<String>(body, 'installId');
      if (!installIdPattern.hasMatch(installId)) {
        throw ApiError(400, 'invalid installId');
      }
      final platform = field<String>(body, 'platform');
      if (!platforms.contains(platform)) {
        throw ApiError(400, 'invalid platform');
      }
      final events = validateEvents(body['events']);
      await store.ingestEvents(
        appId: appId,
        installId: installId,
        platform: platform,
        appVersion: shortString(body['appVersion'] ?? '', 'appVersion'),
        build: body['build'] is int ? body['build'] as int : 0,
        locale: shortString(body['locale'] ?? '', 'locale', max: 16),
        batch: events,
      );
      return jsonResponse({'accepted': events.length}, status: 202);
    })
    // Encrypted backup upload. The server never sees the code or key.
    ..post('/v1/backups', (Request req) async {
      limit(req, 'backup_write', 10);
      final body = await readJsonObject(req, maxBytes: 2 * 1024 * 1024);
      final appId = appIdOf(body['appId']);
      await activeApp(appId);
      final id = field<String>(body, 'id');
      if (!backupIdPattern.hasMatch(id)) throw ApiError(400, 'invalid id');
      final payload = field<String>(body, 'payload');
      if (payload.length < 40 || !base64Pattern.hasMatch(payload)) {
        throw ApiError(400, 'invalid payload');
      }
      final created = await store.createBackup(
        id: id,
        appId: appId,
        payload: payload,
      );
      if (!created) throw ApiError(409, 'backup already exists');
      return jsonResponse({'ok': true}, status: 201);
    })
    // Backup download. Strict limit: codes have 80 bits of entropy, the
    // limit makes online guessing pointless anyway.
    ..get('/v1/backups/<id>', (Request req, String id) async {
      limit(req, 'backup_read', 20);
      if (!backupIdPattern.hasMatch(id)) throw ApiError(400, 'invalid id');
      final appId = appIdOf(req.url.queryParameters['appId']);
      final doc = await store.findBackup(id, appId);
      if (doc == null) throw ApiError(404, 'not found');
      return jsonResponse({
        'payload': doc['payload'],
        'createdAt': doc['createdAt'],
      });
    })
    // ------------------------------------------------------------ admin
    ..get('/v1/admin/apps', (Request req) async {
      requireAdmin(req);
      return jsonResponse({'apps': await store.listApps()});
    })
    ..put('/v1/admin/apps/<appId>', (Request req, String appId) async {
      requireAdmin(req);
      final id = appIdOf(appId);
      final doc = validateAppDoc(await readJsonObject(req));
      await store.upsertApp(id, doc);
      appCache.remove(id);
      return jsonResponse({'ok': true, 'appId': id});
    })
    ..get('/v1/admin/stats/<appId>', (Request req, String appId) async {
      requireAdmin(req);
      final days = (int.tryParse(req.url.queryParameters['days'] ?? '') ?? 30)
          .clamp(1, 365);
      return jsonResponse(await store.stats(appIdOf(appId), days));
    });

  return const Pipeline()
      .addMiddleware(accessLog())
      .addMiddleware(securityHeaders())
      .addMiddleware(cors(config.corsOrigin))
      .addMiddleware(errorHandler())
      .addHandler(router.call);
}
