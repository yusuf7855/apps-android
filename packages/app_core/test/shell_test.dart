// The shared shell: default language and the language picker, premium
// entry points when the build sells no premium, and scroll physics.
import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' as sb;

const _info = PlatformInfo(
  platform: 'android',
  version: '1.0.0',
  buildNumber: 1,
  osVersion: 'test',
  deviceModel: 'test',
);

AppConfig _config({Locale? defaultLocale}) => AppConfig(
  appId: 'shell_test',
  appName: 'Shell',
  seedColor: const Color(0xFF0F766E),
  gradient: const [Color(0xFF0F766E), Color(0xFF312E81)],
  ads: const AdConfig(),
  purchases: const PurchaseConfig(),
  links: const StoreLinks(
    privacyPolicyUrl: 'https://example.com/privacy',
    termsUrl: 'https://example.com/terms',
    supportEmail: 'support@example.com',
  ),
  defaultLocale: defaultLocale,
  appNames: const {'tr': 'Kabuk'},
  showPaywallAfterOnboarding: true,
  askNotificationsInOnboarding: false,
  onboarding: (_) => const [
    OnboardingPageData(emoji: '🕌', title: 'One', body: 'First'),
    OnboardingPageData(emoji: '🔔', title: 'Two', body: 'Second'),
  ],
  paywallFeatures: (_) => const [PaywallFeature(Icons.star, 'Everything')],
);

final _routes = <RouteBase>[
  GoRoute(path: '/', builder: (c, s) => const SettingsPage()),
  GoRoute(
    path: '/long',
    builder: (c, s) => AppPage(
      title: 'Long',
      slivers: [
        SliverList.list(
          children: [
            for (var i = 0; i < 40; i++)
              SizedBox(height: 60, child: Text('Row $i')),
          ],
        ),
      ],
    ),
  ),
];

Future<CoreServices> _services(
  WidgetTester tester,
  AppConfig config, {
  bool onboarded = true,
  bool sellsPremium = true,
}) async {
  late CoreServices services;
  await tester.runAsync(() async {
    final db = await LocalDb.open(
      config.appId,
      factory: sb.newDatabaseFactoryMemory(),
    );
    final kv = await KvStore.open(db.database);
    services = await CoreServices.create(
      config,
      dbFactory: sb.newDatabaseFactoryMemory(),
      platformInfo: _info,
      ads: NoopAdsService(),
      notifications: FakeNotificationService(),
      purchases: FakePurchaseService(
        kv,
        simulateDelay: false,
        configured: sellsPremium,
      ),
      startTimers: false,
    );
    if (onboarded) await services.kv.set('settings_onboarding_done', true);
  });
  return services;
}

Future<ProviderContainer> _launch(
  WidgetTester tester,
  CoreServices services,
) async {
  tester.view.physicalSize = const Size(1080, 2160);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...services.overrides,
        appRoutesProvider.overrideWithValue(_routes),
      ],
      child: const FactoryApp(),
    ),
  );
  await _pump(tester);
  return ProviderScope.containerOf(tester.element(find.byType(FactoryApp)));
}

