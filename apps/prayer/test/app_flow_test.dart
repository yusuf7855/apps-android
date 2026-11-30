import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_app/data/calc/prayer_times.dart';
import 'package:prayer_app/data/scheduler.dart';
import 'package:prayer_app/state/providers.dart';
import 'package:prayer_app/ui/widgets.dart';

import 'support.dart';

void main() {
  testWidgets('onboarding → pick a city → today\'s times and countdown', (
    tester,
  ) async {
    final notifications = FakeNotificationService(enabled: false);
    final services = await createServices(
      tester,
      onboarded: false,
      cardsDismissed: false,
      notifications: notifications,
    );
    // 30 Nov 2026, 13:30 in Istanbul.
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 13, 30);
    final container = await launchApp(tester, services, clock: clock);

    // Three welcome slides, no paywall, no permission dialog yet.
    expect(find.text('Prayer times you can trust'), findsOneWidget);
    await tap(tester, find.text('Continue'));
    await tap(tester, find.text('Continue'));
    expect(find.text('Your Ramadan companion'), findsOneWidget);
    await tap(tester, find.text('Get started'), 20);

    // The city is the first question.
    expect(find.text('Where do you pray?'), findsOneWidget);
    expect(find.text('Use my location'), findsOneWidget);
    // Popular cities for the language before typing.
    expect(find.text('London'), findsWidgets);
    await tester.enterText(
      find.byKey(const ValueKey('city-search')),
      'kadikoy',
    );
    await pumpFrames(tester, 6);
    expect(find.text('Kadıköy'), findsOneWidget);
    await tap(tester, find.text('Kadıköy'), 30);

    // Home: the place, the next time with its countdown, six times.
    final profile = container.read(profileProvider);
    expect(profile.place!.name, 'Kadıköy');
    expect(profile.place!.zone, 'Europe/Istanbul');
    // English app language → Muslim World League.
    expect(profile.calc.method, CalcMethod.mwl);
    await scrollToTop(tester);
    expect(find.text('Kadıköy'), findsOneWidget);
    expect(find.text('Asr in'), findsOneWidget);
    final calc = container.read(calculatorProvider)!;
    final asr = calc.day(DateTime(2026, 11, 30))[Prayer.asr];
    final left = asr.difference(clock.now);
    String two(int v) => v.toString().padLeft(2, '0');
    expect(
      find.text(
        '${left.inHours}:${two(left.inMinutes % 60)}:${two(left.inSeconds % 60)}',
      ),
      findsOneWidget,
    );
    for (final name in ['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha']) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('now'), findsOneWidget); // Dhuhr is the current time
    // The countdown ticks every second.
    clock.advance(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
    final later = asr.difference(clock.now);
    expect(
      find.text(
        '${later.inHours}:${two(later.inMinutes % 60)}:${two(later.inSeconds % 60)}',
      ),
      findsOneWidget,
    );

    // Notifications: asked once the city is known, then scheduled.
    expect(find.text('Shall we let you know at prayer time?'), findsOneWidget);
    await tap(tester, find.text('Turn on notifications'), 20);
    final pending = notifications.pending.values.toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    expect(pending, isNotEmpty);
    expect(pending.first.title, startsWith('Asr — Kadıköy'));
    expect(pending.first.exact, isTrue);
    expect(pending.every((n) => PlanIds.owns(n.id)), isTrue);

    // Analytics carry no place names.
    final placed = (await events(
      tester,
      services,
    )).where((e) => e.$1 == 'place_selected');
    expect(placed.single.$2, {'source': 'search', 'first': true});
    await unmount(tester);
  });

  testWidgets('the bell turns a time\'s notification off and on', (
    tester,
  ) async {
    final notifications = FakeNotificationService();
    final services = await createServices(
      tester,
      notifications: notifications,
      profile: istanbulProfile(),
    );
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 9, 0);
    final container = await launchApp(tester, services, clock: clock);
    bool hasDhuhr() =>
        notifications.pending.values.any((n) => n.payload == 'prayer:dhuhr');
    expect(hasDhuhr(), isTrue);
    final bells = find.byTooltip('Notification on');
    // Fajr, Dhuhr, Asr, Maghrib, Isha (sunrise is off by default).
    expect(bells, findsNWidgets(5));
    await tap(tester, bells.at(1), 16);
    expect(
      container.read(profileProvider).notifications.isOn(Prayer.dhuhr),
      isFalse,
    );
    expect(find.text('Dhuhr: no notification'), findsOneWidget);
    expect(hasDhuhr(), isFalse);
    await tap(tester, find.byTooltip('Notification off').at(1), 16);
    expect(hasDhuhr(), isTrue);
    await unmount(tester);
  });

  testWidgets('Ramadan: iftar countdown, the day, the dua and the imsakiye', (
    tester,
  ) async {
    final services = await createServices(tester, profile: istanbulProfile());
    // 20 Feb 2027, 16:40 — day 13 of Ramadan 1448, before iftar.
    final clock = FakeClock.istanbul(DateTime(2027, 2, 20), 16, 40);
    final container = await launchApp(tester, services, clock: clock);
    expect(find.text('Iftar in'), findsOneWidget);
    expect(find.text('Day 13 of Ramadan'), findsWidgets);
    final calc = container.read(calculatorProvider)!;
    final iftar = calc.day(DateTime(2027, 2, 20))[Prayer.maghrib];
    expect(iftar.isAfter(clock.now), isTrue);
    // The Ramadan-day verse.
    await reveal(tester, find.text('Verse for day 13 of Ramadan'));
    expect(find.text('Verse for day 13 of Ramadan'), findsOneWidget);
    // The iftar dua unfolds.
    await reveal(tester, find.text('Dua for breaking the fast'));
    await tap(tester, find.text('Dua for breaking the fast'));
    expect(find.textContaining('Allāhumma laka ṣumtu'), findsOneWidget);

    // The imsakiye: every fasting day, today highlighted, Laylat al-Qadr.
    await tap(tester, find.text('Imsakiye').last, 20);
    expect(find.text('Ramadan 1448'), findsOneWidget);
    await reveal(tester, find.text('Laylat al-Qadr (night of power) tonight'));
    expect(
      find.text('Laylat al-Qadr (night of power) tonight'),
      findsOneWidget,
    );
    await unmount(tester);
  });

  testWidgets('after Isha the countdown runs to tomorrow\'s Fajr', (
    tester,
  ) async {
    final services = await createServices(tester, profile: istanbulProfile());
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 23, 30);
    final container = await launchApp(tester, services, clock: clock);
    expect(find.text('Fajr in'), findsOneWidget);
    final fajr = container.read(nextPrayerProvider)!;
    expect(fajr.prayer, Prayer.fajr);
    expect(fajr.day.date, DateTime(2026, 12, 1));
    await unmount(tester);
  });

  testWidgets('favourites: save, list, and the free limit opens premium', (
    tester,
  ) async {
    final services = await createServices(tester, profile: istanbulProfile());
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 10, 0);
    final container = await launchApp(tester, services, clock: clock);
    await reveal(tester, find.byTooltip('Save'));
    await tap(tester, find.byTooltip('Save'));
    expect(container.read(favoritesProvider), hasLength(1));
    expect(find.text('Saved'), findsWidgets);

    await tap(tester, find.text('Verses'), 16);
    expect(find.text('1 of 10 saved'), findsOneWidget);
    // Fill up to the limit straight in the database.
    final book = container.read(verseBookProvider).value!;
    await tester.runAsync(() async {
      final repo = container.read(prayerRepositoryProvider);
      for (final v in book.daily.skip(20).take(9)) {
        await repo.addFavorite(v.ref, DateTime(2026, 11, 29));
      }
    });
    await pumpFrames(tester, 8);
    expect(container.read(favoritesProvider), hasLength(10));
    await tap(tester, find.text('All'), 12);
    final unsaved = book.daily.firstWhere(
      (v) => !container.read(favoriteRefsProvider).contains(v.ref),
    );
    await tap(tester, find.text(book.reference(unsaved, 'en')).first, 16);
    await tap(tester, find.byTooltip('Save'), 20);
    expect(container.read(favoritesProvider), hasLength(10));
    expect(
      (await events(tester, services)).map((e) => e.$1),
      contains('favorites_limit'),
    );
    // The paywall slid up (premium is unavailable in tests: it shows its
    // offline state).
    expect(find.byType(VerseCard), findsNothing);
    await unmount(tester);
  });

  testWidgets('a verse notification tap opens the verse', (tester) async {
    final notifications = FakeNotificationService(
      launchPayload: 'verse:94:5-6',
    );
    final services = await createServices(
      tester,
      notifications: notifications,
      profile: istanbulProfile(),
    );
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 10, 0);
    final container = await launchApp(tester, services, clock: clock);
    await pumpFrames(tester, 10);
    final book = container.read(verseBookProvider).value!;
    expect(find.text(book.surahName(94, 'en')), findsWidgets);
    expect(find.text('94:5-6'), findsWidgets);
    notifications.tap('verse:2:186');
    await pumpFrames(tester, 12);
    expect(find.text(book.surahName(2, 'en')), findsWidgets);
    await unmount(tester);
  });
}
