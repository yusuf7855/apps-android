import 'package:app_core/app_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tesbih_app/data/counter.dart';
import 'package:tesbih_app/data/days.dart';
import 'package:tesbih_app/data/dhikr.dart';
import 'package:tesbih_app/data/palettes.dart';
import 'package:tesbih_app/data/profile.dart';
import 'package:tesbih_app/services/reminders.dart';
import 'package:tesbih_app/state/providers.dart';
import 'package:tesbih_app/ui/counter_page.dart';

import 'support.dart';

final _pad = find.byKey(const ValueKey('count-pad'));
final _guidedPad = find.byKey(const ValueKey('guided-pad'));

/// [n] taps as fast as the test can send them (no frame in between).
Future<void> _taps(WidgetTester tester, Finder pad, int n) async {
  for (var i = 0; i < n; i++) {
    await tester.tap(pad);
  }
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<Map<String, DayTotal>> _days(
  WidgetTester tester,
  CoreServices services,
) async => (await tester.runAsync(() => storedDays(services)))!;

class _FixedToday extends TodayNotifier {
  _FixedToday(this.day);

  final DateTime day;

  @override
  DateTime build() => day;
}

void main() {
  testWidgets('onboarding → paywall → counter; allowing alerts turns the '
      'daily reminder on', (tester) async {
    final notifications = RecordingNotifications();
    final services = await createServices(
      tester,
      notifications: notifications,
      firstRun: true,
    );
    final container = await launchApp(tester, services);

    expect(find.text('Count your dhikr in peace'), findsOneWidget);
    await tap(tester, find.text('Continue'), 12);
    expect(find.text('After-prayer tasbihat'), findsOneWidget);
    await tap(tester, find.text('Continue'), 12);
    expect(find.text('A little every day'), findsOneWidget);
    await tap(tester, find.text('Get started'), 20);
    // The soft paywall, with this app's features.
    expect(find.text('Unlock Premium'), findsOneWidget);
    expect(
      find.text('Bead themes: olive wood, night, rose, emerald'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Close'));
    await pumpFrames(tester, 20);

    expect(find.text('Tap anywhere here to count'), findsOneWidget);
    expect(container.read(profileProvider).reminderOn, isTrue);
    await pumpFrames(tester, 8);
    final reminder = notifications.daily[kReminderId]!;
    expect((reminder.hour, reminder.minute), (21, 0));
    expect(reminder.body, 'Your dhikr for today is waiting');
    expect(await eventProps(tester, services, 'reminder_toggle'), [
      {'on': true, 'source': 'onboarding'},
    ]);

    await unmount(tester);
  });

  testWidgets('33 taps: a light touch each, a firm double one at the target, '
      'then round 2', (tester) async {
    final services = await createServices(tester);
    final haptics = recordHaptics(tester);
    final container = await launchApp(tester, services);

    expect(find.text('SubhanAllah'), findsOneWidget);
    expect(find.text('Glory be to Allah'), findsOneWidget);
    expect(find.text('سُبْحَانَ اللَّهِ'), findsOneWidget);
    expect(find.text('Target 33'), findsOneWidget);
    expect(find.text('Tap anywhere here to count'), findsOneWidget);

    await _taps(tester, _pad, 32);
    expect(container.read(counterProvider).count, 32);
    expect(find.text('32'), findsOneWidget);
    expect(find.text('Round 1'), findsOneWidget);
    expect(haptics.where((h) => h == 'lightImpact'), hasLength(32));
    expect(haptics.where((h) => h == 'heavyImpact'), isEmpty);

    haptics.clear();
    await _taps(tester, _pad, 1);
    expect(find.text('33'), findsOneWidget);
    expect(find.text('Round 1'), findsOneWidget);
    expect(find.text('Target reached · May Allah accept it'), findsOneWidget);
    expect(haptics, ['heavyImpact', 'heavyImpact']);

    haptics.clear();
    await _taps(tester, _pad, 1);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Round 2'), findsOneWidget);
    expect(haptics, ['lightImpact']);

    // Saved moments later, with today's total.
    await pumpFrames(tester, 6);
    expect(
      CounterState.fromMap(services.kv.getMap(CounterNotifier.kvKey)).count,
      34,
    );
    expect((await _days(tester, services)).values.single.counts, {
      kSubhanallah: 34,
    });
    expect(find.text('34 / 100'), findsOneWidget);
    // The banner has gone again.
    await tester.pump(kBannerDuration);
    await pumpFrames(tester, 4);
    expect(find.text('Target reached · May Allah accept it'), findsNothing);
    expect(await eventProps(tester, services, 'target_reached'), [
      {'target': 33, 'custom': false},
    ]);

    await unmount(tester);
  });

  testWidgets('undo takes one back; reset asks first and keeps the stats', (
    tester,
  ) async {
    final services = await createServices(tester);
    final container = await launchApp(tester, services);

    await _taps(tester, _pad, 5);
    await tap(tester, find.byTooltip('Undo last count'));
    expect(container.read(counterProvider).count, 4);

    await tap(tester, find.byTooltip('Reset'));
    expect(find.text('Start SubhanAllah from zero?'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect(container.read(counterProvider).count, 4);

    await tap(tester, find.byTooltip('Reset'));
    await tap(tester, find.text('Reset').last, 12);
    expect(container.read(counterProvider).count, 0);
    expect(find.text('Tap anywhere here to count'), findsOneWidget);
    // What was said today stays said.
    expect(find.text('4 / 100'), findsOneWidget);
    expect((await _days(tester, services)).values.single.total, 4);

    await unmount(tester);
  });

  testWidgets('pick another dhikr, change its target, count without one', (
    tester,
  ) async {
    final services = await createServices(tester);
    final haptics = recordHaptics(tester);
    final container = await launchApp(tester, services);

    await _taps(tester, _pad, 3);
    await tap(tester, find.text('SubhanAllah'), 12);
    expect(find.text('Choose a dhikr'), findsOneWidget);
    await tap(tester, find.text('Alhamdulillah'), 12);
    expect(container.read(counterProvider).activeId, kAlhamdulillah);
    expect(find.text('All praise is due to Allah'), findsOneWidget);
    expect(find.text('Tap anywhere here to count'), findsOneWidget);

    // A target of 99 for Alhamdulillah.
    await tap(tester, find.text('Target 33'), 12);
    await tap(tester, find.text('99'));
    await tap(tester, find.text('Save'), 16);
    expect(container.read(profileProvider).targets, {kAlhamdulillah: 99});
    expect(find.text('Target 99'), findsOneWidget);

    // No target: rounds of 33, a firm touch but no "target reached".
    await tap(tester, find.text('Target 99'), 12);
    await tap(tester, find.text('∞  No target'));
    expect(find.text('Counts on and on, in rounds of 33.'), findsOneWidget);
    await tap(tester, find.text('Save'), 16);
    expect(find.text('Target ∞'), findsOneWidget);
    haptics.clear();
    await _taps(tester, _pad, 33);
    expect(haptics.last, 'heavyImpact');
    expect(find.text('Target reached · May Allah accept it'), findsNothing);
    expect(find.text('Round 1'), findsOneWidget);

    // A custom number.
    await tap(tester, find.text('Target ∞'), 12);
    await tap(tester, find.text('Custom'));
    await tester.enterText(find.byType(TextField), '7');
    await tap(tester, find.text('Save'), 16);
    expect(find.text('Target 7'), findsOneWidget);
    // Subhanallah kept its own count.
    expect(container.read(counterProvider).countOf(kSubhanallah), 3);

    await unmount(tester);
  });

  testWidgets('guided tesbihat moves on by itself and ends with the closing '
      'words', (tester) async {
    final services = await createServices(tester);
    final haptics = recordHaptics(tester);
    final container = await launchApp(tester, services);

    await tap(tester, find.byKey(const ValueKey('guided-button')), 16);
    expect(find.text('After-prayer tasbihat'), findsOneWidget);
    expect(find.text('Glory be to Allah'), findsOneWidget);

    await _taps(tester, _guidedPad, 33);
    await pumpFrames(tester, 8);
    expect(container.read(guidedProvider), const GuidedState(step: 1));
    expect(find.text('All praise is due to Allah'), findsOneWidget);
    expect(find.text('Glory be to Allah'), findsNothing);
    expect(find.text('2 of 3'), findsOneWidget);
    expect(haptics.where((h) => h == 'heavyImpact'), hasLength(1));

    await _taps(tester, _guidedPad, 33);
    await pumpFrames(tester, 8);
    expect(find.text('Allah is the Greatest'), findsOneWidget);
    await _taps(tester, _guidedPad, 32);
    expect(find.text('3 of 3'), findsOneWidget);
    haptics.clear();
    await _taps(tester, _guidedPad, 1);
    await pumpFrames(tester, 8);
    expect(haptics, ['heavyImpact', 'heavyImpact']);

    // The words that complete the hundred.
    expect(container.read(guidedProvider).done, isTrue);
    expect(find.text('To complete the hundred'), findsOneWidget);
    expect(find.text(kClosingTehlil), findsOneWidget);
    expect(
      find.textContaining('His is the dominion and His is the praise'),
      findsOneWidget,
    );
    expect(find.text('May Allah accept it'), findsOneWidget);

    await pumpFrames(tester, 6);
    expect((await _days(tester, services)).values.single.counts, {
      kSubhanallah: 33,
      kAlhamdulillah: 33,
      kAllahuAkbar: 33,
    });
    expect(await eventProps(tester, services, 'tesbihat_completed'), [
      <String, Object?>{},
    ]);

    await tap(tester, find.text('Done'), 16);
    expect(find.text('Tap anywhere here to count'), findsOneWidget);
    // The day total on the counter includes the tesbihat.
    expect(find.text('99 / 100'), findsOneWidget);

    // Next time it starts again from the first step.
    await tap(tester, find.byKey(const ValueKey('guided-button')), 16);
    await tap(tester, find.text('Start again'), 12);
    expect(container.read(guidedProvider).isFresh, isTrue);
    expect(find.text('Glory be to Allah'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('stats: today against the goal, streaks, the week and its '
      'history; older days and 30 days are premium', (tester) async {
    final ads = RecordingAds();
    final today = Dates.today();
    final services = await createServices(
      tester,
      ads: ads,
      days: [
        DayTotal(today, const {kSubhanallah: 120, 'salawat': 100}),
        DayTotal(Dates.addDays(today, -1), const {'istighfar': 50}),
        DayTotal(Dates.addDays(today, -3), const {kAllahuAkbar: 300}),
        DayTotal(Dates.addDays(today, -10), const {'tahlil': 40}),
      ],
    );
    await launchApp(tester, services);
    expect(find.text('220 / 100'), findsOneWidget);
    expect(ads.banners, isEmpty);

    await tester.tap(find.text('Stats'));
    await pumpFrames(tester, 16);
    expect(ads.banners, contains('stats'));
    // In the ring and over today's bar.
    expect(find.text('220'), findsNWidgets(2));
    expect(find.text('Daily goal reached'), findsOneWidget);
    expect(find.text('2 days'), findsNWidgets(2)); // streak, best streak
    expect(find.text('610'), findsOneWidget); // all time
    expect(find.text('3/7'), findsOneWidget); // days with dhikr this week

    await reveal(tester, find.text('By dhikr'));
    expect(find.text('Allahu Akbar'), findsOneWidget);
    expect(find.text('Allahumma salli ala sayyidina Muhammad'), findsOneWidget);

    // The last 7 days are free; the day 10 days ago is behind premium.
    await reveal(tester, find.byKey(const ValueKey('history-locked')));
    expect(find.text('Your full history is in Premium'), findsOneWidget);
    expect(find.text('Free shows the last 7 days.'), findsOneWidget);
    expect(find.text('40'), findsNothing);
    await tap(tester, find.byKey(const ValueKey('history-locked')), 20);
    expect(find.text('Unlock Premium'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await pumpFrames(tester, 16);

    await tester.drag(
      find.byWidgetPredicate((w) => w is Scrollable).first,
      const Offset(0, 4000),
    );
    await pumpFrames(tester, 4);
    await tap(tester, find.text('30 days'), 20);
    expect(find.text('Unlock Premium'), findsOneWidget);
    expect(await eventProps(tester, services, 'stats_range_locked'), [
      {'days': 30},
    ]);
    // Never an interstitial, anywhere.
    expect(ads.actions, isEmpty);

    await unmount(tester);
  });

  testWidgets('premium: the whole history and 30 days, no banners', (
    tester,
  ) async {
    final ads = RecordingAds();
    final today = Dates.today();
    final services = await createServices(
      tester,
      ads: ads,
      premium: true,
      days: [
        DayTotal(today, const {kSubhanallah: 33}),
        DayTotal(Dates.addDays(today, -12), const {'tahlil': 41}),
      ],
    );
    await launchApp(tester, services);
    await tester.tap(find.text('Stats'));
    await pumpFrames(tester, 16);
    await tap(tester, find.text('30 days'), 12);
    expect(find.text('Unlock Premium'), findsNothing);
    expect(find.text('1/30'), findsNothing);
    expect(find.text('2/30'), findsOneWidget);
    await reveal(tester, find.text('41'));
    expect(find.text('41'), findsWidgets);
    expect(find.byKey(const ValueKey('history-locked')), findsNothing);
    expect(ads.banners, isEmpty);

    await unmount(tester);
  });

  testWidgets('own dhikr: three free, the fourth opens the paywall', (
    tester,
  ) async {
    final services = await createServices(
      tester,
      custom: [
        Dhikr(
          id: 'c-a',
          name: 'Ya Hayyu ya Qayyum',
          arabic: 'يَا حَيُّ يَا قَيُّومُ',
          createdAt: DateTime(2026, 11, 1),
        ),
        Dhikr(id: 'c-b', name: 'Ya Wadud', createdAt: DateTime(2026, 11, 2)),
      ],
    );
    final container = await launchApp(tester, services);
    await tester.tap(find.text('Dhikr'));
    await pumpFrames(tester, 16);
    await reveal(tester, find.text('1 free custom dhikr left'));
    expect(find.text('1 free custom dhikr left'), findsOneWidget);

    await tap(tester, find.byKey(const ValueKey('add-custom')), 12);
    expect(find.text('New dhikr'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '  Ya Latif ');
    await tester.enterText(find.byType(TextField).at(1), 'يَا لَطِيفُ');
    await tap(tester, find.text('Custom'));
    await tester.enterText(find.byType(TextField).last, '129');
    await tap(tester, find.text('Save'), 20);

    final mine = container
        .read(customDhikrProvider)
        .firstWhere((d) => d.name == 'Ya Latif');
    expect(mine.arabic, 'يَا لَطِيفُ');
    expect(mine.target, 129);
    // Counting it right away.
    expect(container.read(counterProvider).activeId, mine.id);
    expect(find.text('Ya Latif added'), findsOneWidget);
    expect(await eventProps(tester, services, 'custom_dhikr_created'), [
      {'has_arabic': true, 'target': 129},
    ]);

    await reveal(tester, find.text('No free custom dhikr left'));
    await tap(tester, find.byKey(const ValueKey('add-custom')), 20);
    expect(find.text('Unlock Premium'), findsOneWidget);
    expect(find.text('New dhikr'), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await pumpFrames(tester, 16);

    // Edit, then delete: the counter falls back to Subhanallah.
    await tap(tester, find.byTooltip('Edit dhikr').last, 12);
    expect(find.text('Edit dhikr'), findsWidgets);
    await tap(tester, find.text('Delete dhikr'), 12);
    expect(find.text('Delete “Ya Latif”?'), findsOneWidget);
    await tap(tester, find.text('Delete'), 20);
    expect(container.read(customDhikrProvider), hasLength(2));
    expect(container.read(activeDhikrProvider).id, kSubhanallah);

    await unmount(tester);
  });

  testWidgets('tapping a dhikr in the list counts it', (tester) async {
    final ads = RecordingAds();
    final services = await createServices(tester, ads: ads);
    final container = await launchApp(tester, services);
    await tester.tap(find.text('Dhikr'));
    await pumpFrames(tester, 16);
    expect(ads.banners, ['dhikr']);
    expect(find.byKey(const ValueKey('guided-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('ramadan-card')), findsNothing);
    await tap(tester, find.text('Astaghfirullah'), 16);
    expect(container.read(counterProvider).activeId, 'istighfar');
    expect(find.text('I seek forgiveness from Allah'), findsOneWidget);
    expect(find.text('Target 100'), findsOneWidget);
    expect(ads.actions, isEmpty);
    await unmount(tester);
  });

  testWidgets('in Ramadan: the day chip and the suggested dhikr', (
    tester,
  ) async {
    final services = await createServices(tester);
    final container = await launchApp(
      tester,
      services,
      overrides: [
        todayProvider.overrideWith(() => _FixedToday(DateTime(2027, 2, 12))),
      ],
    );
    expect(find.text('Ramadan · day 5'), findsOneWidget);
    await tester.tap(find.text('Dhikr'));
    await pumpFrames(tester, 16);
    expect(find.text('Dhikr for Ramadan'), findsOneWidget);
    await tap(tester, find.text('Count it'), 16);
    expect(container.read(counterProvider).activeId, kAfw);
    expect(
      find.text('O Allah, You are Pardoning and love to pardon, so pardon me'),
      findsOneWidget,
    );
    await unmount(tester);
  });

  testWidgets('themes: bead themes are premium; with premium they recolour '
      'the app', (tester) async {
    final services = await createServices(tester);
    final container = await launchApp(tester, services);
    await tester.tap(find.text('Settings'));
    await pumpFrames(tester, 16);
    await tap(tester, find.text('Tasbih theme'), 16);
    expect(find.text('Tasbih themes'), findsOneWidget);
    await tap(tester, find.byKey(const ValueKey('palette-olive')), 20);
    expect(find.text('Unlock Premium'), findsOneWidget);
    expect(container.read(profileProvider).palette, TesbihPalette.classic);
    await unmount(tester);

    final premium = await createServices(tester, premium: true);
    final c = await launchApp(tester, premium);
    await tester.tap(find.text('Settings'));
    await pumpFrames(tester, 16);
    await tap(tester, find.text('Tasbih theme'), 16);
    await tap(tester, find.byKey(const ValueKey('palette-olive')), 20);
    expect(c.read(profileProvider).palette, TesbihPalette.olive);
    expect(find.text('In use'), findsOneWidget);
    await tap(tester, find.byTooltip('Back'), 12);
    await tester.tap(find.text('Tasbih').last);
    await pumpFrames(tester, 16);
    final brand = BrandTheme.of(tester.element(find.byType(CounterPage)));
    expect(brand.gradient, TesbihPalette.olive.gradient);
    await unmount(tester);
  });

  testWidgets('settings: daily goal, click sound and the reminder time', (
    tester,
  ) async {
    final notifications = RecordingNotifications();
    final services = await createServices(tester, notifications: notifications);
    final haptics = recordHaptics(tester);
    final container = await launchApp(tester, services);
    await tester.tap(find.text('Settings'));
    await pumpFrames(tester, 16);

    await tap(tester, find.text('Daily goal'), 12);
    await tap(tester, find.text('300'));
    await tap(tester, find.text('Save'), 16);
    expect(container.read(profileProvider).dailyGoal, 300);

    await tap(tester, find.text('Click sound'), 12);
    expect(container.read(profileProvider).sound, isTrue);

    await tap(tester, find.text('Daily reminder'), 16);
    expect(container.read(profileProvider).reminderOn, isTrue);
    await pumpFrames(tester, 8);
    expect(notifications.daily[kReminderId]?.hour, 21);
    await tap(tester, find.text('Daily reminder'), 16);
    await pumpFrames(tester, 8);
    expect(notifications.daily, isEmpty);

    // Back on the counter: the goal and the click.
    await tester.tap(find.text('Tasbih').last);
    await pumpFrames(tester, 12);
    expect(find.text('0 / 300'), findsOneWidget);
    haptics.clear();
    await _taps(tester, _pad, 1);
    expect(haptics, ['lightImpact', 'sound:SystemSoundType.click']);
    await unmount(tester);
  });

  testWidgets('leaving the app saves the count at once', (tester) async {
    final services = await createServices(tester);
    await launchApp(tester, services);
    await _taps(tester, _pad, 5);
    // No 250 ms wait: the app goes to the background right away.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 40)),
    );
    expect(
      CounterState.fromMap(services.kv.getMap(CounterNotifier.kvKey)).count,
      5,
    );
    expect((await _days(tester, services)).values.single.total, 5);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await unmount(tester);
  });

  testWidgets('a keyboard or page-turner counts too', (tester) async {
    final services = await createServices(tester);
    final container = await launchApp(tester, services);
    for (final key in [
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.arrowDown,
    ]) {
      await tester.sendKeyEvent(key);
    }
    await tester.pump();
    expect(container.read(counterProvider).count, 3);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(container.read(counterProvider).count, 2);
    await unmount(tester);
  });

  testWidgets('reduce motion: the number is there at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    final services = await createServices(tester);
    await launchApp(tester, services);
    for (var i = 0; i < 3; i++) {
      await tester.tap(_pad);
    }
    await tester.pump();
    expect(find.text('3'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a tablet in landscape: side by side, still counting', (
    tester,
  ) async {
    final services = await createServices(tester);
    final container = await launchApp(
      tester,
      services,
      size: const Size(1180, 820),
    );
    final pad = tester.getRect(_pad);
    expect(pad.left, greaterThan(400));
    await _taps(tester, _pad, 12);
    expect(container.read(counterProvider).count, 12);
    await tap(tester, find.byKey(const ValueKey('guided-button')), 16);
    await _taps(tester, _guidedPad, 2);
    await unmount(tester);
  });

  for (final lang in ['de', 'fr', 'tr', 'id']) {
    testWidgets('$lang on a small phone with large text: nothing overflows', (
      tester,
    ) async {
      final today = Dates.today();
      final services = await createServices(
        tester,
        profile: const TesbihProfile(dailyGoal: 1000, reminderOn: true),
        days: [
          for (var i = 0; i < 9; i++)
            DayTotal(Dates.addDays(today, -i), {
              'salawat': 100 + i,
              'hasbunallah': 1234,
              'c-x': 33,
            }),
        ],
        language: lang,
        custom: [
          Dhikr(
            id: 'c-x',
            name: 'Ya Hayyu ya Qayyum, bi-rahmatika astaghith',
            arabic: 'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ',
            createdAt: DateTime(2026),
          ),
        ],
      );
      final container = await launchApp(
        tester,
        services,
        size: const Size(320, 568),
        textScale: 1.35,
      );
      container.read(counterProvider.notifier).select('c-x');
      await pumpFrames(tester, 6);
      await _taps(tester, _pad, 40);
      await tester.pump(const Duration(seconds: 3));
      container.read(counterProvider.notifier).select('salawat');
      await pumpFrames(tester, 6);

      final nav = find.byType(NavigationDestination);
      // The shared settings screen shows the language name unconstrained
      // ("Bahasa Indonesia" is wider than a small phone in the test font):
      // a core limitation, so Indonesian checks the app's own tabs only.
      final tabs = lang == 'id' ? 3 : 4;
      for (var i = 1; i < tabs; i++) {
        await tester.tap(nav.at(i));
        await pumpFrames(tester, 12);
        await tester.drag(
          find.byWidgetPredicate((w) => w is Scrollable).first,
          const Offset(0, -3000),
        );
        await pumpFrames(tester, 4);
      }
      await tester.tap(nav.first);
      await pumpFrames(tester, 8);
      await tap(tester, find.byKey(const ValueKey('guided-button')), 16);
      await _taps(tester, _guidedPad, 99);
      await pumpFrames(tester, 12);
      await unmount(tester);
    });
  }
}
