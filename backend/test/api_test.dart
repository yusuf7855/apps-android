// Integration tests against a real MongoDB.
//
//   MONGO_TEST_URL=mongodb://127.0.0.1:27017/portfolio_test dart test
//
// Skipped when MONGO_TEST_URL is not set.
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:portfolio_backend/portfolio_backend.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:test/test.dart';

const _token = 'test-admin-token-0123456789abcdef';

void main() {
  final mongoUrl = Platform.environment['MONGO_TEST_URL'];
  late Store store;
  late HttpServer server;
  late Uri base;

  setUpAll(() async {
    if (mongoUrl == null) return;
    store = await Store.connect(mongoUrl);
    await store.db.drop();
    await store.ensureIndexes();
    final config = ServerConfig(
      mongoUrl: mongoUrl,
      port: 0,
      adminToken: _token,
    );
    server = await io.serve(
      buildHandler(store, config),
      InternetAddress.loopbackIPv4,
      0,
    );
    base = Uri.parse('http://127.0.0.1:${server.port}');
  });

  tearDownAll(() async {
    if (mongoUrl == null) return;
    await server.close(force: true);
    await store.db.drop();
    await store.close();
  });

  Future<http.Response> get(String path, {Map<String, String>? headers}) =>
      http.get(base.resolve(path), headers: headers);

  Future<http.Response> send(
    String method,
    String path,
    Object body, {
    bool admin = false,
  }) {
    final req = http.Request(method, base.resolve(path))
      ..headers['content-type'] = 'application/json'
      ..body = jsonEncode(body);
    if (admin) req.headers['authorization'] = 'Bearer $_token';
    return http.Client().send(req).then(http.Response.fromStream);
  }

  final skip = mongoUrl == null ? 'MONGO_TEST_URL not set' : null;

  group('api', skip: skip, () {
    test('health', () async {
      final res = await get('/health');
      expect(res.statusCode, 200);
      expect(res.headers['x-content-type-options'], 'nosniff');
    });

    test('admin endpoints require the token', () async {
      expect((await get('/v1/admin/apps')).statusCode, 401);
      expect(
        (await get(
          '/v1/admin/apps',
          headers: {'authorization': 'Bearer wrong'},
        )).statusCode,
        401,
      );
    });

    test('unknown app → 404, then seeded config + portfolio', () async {
      expect((await get('/v1/apps/habit/config')).statusCode, 404);
      final seed =
          jsonDecode(await File('seed/apps.json').readAsString()) as List;
      for (final app in seed) {
        final res = await send(
          'PUT',
          '/v1/admin/apps/${app['id']}',
          app as Object,
          admin: true,
        );
        expect(res.statusCode, 200, reason: res.body);
      }
      final res = await get('/v1/apps/habit/config?platform=android&build=3');
      expect(res.statusCode, 200);
      final body = jsonDecode(res.body) as Map;
      expect(body['config']['habit']['freeLimit'], 4);
      final portfolio = body['portfolio'] as List;
      expect(portfolio.map((a) => a['id']), ['water']);
      // iOS: no app has an App Store id yet → nothing to promote.
      final ios = jsonDecode(
        (await get('/v1/apps/habit/config?platform=ios')).body,
      ) as Map;
      expect(ios['portfolio'], isEmpty);
    });

    test('privacy, terms and support pages', () async {
      final res = await get('/privacy/habit');
      expect(res.statusCode, 200);
      expect(res.headers['content-type'], startsWith('text/html'));
      expect(res.body, contains('Streak — Privacy Policy'));
      final tr = await get(
        '/privacy/habit',
        headers: {'accept-language': 'tr-TR,tr;q=0.9'},
      );
      expect(tr.body, contains('Seri — Gizlilik Politikası'));
      expect((await get('/privacy/habit/tr')).body, contains('Gizlilik'));
      // The seed's per-app facts survive the admin upsert.
      final kids = await get('/privacy/kids/en');
      expect(kids.body, contains('Designed for children'));
      expect(kids.body, isNot(contains('AdMob')));
      expect(
        (await get('/privacy/mood/en')).body,
        contains('your mood check-ins, activities and notes'),
      );
      expect((await get('/terms/kids/en')).statusCode, 200);
      expect((await get('/support/water/tr')).body, contains('Destek'));
      expect((await get('/privacy/habit/de')).statusCode, 404);
      expect((await get('/privacy/nope')).statusCode, 404);
    });

    test('events are validated, stored, and counted as DAU', () async {
      final installId = '1b4e28ba-2fa1-11d2-883f-0016d3cca427';
      final now = DateTime.now().millisecondsSinceEpoch;
      // Same shape AnalyticsService sends.
      final batch = {
        'appId': 'habit',
        'installId': installId,
        'platform': 'android',
        'appVersion': '1.0.0',
        'build': 3,
        'locale': 'tr-TR',
        'events': [
          {
            'name': 'app_open',
            'props': {'session': 1},
            'ts': now,
          },
          {
            'name': 'checkin',
            'props': {'goal': 1, 'note': 'x' * 500},
            'ts': now,
          },
        ],
      };
      final res = await send('POST', '/v1/events', batch);
      expect(res.statusCode, 202, reason: res.body);
      expect(await store.events.count({'appId': 'habit'}), 2);
      final stored = await store.events.findOne({'name': 'checkin'});
      expect((stored!['props']['note'] as String).length, 100);
      expect(await store.dau.count({'appId': 'habit'}), 1);

      // Second batch the same day: still one DAU row.
      expect((await send('POST', '/v1/events', batch)).statusCode, 202);
      expect(await store.dau.count({'appId': 'habit'}), 1);
      final install = await store.installs.findOne({'_id': 'habit:$installId'});
      expect(install!['locale'], 'tr-TR');

      // Validation failures.
      final bad = Map<String, Object?>.from(batch)
        ..['events'] = [
          {'name': 'Bad Name', 'ts': now},
        ];
      expect((await send('POST', '/v1/events', bad)).statusCode, 400);
      final unknownApp = Map<String, Object?>.from(batch)..['appId'] = 'nope';
      expect((await send('POST', '/v1/events', unknownApp)).statusCode, 404);
      final tooMany = Map<String, Object?>.from(batch)
        ..['events'] = List.generate(101, (_) => {'name': 'x', 'ts': now});
      expect((await send('POST', '/v1/events', tooMany)).statusCode, 400);
    });

    test('recent app_error events can be listed', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      final res = await send('POST', '/v1/events', {
        'appId': 'water',
        'installId': '2b4e28ba-2fa1-11d2-883f-0016d3cca427',
        'platform': 'android',
        'appVersion': '1.0.0',
        'build': 1,
        'locale': 'tr-TR',
        'events': [
          {
            'name': 'app_error',
            'props': {'type': 'StateError', 'message': 'boom', 'fatal': false},
            'ts': now,
          },
        ],
      });
      expect(res.statusCode, 202, reason: res.body);
      final errors = await store.recentErrors(
        appId: 'water',
        within: const Duration(hours: 1),
      );
      expect(errors.single['props']['type'], 'StateError');
      expect(
        await store.recentErrors(
          appId: 'habit',
          within: const Duration(hours: 1),
        ),
        isEmpty,
      );
    });

    test('stats aggregate DAU and top events', () async {
      final res = await get(
        '/v1/admin/stats/habit?days=7',
        headers: {'authorization': 'Bearer $_token'},
      );
      expect(res.statusCode, 200);
      final body = jsonDecode(res.body) as Map;
      expect((body['days'] as List).single['dau'], 1);
      expect((body['days'] as List).single['newInstalls'], 1);
      expect(body['totalInstalls'], 1);
      expect((body['topEvents'] as List).first['count'], 2);
    });

    test('encrypted backups: create, conflict, fetch, isolation', () async {
      final id = 'a' * 64;
      final payload = base64.encode(List.generate(200, (i) => i % 256));
      final created = await send('POST', '/v1/backups', {
        'appId': 'habit',
        'id': id,
        'payload': payload,
      });
      expect(created.statusCode, 201, reason: created.body);
      final dup = await send('POST', '/v1/backups', {
        'appId': 'habit',
        'id': id,
        'payload': payload,
      });
      expect(dup.statusCode, 409);

      final fetched = await get('/v1/backups/$id?appId=habit');
      expect(fetched.statusCode, 200);
      expect(jsonDecode(fetched.body)['payload'], payload);

      expect((await get('/v1/backups/$id?appId=water')).statusCode, 404);
      expect((await get('/v1/backups/not-hex?appId=habit')).statusCode, 400);
      final doc = await store.backups.findOne({'_id': id});
      expect(doc!['expiresAt'], isA<DateTime>());
    });

    test('TTL indexes exist', () async {
      final indexes = await store.events.getIndexes();
      final ttl = indexes.firstWhere((i) => i['name'] == 'ttl_received');
      expect(ttl['expireAfterSeconds'], 180 * 24 * 3600);
      final backupIdx = await store.backups.getIndexes();
      expect(backupIdx.any((i) => i['name'] == 'ttl_expires'), isTrue);
    });

    test('backup reads are rate limited', () async {
      var limited = false;
      for (var i = 0; i < 25; i++) {
        final res = await get('/v1/backups/${'b' * 64}?appId=habit');
        if (res.statusCode == 429) {
          limited = true;
          break;
        }
      }
      expect(limited, isTrue);
    });

    test('payload size limit', () async {
      final huge = {
        'appId': 'habit',
        'id': 'c' * 64,
        'payload': 'A' * (3 * 1024 * 1024),
      };
      final res = await send('POST', '/v1/backups', huge);
      expect(res.statusCode, anyOf(413, 429));
    });
  });

  group('units', () {
    test('rate limiter refills over time', () {
      var now = DateTime(2026);
      final limiter = RateLimiter(clock: () => now);
      for (var i = 0; i < 3; i++) {
        expect(limiter.allow('k', perMinute: 3), isTrue);
      }
      expect(limiter.allow('k', perMinute: 3), isFalse);
      now = now.add(const Duration(seconds: 20));
      expect(limiter.allow('k', perMinute: 3), isTrue);
    });

    test('event timestamps outside a sane window are replaced', () {
      final now = DateTime.utc(2026, 11, 29);
      final events = validateEvents([
        {'name': 'a', 'ts': DateTime.utc(2020).millisecondsSinceEpoch},
        {
          'name': 'b',
          'ts': now.subtract(const Duration(hours: 1)).millisecondsSinceEpoch,
        },
      ], now: now);
      expect(events[0]['ts'], now);
      expect(events[1]['ts'], now.subtract(const Duration(hours: 1)));
    });

    test('secureEquals', () {
      expect(secureEquals('abc', 'abc'), isTrue);
      expect(secureEquals('abc', 'abd'), isFalse);
    });
  });
}
