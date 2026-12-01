import 'dart:async';
import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast.dart' as sb;
import 'package:sembast/sembast_memory.dart';

const _info = PlatformInfo(
  platform: 'android',
  version: '1.0.0',
  buildNumber: 5,
  osVersion: 'Android 15',
  deviceModel: 'Pixel',
);

Future<LocalDb> _memoryDb() async {
  final db = await newDatabaseFactoryMemory().openDatabase('test.db');
  return LocalDb(db);
}

void main() {
  group('Dates', () {
    test('dayKey roundtrip and DST-safe addDays', () {
      final d = DateTime(2026, 3, 29); // DST change in Europe
      expect(Dates.dayKey(d), '20260329');
      expect(Dates.parseDayKey('20260329'), d);
      expect(Dates.addDays(d, 1), DateTime(2026, 3, 30));
      expect(
        Dates.daysBetween(DateTime(2026, 3, 28), DateTime(2026, 3, 31)),
        3,
      );
    });

    test('startOfWeek is Monday', () {
      expect(Dates.startOfWeek(DateTime(2026, 11, 29)), DateTime(2026, 11, 23));
    });
  });

  group('InterstitialPolicy', () {
    test('respects grace sessions, frequency and interval', () {
      var now = DateTime(2026);
      var sessions = 1;
      final policy = InterstitialPolicy(
        everyNActions: 3,
        minInterval: const Duration(seconds: 60),
        graceSessions: 1,
        sessionCount: () => sessions,
        clock: () => now,
      );
      expect(policy.registerAction(), isFalse); // grace session
      sessions = 2;
      expect(policy.registerAction(), isFalse); // 2 < 3
      expect(policy.registerAction(), isTrue); // 3rd action
      policy.markShown();
      for (var i = 0; i < 2; i++) {
        expect(policy.registerAction(), isFalse);
      }
      expect(policy.registerAction(), isFalse); // interval not passed
      now = now.add(const Duration(seconds: 61));
      expect(policy.registerAction(), isTrue);
    });
  });

  group('RemoteConfig', () {
    test('deepMerge merges nested maps', () {
      final merged = deepMerge(
        {
          'ads': {'enabled': true, 'interstitialEveryN': 4},
          'x': 1,
        },
        {
          'ads': {'interstitialEveryN': 6},
        },
      );
      expect(merged['ads'], {'enabled': true, 'interstitialEveryN': 6});
      expect(merged['x'], 1);
    });

    test('typed accessors and dot-path values', () {
      final rc = RemoteConfig(
        deepMerge(kCoreRemoteDefaults, {
          'habit': {'freeLimit': 7},
          'minBuild': {'android': 9},
          'portfolio': [
            {
              'id': 'water',
              'name': {'en': 'Drop', 'tr': 'Damla'},
              'androidPackage': 'com.x.water',
              'color': '#0EA5E9',
            },
            {'bad': true},
          ],
        }),
      );
      expect(rc.ads.interstitialEveryN, 4);
      expect(rc.value('habit.freeLimit', 5), 7);
      expect(rc.value('habit.missing', 5), 5);
      expect(rc.requiresUpdate(_info), isTrue);
      expect(rc.portfolio, hasLength(1));
      expect(rc.portfolio.first.name('tr'), 'Damla');
      expect(
        rc.portfolio.first.storeUrl('android'),
        'https://play.google.com/store/apps/details?id=com.x.water',
      );
    });
  });

  group('KvStore', () {
    test('persists and reloads values', () async {
      final db = await _memoryDb();
      final kv = await KvStore.open(db.database);
      await kv.set('a', 1);
      await kv.set('b', 'x');
      await kv.set('c', DateTime.fromMillisecondsSinceEpoch(1000));
      await kv.increment('a');
      final again = await KvStore.open(db.database);
      expect(again.getInt('a'), 2);
      expect(again.getString('b'), 'x');
      expect(again.getDate('c'), DateTime.fromMillisecondsSinceEpoch(1000));
      await again.set('b', null);
      expect(again.contains('b'), isFalse);
    });
  });

  group('Backup', () {
    test('codes normalize confusable characters', () {
      final code = BackupCode.generate();
      expect(code, hasLength(16));
      expect(BackupCode.normalize(BackupCode.format(code).toLowerCase()), code);
      expect(BackupCode.normalize('OOOO-IIII-LLLL-0000'), '0000111111110000');
      expect(BackupCode.normalize('too-short'), isNull);
      expect(BackupCode.normalize('UUUU-UUUU-UUUU-UUUU'), isNull);
    });

    test('encrypt/decrypt roundtrip; wrong code fails', () async {
      final code = BackupCode.generate();
      final payload = await BackupCrypto.encrypt('habit', code, '{"a":1}');
      expect(await BackupCrypto.decrypt('habit', code, payload), '{"a":1}');
      expect(
        () => BackupCrypto.decrypt('habit', BackupCode.generate(), payload),
        throwsA(anything),
      );
      expect(
        await BackupCrypto.lookupId('habit', code),
        isNot(await BackupCrypto.lookupId('water', code)),
      );
    });

    test('full create + restore through a fake server', () async {
      final server = <String, String>{};
      final client = MockClient((req) async {
        if (req.method == 'POST' && req.url.path == '/v1/backups') {
          final body = jsonDecode(req.body) as Map;
          server[body['id'] as String] = body['payload'] as String;
          return http.Response('{"ok":true}', 201);
        }
        final id = req.url.pathSegments.last;
        final payload = server[id];
        return payload == null
            ? http.Response('{"error":"not found"}', 404)
            : http.Response(jsonEncode({'payload': payload}), 200);
      });
      final api = ApiClient(
        baseUrl: 'https://api.test',
        appId: 'habit',
        info: _info,
        client: client,
      );
      final db = await _memoryDb();
      final store = db.docs('habits');
      await store.record('h1').put(db.database, {'name': 'Read'});
      final service = BackupService(
        db: db,
        api: api,
        appId: 'habit',
        stores: ['habits'],
      );
      final code = await service.createBackup();
      expect(server, hasLength(1));

      await store.record('h1').delete(db.database);
      await store.record('h2').put(db.database, {'name': 'Other'});
      await service.restore(code.toLowerCase());
      final records = await store.find(db.database);
      expect(records.map((r) => r.key), ['h1']);
      expect(records.first.value['name'], 'Read');

      expect(
        () => service.restore('0000-0000-0000-0000'),
        throwsA(
          isA<BackupException>().having(
            (e) => e.error,
            'error',
            BackupError.notFound,
          ),
        ),
      );
    });
  });

  group('AnalyticsService', () {
    test('queues offline and flushes in batches', () async {
      final batches = <Map<String, Object?>>[];
      final client = MockClient((req) async {
        batches.add(jsonDecode(req.body) as Map<String, Object?>);
        return http.Response('{"accepted":1}', 200);
      });
      final db = await _memoryDb();
      final analytics = AnalyticsService(
        db: db.database,
        api: ApiClient(
          baseUrl: 'https://api.test',
          appId: 'habit',
          info: _info,
          client: client,
        ),
        info: _info,
        installId: 'install-1',
        locale: () => 'tr-TR',
        enabled: () => true,
        batchSize: 2,
      );
      await analytics.log('habit_created', {
        'emoji': '🔥',
        'n': 1,
        'skip': null,
      });
      await analytics.log('Invalid Name');
      await analytics.log('checkin');
      await analytics.log('checkin');
      expect(await analytics.pendingCount(), 3);
      await analytics.flush();
      expect(await analytics.pendingCount(), 0);
      expect(batches, hasLength(2));
      final first = batches.first;
      expect(first['installId'], 'install-1');
      final events = first['events']! as List;
      expect((events.first as Map)['props'], {'emoji': '🔥', 'n': 1});
    });

    test('keeps events when the server is unreachable', () async {
      final db = await _memoryDb();
      final analytics = AnalyticsService(
        db: db.database,
        api: ApiClient(
          baseUrl: 'https://api.test',
          appId: 'habit',
          info: _info,
          client: MockClient((_) async => throw Exception('offline')),
        ),
        info: _info,
        installId: 'i',
        locale: () => 'en',
        enabled: () => true,
      );
      await analytics.log('checkin');
      await analytics.flush();
      expect(await analytics.pendingCount(), 1);
    });
  });

  group('Sessions & review', () {
    test('review is asked only for engaged users, with cooldown', () async {
      final db = await _memoryDb();
      final kv = await KvStore.open(db.database);
      final session = SessionTracker(kv);
      final review = ReviewService(
        kv: kv,
        session: session,
        remote: () => const RemoteConfig(kCoreRemoteDefaults),
        links: const StoreLinks(
          privacyPolicyUrl: 'p',
          termsUrl: 't',
          supportEmail: 's',
        ),
        log: (_, _) {},
      );
      await session.startSession();
      expect(review.isEligible(), isFalse);
      for (var i = 0; i < 4; i++) {
        await session.startSession();
      }
      expect(review.isEligible(), isFalse); // installed today
      expect(
        review.isEligible(now: DateTime.now().add(const Duration(days: 3))),
        isTrue,
      );
      await kv.set('review_prompt_last', DateTime.now());
      expect(
        review.isEligible(now: DateTime.now().add(const Duration(days: 3))),
        isFalse,
      );
    });
  });

  group('Purchases', () {
    test('premium state is cached across restarts', () async {
      final db = await _memoryDb();
      final kv = await KvStore.open(db.database);
      final store = FakePurchaseService(kv, simulateDelay: false);
      expect(store.isPremium, isFalse);
      final products = await store.loadProducts();
      expect(products.map((p) => p.period), contains(ProductPeriod.annual));
      final annual = products.firstWhere(
        (p) => p.period == ProductPeriod.annual,
      );
      expect(annual.weeklyPrice, closeTo(7.69, 0.01));
      expect(await store.purchase(annual), PurchaseOutcome.success);
      final reopened = FakePurchaseService(await KvStore.open(db.database));
      expect(reopened.isPremium, isTrue);
    });
  });

  group('Locales', () {
    final config = AppConfig(
      appId: 'test',
      appName: 'Test',
      seedColor: const Color(0xFF7C5CFF),
      gradient: const [Color(0xFF7C5CFF), Color(0xFFE85DFF)],
      ads: const AdConfig(),
      purchases: const PurchaseConfig(),
      links: const StoreLinks(
        privacyPolicyUrl: 'https://example.com/privacy',
        termsUrl: 'https://example.com/terms',
        supportEmail: 'support@example.com',
      ),
      onboarding: (_) => const [],
      paywallFeatures: (_) => const [],
    );

    test('core is translated into every default locale', () async {
      expect(config.supportedLocales.map((l) => l.languageCode), [
        'en',
        'tr',
        'es',
        'pt',
        'de',
        'fr',
        'id',
      ]);
      for (final locale in config.supportedLocales) {
        expect(CoreLocalizations.delegate.isSupported(locale), isTrue);
        final l10n = await CoreLocalizations.delegate.load(locale);
        expect(l10n.commonSave, isNotEmpty);
      }
      expect(
        config.supportedLocales.map((l) => kLanguageNames[l.languageCode]),
        everyElement(isNotNull),
      );
    });

    test('apps only offer locales their own delegates support', () {
      const app = FactoryApp(localizationsDelegates: [_EnTrOnlyDelegate()]);
      expect(app.effectiveLocales(config), const [Locale('en'), Locale('tr')]);
      expect(
        const FactoryApp().effectiveLocales(config),
        config.supportedLocales,
      );
    });
  });

  testWidgets('opening a sheet dismisses a toast first', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    showToast(ctx, 'Saved');
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Saved'), findsOneWidget);
    unawaited(showAppSheet<void>(ctx, builder: (_) => const Text('Sheet')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Sheet'), findsOneWidget);
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('progress ring announces percent the locale way', (tester) async {
    Future<String?> valueIn(Locale locale) async {
      await tester.pumpWidget(
        Localizations(
          locale: locale,
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: ProgressRing(
              progress: 0.25,
              colors: [Colors.teal, Colors.indigo],
            ),
          ),
        ),
      );
      return tester.getSemantics(find.byType(ProgressRing)).value;
    }

    expect(await valueIn(const Locale('tr')), '%25');
    expect(await valueIn(const Locale('en')), '25%');
  });

  testWidgets('settings values never squeeze the title on small screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: Scaffold(
            body: SettingsTile(
              icon: Icons.language_rounded,
              color: Colors.teal,
              title: 'Dil · Language',
              trailing: const Text(
                'Bahasa Indonesia',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () {},
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final value = tester.getSize(find.text('Bahasa Indonesia'));
    final title = tester.getSize(find.text('Dil · Language'));
    expect(value.width, lessThan(title.width));
  });

  testWidgets('a settings title that fills its line keeps clear of the '
      'value', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingsTile(
            icon: Icons.bedtime_rounded,
            color: Colors.indigo,
            // Long enough to wrap: its first line fills the title's width.
            title: 'Hedef yatış saati hedef yatış saati',
            trailing: const Text('23:00'),
            onTap: () {},
          ),
        ),
      ),
    );
    final title = tester.getRect(find.textContaining('Hedef'));
    final value = tester.getRect(find.text('23:00'));
    // Was 0: "saati23:00".
    expect(value.left - title.right, greaterThanOrEqualTo(8));
  });

  testWidgets('a short settings value is shown whole at large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: SettingsTile(
                icon: Icons.language_rounded,
                color: Colors.teal,
                title: 'Theme',
                // Five letters at 14 × 1.3 in the test font: 91 px.
                trailing: const Text(
                  'Light',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 14),
                ),
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
    // At 40% of the row it was cut ("Sistem" showed as "Siste…").
    final value = tester.renderObject<RenderParagraph>(find.text('Light'));
    expect(value.didExceedMaxLines, isFalse);
  });

  testWidgets('a settings title word longer than the line shrinks instead '
      'of breaking in the middle', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: Scaffold(
            body: Column(
              children: [
                SettingsTile(
                  icon: Icons.privacy_tip_rounded,
                  color: Colors.teal,
                  title: 'Datenschutzerklärung',
                  onTap: () {},
                ),
                SettingsTile(
                  icon: Icons.privacy_tip_rounded,
                  color: Colors.teal,
                  title: 'Kurz',
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    double lines(String text) {
      final p = tester.renderObject<RenderParagraph>(find.text(text));
      return p.size.height /
          p.getFullHeightForCaret(const TextPosition(offset: 0));
    }

    // One line ("Datenschutzerkläru" / "ng" before).
    expect(lines('Datenschutzerklärung'), lessThan(1.5));
    // Titles that fit keep the user's text size.
    expect(
      tester.widget<Text>(find.text('Kurz')).textScaler,
      isNull,
    );
  });

  testWidgets('bar labels shrink to fit instead of losing letters', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(
          seed: Colors.teal,
          gradient: const [Colors.teal, Colors.indigo],
          brightness: Brightness.light,
        ),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 210,
              child: AnimatedBarChart(
                bars: [
                  for (final l in ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt'])
                    BarDatum(label: l, value: 1),
                  const BarDatum(label: 'Paz', value: 1, highlight: true),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    // Each label is laid out on one line, whole ("Cum" showed as "Cu").
    for (final p in tester.renderObjectList<RenderParagraph>(
      find.descendant(
        of: find.byType(AnimatedBarChart),
        matching: find.byType(RichText),
      ),
    )) {
      expect(p.didExceedMaxLines, isFalse, reason: p.text.toPlainText());
    }
    final cell = tester.getSize(find.byType(AnimatedBarChart)).width / 7;
    expect(tester.getRect(find.text('Cum')).width, lessThanOrEqualTo(cell));
  });

  test('portfolio links point at the backend legal pages', () {
    const links = StoreLinks.portfolio(
      appId: 'habit',
      supportEmail: 'help@example.org',
    );
    expect(links.privacyPolicyUrl, '${Env.productionApiBaseUrl}/privacy/habit');
    expect(links.termsUrl, '${Env.productionApiBaseUrl}/terms/habit');
    expect(Uri.parse(links.privacyPolicyUrl).isScheme('https'), isTrue);
  });

  test('DocStore streams react to changes', () async {
    final db = await _memoryDb();
    final docs = DocStore<String>(
      db,
      'items',
      fromMap: (id, m) => m['v']! as String,
      toMap: (v) => {'v': v},
    );
    final emissions = <List<String>>[];
    final sub = docs
        .watchAll(finder: sb.Finder(sortOrders: [sb.SortOrder('v')]))
        .listen(emissions.add);
    await docs.put('1', 'b');
    await docs.put('2', 'a');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await sub.cancel();
    expect(emissions.last, ['a', 'b']);
  });

  group('Notifications', () {
    const channel = NotificationChannel(
      id: 'adhan',
      name: 'Adhan',
      description: 'At prayer time',
      sound: 'adhan',
    );
    final at = DateTime(2027, 2, 20, 18, 5);

    test('the fake remembers what is pending, by id', () async {
      final fake = FakeNotificationService();
      await fake.schedule(
        AppNotification(
          id: 1,
          at: at,
          title: 'Maghrib',
          body: 'Istanbul 18:05',
          channel: channel,
          exact: true,
          payload: 'prayer:maghrib',
        ),
      );
      await fake.scheduleOnce(id: 2, at: at, title: 'Old', body: 'API');
      // The same id replaces what was pending.
      await fake.schedule(
        AppNotification(id: 1, at: at, title: 'Maghrib', body: '18:06'),
      );
      expect(await fake.pendingIds(), {1, 2});
      expect(fake.pending[1]!.body, '18:06');
      expect(fake.pending[1]!.exact, isFalse);
      expect(fake.pending[2]!.title, 'Old');
      await fake.cancel(2);
      expect(fake.pending.keys, [1]);
      await fake.cancelAll();
      expect(await fake.pendingIds(), isEmpty);
    });

    test('exact alarms: state, request, taps and the launch payload', () async {
      final fake = FakeNotificationService(
        exact: ExactAlarms.denied,
        launchPayload: 'verse:2:186',
      );
      expect(await fake.exactAlarms(), ExactAlarms.denied);
      expect(await fake.requestExactAlarms(), ExactAlarms.allowed);
      expect(fake.exactRequests, 1);
      final off = FakeNotificationService(
        enabled: false,
        grantOnRequest: false,
      );
      expect(await off.areEnabled(), isFalse);
      expect(await off.requestPermission(), isFalse);
      off.grantOnRequest = true;
      expect(await off.requestPermission(), isTrue);
      expect((off.permissionRequests, await off.areEnabled()), (2, true));
      expect(await fake.takeLaunchPayload(), 'verse:2:186');
      expect(await fake.takeLaunchPayload(), isNull);
      final taps = <String>[];
      final sub = fake.taps.listen(taps.add);
      fake.tap('prayer:isha');
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(taps, ['prayer:isha']);
    });

    test(
      'noop schedules nothing that fires and reports no exact alarms',
      () async {
        final noop = NoopNotificationService();
        await noop.schedule(
          AppNotification(id: 7, at: at, title: 't', body: 'b'),
        );
        expect(await noop.pendingIds(), {7});
        expect(await noop.exactAlarms(), ExactAlarms.unsupported);
        expect(await noop.takeLaunchPayload(), isNull);
      },
    );

    test('notifications and channels compare by value', () {
      AppNotification n() => AppNotification(
        id: 1,
        at: at,
        title: 't',
        body: 'b',
        channel: channel,
        bigText: true,
        subtitle: 's',
      );
      expect(n(), n());
      expect(n().hashCode, n().hashCode);
      expect(
        n() == AppNotification(id: 1, at: at, title: 't', body: 'b'),
        isFalse,
      );
    });
  });
}

/// Stands in for the generated delegate of an app with only en/tr ARBs.
class _EnTrOnlyDelegate extends LocalizationsDelegate<Object> {
  const _EnTrOnlyDelegate();

  @override
  bool isSupported(Locale locale) =>
      const ['en', 'tr'].contains(locale.languageCode);

  @override
  Future<Object> load(Locale locale) async => Object();

  @override
  bool shouldReload(_EnTrOnlyDelegate old) => false;
}
