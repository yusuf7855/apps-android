// Vakit as a release build sees it: Turkish first, no premium for sale,
// platform scrolling.
import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_app/state/providers.dart';

import 'support.dart';

void main() {
  testWidgets('no store keys: no premium anywhere, extras simply work', (
    tester,
  ) async {
    final notifications = FakeNotificationService();
    final services = await createServices(
      tester,
      profile: istanbulProfile(),
      notifications: notifications,
      sellsPremium: false,
    );
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 10, 0);
    final container = await launchApp(tester, services, clock: clock);
    expect(container.read(premiumAvailableProvider), isFalse);
    expect(container.read(premiumUnlockedProvider), isTrue);

    // Settings: no premium card, no restore.
    await tap(tester, find.text('Settings'), 16);
    expect(find.text('Go Premium'), findsNothing);
    await reveal(tester, find.text('Terms of Use'));
    expect(find.text('Restore purchases'), findsNothing);
    await scrollToTop(tester);

    // Verses: no "x of 10" counter, no PRO badge; past ten favourites.
    await tap(tester, find.text('Verses'), 16);
    expect(find.textContaining(' of 10 saved'), findsNothing);
    expect(find.byType(PremiumBadge), findsNothing);
    final book = container.read(verseBookProvider).value!;
    await tester.runAsync(() async {
      final repo = container.read(prayerRepositoryProvider);
      for (final v in book.daily.take(10)) {
        await repo.addFavorite(v.ref, DateTime(2026, 11, 29));
      }
    });
    await pumpFrames(tester, 6);
    final result = await tester.runAsync(
      () => container
          .read(prayerActionsProvider)
          .toggleFavorite(book.daily[20].ref),
    );
    expect(result, FavoriteResult.added);

    // Notifications: the extra verse slots are open, no badge.
    final router = container.read(routerProvider);
    router.push('/settings/notifications').ignore();
    await pumpFrames(tester, 12);
    expect(find.text('Verse 2'), findsOneWidget);
    expect(find.byType(PremiumBadge), findsNothing);
    await unmount(tester);
  });

  testWidgets('home and pages scroll with Android physics', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      final services = await createServices(tester, profile: istanbulProfile());
      final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 10, 0);
      await launchApp(tester, services, clock: clock);
      final home = tester.state<ScrollableState>(pageScrollable);
      expect(home.position.physics, isNot(isA<BouncingScrollPhysics>()));
      // Pulled down at the top, the page stays put.
      await tester.drag(pageScrollable, const Offset(0, 800));
      await tester.pump(const Duration(milliseconds: 50));
      expect(home.position.pixels, 0);
      await unmount(tester);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('a fresh install speaks Turkish, whatever the phone says', (
    tester,
  ) async {
    final services = await createServices(tester, onboarded: false);
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 10, 0);
    final container = await launchApp(
      tester,
      services,
      clock: clock,
      locale: null,
    );
    expect(container.read(languageProvider), 'tr');
    expect(find.text('Namaz vakitleri her an yanınızda'), findsOneWidget);
    expect(find.byKey(const ValueKey('language-pill')), findsOneWidget);
    expect(find.text('Türkçe'), findsOneWidget);
    // Switch to English from the pill: everything re-renders at once.
    await tap(tester, find.byKey(const ValueKey('language-pill')));
    await tap(tester, find.byKey(const ValueKey('language-en')));
    expect(find.text('Prayer times, always with you'), findsOneWidget);
    expect(container.read(languageProvider), 'en');
    await unmount(tester);
  });

  testWidgets('home: light icons over the sky, a scrim once it scrolls away', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(top: 72); // 24 dp
    addTearDown(tester.view.resetPadding);
    final services = await createServices(tester, profile: istanbulProfile());
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 10, 0);
    await launchApp(tester, services, clock: clock);
    StatusBarScrim scrim() => tester.widget(find.byType(StatusBarScrim));
    expect(scrim().covered, isFalse);
    expect(scrim().idleStyle!.statusBarIconBrightness, Brightness.light);
    await tester.drag(pageScrollable, const Offset(0, -900));
    await pumpFrames(tester, 4);
    expect(scrim().covered, isTrue);
    expect(find.byKey(const ValueKey('status-bar-scrim')), findsOneWidget);
    await scrollToTop(tester);
    expect(scrim().covered, isFalse);
    await unmount(tester);
  });
}