/// Real async work (sembast) between frames; never pumpAndSettle (the
/// aurora background animates forever).
Future<void> _pump(WidgetTester tester, [int frames = 10]) async {
  for (var i = 0; i < frames; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  group('language', () {
    testWidgets('the app default wins over the device until the user picks', (
      tester,
    ) async {
      final services = await _services(
        tester,
        _config(defaultLocale: const Locale('tr')),
      );
      final container = await _launch(tester, services);
      // The device (tests: en-US) is ignored: Turkish.
      expect(container.read(preferredLocaleProvider), const Locale('tr'));
      expect(find.text('Ayarlar'), findsOneWidget);
      // The row says which language, and is findable in English too.
      expect(find.text('Dil · Language'), findsOneWidget);
      expect(find.text('Türkçe'), findsOneWidget);
      // The app's own name for the language (as on the home screen).
      expect(container.read(appConfigProvider).nameFor('tr'), 'Kabuk');
      expect(container.read(appConfigProvider).nameFor('de'), 'Shell');
      await tester.scrollUntilVisible(
        find.textContaining('Kabuk ·'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 4000));
      await _pump(tester, 4);

      await tester.tap(find.byKey(const ValueKey('settings-language')));
      await _pump(tester);
      // Every language in its own name; no "system" for an app with a
      // default language.
      for (final name in ['English', 'Deutsch', 'Bahasa Indonesia']) {
        expect(find.text(name), findsOneWidget);
      }
      expect(find.text('Sistem varsayılanı'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('language-en')));
      await _pump(tester);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(container.read(settingsProvider).localeCode, 'en');
      await _unmount(tester);
    });

    testWidgets('apps without a default follow the device and offer it', (
      tester,
    ) async {
      final services = await _services(tester, _config());
      final container = await _launch(tester, services);
      expect(container.read(preferredLocaleProvider), isNull);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('System default'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('settings-language')));
      await _pump(tester);
      expect(find.byKey(const ValueKey('language-')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('language-tr')));
      await _pump(tester);
      expect(find.text('Ayarlar'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('onboarding: the language pill re-renders at once', (
      tester,
    ) async {
      final services = await _services(
        tester,
        _config(defaultLocale: const Locale('tr')),
        onboarded: false,
      );
      final container = await _launch(tester, services);
      expect(find.byKey(const ValueKey('language-pill')), findsOneWidget);
      expect(find.text('Türkçe'), findsOneWidget);
      expect(find.text('Devam et'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('language-pill')));
      await _pump(tester);
      await tester.tap(find.byKey(const ValueKey('language-de')));
      await _pump(tester);
      expect(find.text('Deutsch'), findsOneWidget);
      expect(find.text('Weiter'), findsOneWidget);
      expect(container.read(settingsProvider).localeCode, 'de');
      await _unmount(tester);
    });
  });

  testWidgets('onboarding: the language pill gets the room the skip button '
      'leaves (a small phone, large text)', (tester) async {
    final services = await _services(tester, _config(), onboarded: false);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _launch(tester, services);
    tester.view.physicalSize = const Size(1080, 1920); // 360 × 640
    await _pump(tester, 4);
    // Half of the free row cut "Deutsch" to "De…" (and "English" here).
    final label = tester.renderObject<RenderParagraph>(find.text('English'));
    expect(label.didExceedMaxLines, isFalse);
    await _unmount(tester);
  });

  group('premium without store keys', () {
    testWidgets('no premium card, no restore, features unlocked', (
      tester,
    ) async {
      final services = await _services(tester, _config(), sellsPremium: false);
      final container = await _launch(tester, services);
      expect(container.read(premiumAvailableProvider), isFalse);
      expect(container.read(premiumProvider), isFalse);
      expect(container.read(premiumUnlockedProvider), isTrue);
      expect(find.text('Go Premium'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Terms of Use'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Restore purchases'), findsNothing);
      expect(find.text('Simulate premium'), findsNothing);
      await _unmount(tester);
    });

    testWidgets('a stray /paywall link closes itself', (tester) async {
      final services = await _services(tester, _config(), sellsPremium: false);
      final container = await _launch(tester, services);
      unawaited(container.read(routerProvider).push('/paywall?source=test'));
      await _pump(tester);
      expect(find.byType(PaywallPage), findsNothing);
      expect(find.text('Settings'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('no paywall after onboarding either', (tester) async {
      final services = await _services(
        tester,
        _config(),
        onboarded: false,
        sellsPremium: false,
      );
      await _launch(tester, services);
      await tester.tap(find.text('Skip'));
      await _pump(tester, 16);
      expect(find.byType(PaywallPage), findsNothing);
      expect(find.text('Settings'), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('with keys: the card, restore and a locked feature', (
      tester,
    ) async {
      final services = await _services(tester, _config());
      final container = await _launch(tester, services);
      expect(container.read(premiumAvailableProvider), isTrue);
      expect(container.read(premiumUnlockedProvider), isFalse);
      expect(find.text('Go Premium'), findsOneWidget);
      await tester.tap(find.text('Go Premium'));
      await _pump(tester, 16);
      expect(find.byType(PaywallPage), findsOneWidget);
      await _unmount(tester);
    });

    testWidgets('paywall on a 360 × 640 phone, Turkish, text × 1.3: plan '
        'titles stay whole, only the button is pinned', (tester) async {
      final services = await _services(tester, _config());
      await tester.runAsync(() => services.kv.set('settings_locale', 'tr'));
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final container = await _launch(tester, services);
      tester.view.physicalSize = const Size(1080, 1920);
      unawaited(container.read(routerProvider).push('/paywall?source=test'));
      await _pump(tester, 16);
      expect(find.byType(PaywallPage), findsOneWidget);

      // "Yıllık" with its "%85 tasarruf" badge: the badge moves under the
      // title instead of breaking it (and nothing overflows).
      final annual = find.text('Yıllık');
      await tester.scrollUntilVisible(
        annual,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await _pump(tester, 2);
      final badge = find.textContaining('tasarruf');
      expect(
        tester.getRect(badge).top,
        greaterThanOrEqualTo(tester.getRect(annual).bottom - 1),
      );

      // Restore, terms and the auto-renew note scroll with the plans; the
      // footer is the purchase button alone.
      final restore = find.text('Satın alımları geri yükle');
      await tester.scrollUntilVisible(
        restore,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.descendant(of: find.byType(ListView), matching: restore),
        findsOneWidget,
      );
      final scaffold = tester.widget<Scaffold>(
        find.descendant(
          of: find.byType(PaywallPage),
          matching: find.byType(Scaffold),
        ),
      );
      expect(
        find.descendant(
          of: find.byWidget(scaffold.bottomNavigationBar!),
          matching: find.byType(TextButton),
        ),
        findsNothing,
      );
      await _unmount(tester);
    });
  });

  testWidgets('Android pages scroll with clamping physics, not bouncing', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      final services = await _services(tester, _config());
      final container = await _launch(tester, services);
      container.read(routerProvider).go('/long');
      await _pump(tester);
      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      expect(scrollable.position.physics, isNot(isA<BouncingScrollPhysics>()));
      // Pulling down at the top doesn't move the page off screen.
      await tester.drag(find.text('Row 0'), const Offset(0, 900));
      await tester.pump(const Duration(milliseconds: 50));
      expect(scrollable.position.pixels, 0);
      await _unmount(tester);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('a scrim behind the status bar once content scrolls under it', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(top: 72); // 24 dp
    addTearDown(tester.view.resetPadding);
    final services = await _services(tester, _config());
    final container = await _launch(tester, services);
    container.read(routerProvider).go('/long');
    await _pump(tester);
    // At the top: the title below the status bar, nothing behind the bar.
    expect(tester.getTopLeft(find.text('Long')).dy, greaterThanOrEqualTo(24));
    expect(find.byKey(const ValueKey('status-bar-scrim')), findsNothing);
    SystemUiOverlayStyle barStyle() => tester
        .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.byType(AnnotatedRegion<SystemUiOverlayStyle>).last,
        )
        .value;
    expect(barStyle().statusBarIconBrightness, Brightness.dark);
    // Scrolled: the page's background behind the bar, the title under it.
    await tester.drag(find.text('Row 3'), const Offset(0, -400));
    await _pump(tester, 4);
    expect(find.byKey(const ValueKey('status-bar-scrim')), findsOneWidget);
    final scrim = tester.getRect(
      find.byKey(const ValueKey('status-bar-scrim')),
    );
    expect((scrim.top, scrim.height), (0.0, 24.0));
    expect(barStyle().statusBarIconBrightness, Brightness.dark);
    await _unmount(tester);
  });

  testWidgets('sheets cover the tab bar (root navigator)', (tester) async {
    final shellRoutes = <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (c, s, shell) => Scaffold(
          body: shell,
          bottomNavigationBar: NavigationBar(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: shell.goBranch,
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home), label: 'One'),
              NavigationDestination(icon: Icon(Icons.star), label: 'Two'),
            ],
          ),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (c, s) => Scaffold(
                  body: Center(
                    child: Builder(
                      builder: (c) => TextButton(
                        onPressed: () => showAppSheet<void>(
                          c,
                          builder: (_) => const SizedBox(
                            height: 200,
                            child: Center(child: Text('Sheet')),
                          ),
                        ),
                        child: const Text('Open'),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/two', builder: (c, s) => const Text('Page two')),
            ],
          ),
        ],
      ),
    ];
    final services = await _services(tester, _config());
    tester.view.physicalSize = const Size(1080, 2160);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...services.overrides,
          appRoutesProvider.overrideWithValue(shellRoutes),
        ],
        child: const FactoryApp(),
      ),
    );
    await _pump(tester);
    await tester.tap(find.text('Open'));
    await _pump(tester);
    expect(find.text('Sheet'), findsOneWidget);
    // The sheet's route is the root navigator's, above the whole shell.
    final sheet = tester.element(find.text('Sheet'));
    expect(Navigator.of(sheet), same(Navigator.of(sheet, rootNavigator: true)));
    // Its barrier dims the whole screen, the tab bar included.
    final barrier = tester.getRect(find.byType(ModalBarrier).last);
    final navBar = tester.getRect(find.byType(NavigationBar));
    expect(barrier.top, 0);
    expect(barrier.bottom, greaterThanOrEqualTo(navBar.bottom));
    // The tab bar can't be reached under it: a tap closes the sheet.
    await tester.tapAt(Offset(navBar.center.dx, 100));
    await _pump(tester);
    expect(find.text('Sheet'), findsNothing);
    expect(find.text('Page two'), findsNothing);
    await _unmount(tester);
  });
}
