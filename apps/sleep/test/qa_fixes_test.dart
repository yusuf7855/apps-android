// Device-QA fixes: reminders need notifications, the night editor asks
// before throwing input away, quality names keep apart, the Turkish name.
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' as sb;
import 'package:sleep_app/config.dart';
import 'package:sleep_app/data/models.dart';
import 'package:sleep_app/l10n/gen/app_localizations.dart';
import 'package:sleep_app/routes.dart';
import 'package:sleep_app/state/providers.dart';
import 'package:sleep_app/ui/moon.dart';
import 'package:sleep_app/ui/night_sheet.dart';
import 'package:sleep_app/ui/widgets.dart';

/// Notifications the user refuses; the system takes a moment to answer,
/// as when it really shows its permission dialog.
class _Refusing extends FakeNotificationService {
  _Refusing() : super(enabled: false, grantOnRequest: false);

  @override
  Future<bool> requestPermission() {
    sleep(const Duration(milliseconds: 300));
    return super.requestPermission();
  }
}

Future<CoreServices> _services(
  WidgetTester tester, {
  NotificationService? notifications,
  String? locale,
}) async {
  late CoreServices services;
  await tester.runAsync(() async {
    services = await CoreServices.create(
      sleepConfig,
      dbFactory: sb.newDatabaseFactoryMemory(),
      platformInfo: const PlatformInfo(
        platform: 'android',
        version: '1.0.0',
        buildNumber: 1,
        osVersion: 'test',
        deviceModel: 'test',
      ),
      ads: NoopAdsService(),
      notifications: notifications ?? NoopNotificationService(),
      startTimers: false,
    );
    await services.kv.set('settings_onboarding_done', true);
    if (locale != null) await services.kv.set('settings_locale', locale);
  });
  return services;
}

Future<void> _pump(WidgetTester tester, [int frames = 12]) async {
  for (var i = 0; i < frames; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// A large phone, or [small] (360 × 640), at [textScale].
Future<ProviderContainer> _launch(
  WidgetTester tester,
  CoreServices services, {
  double textScale = 1,
  bool small = false,
}) async {
  tester.view.physicalSize = small
      ? const Size(1080, 1920)
      : const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...services.overrides,
        appRoutesProvider.overrideWithValue(sleepRoutes),
      ],
      child: const FactoryApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
      ),
    ),
  );
  await _pump(tester, 20);
  return ProviderScope.containerOf(tester.element(find.byType(FactoryApp)));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _tap(WidgetTester tester, Finder finder, [int frames = 8]) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _pump(tester, frames);
}

Future<void> _resume(WidgetTester tester) async {
  for (final s in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
  await _pump(tester, 6);
}

Finder _switch(String title) => find.descendant(
  of: find.ancestor(
    of: find.text(title),
    matching: find.byType(SettingsSwitchTile),
  ),
  matching: find.byType(Switch),
);

/// A finished night that ended a minute ago (still today).
Night _endedJustNow(String id) {
  final now = DateTime.fromMillisecondsSinceEpoch(
    DateTime.now().millisecondsSinceEpoch,
  );
  var wake = now.subtract(const Duration(minutes: 1));
  if (!Dates.isSameDay(wake, now)) wake = now;
  return Night(
    id: id,
    bedtime: wake.subtract(const Duration(hours: 7)),
    wake: wake,
    quality: 4,
  );
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.text('Settings'));
  await _pump(tester, 16);
  await tester.ensureVisible(find.text('Morning nudge'));
  await _pump(tester, 2);
}

void main() {
  testWidgets('reminders: refused notifications keep the switches off and '
      'say why; once the phone stops asking, where to allow them', (
    tester,
  ) async {
    final notifications = _Refusing();
    final services = await _services(tester, notifications: notifications);
    await tester.runAsync(
      () => SleepRepository(services.db).saveProfile(
        const SleepProfile(bedtimeReminder: false, morningNudge: false),
      ),
    );
    final container = await _launch(tester, services);
    await _openSettings(tester);

    await _tap(tester, find.text('Bedtime reminder'), 12);
    expect(notifications.permissionRequests, 1);
    expect(container.read(profileProvider).bedtimeReminder, isFalse);
    expect(tester.widget<Switch>(_switch('Bedtime reminder')).value, isFalse);
    expect(find.text('Remind me'), findsNothing);
    expect(
      find.text(
        'The reminder needs notifications. Allow them when your phone asks.',
      ),
      findsOneWidget,
    );

    await _tap(tester, find.text('Morning nudge'), 12);
    expect(find.text('Notifications are off'), findsOneWidget);
    expect(
      find.textContaining('Settings › Apps › Drift › Notifications'),
      findsOneWidget,
    );
    await _tap(tester, find.text('Open settings'), 12);
    expect(notifications.settingsOpened, 1);
    expect(container.read(profileProvider).morningNudge, isFalse);

    notifications.grantOnRequest = true;
    await _tap(tester, find.text('Bedtime reminder'), 12);
    await _tap(tester, find.text('Morning nudge'), 12);
    expect(container.read(profileProvider).bedtimeReminder, isTrue);
    expect(container.read(profileProvider).morningNudge, isTrue);
    expect(tester.widget<Switch>(_switch('Bedtime reminder')).value, isTrue);
    expect(find.text('Remind me'), findsOneWidget);

    // Turned off in the system settings: both show off and say so.
    notifications.enabled = false;
    await _resume(tester);
    expect(tester.widget<Switch>(_switch('Bedtime reminder')).value, isFalse);
    expect(tester.widget<Switch>(_switch('Morning nudge')).value, isFalse);
    expect(find.text('Notifications are off for this app'), findsNWidgets(2));
    expect(find.text('Remind me'), findsNothing);
    notifications.enabled = true;
    await _resume(tester);
    expect(tester.widget<Switch>(_switch('Morning nudge')).value, isTrue);

    await _unmount(tester);
  });

  testWidgets('back with a typed note asks before throwing the night away; '
      'the editor cannot be swiped away', (tester) async {
    final services = await _services(tester);
    final night = _endedJustNow('a');
    await tester.runAsync(
      () => SleepRepository(services.db).nights.put(night.id, night),
    );
    final container = await _launch(tester, services);

    await _tap(tester, find.byType(NightTile), 12);
    expect(find.text('Edit night'), findsOneWidget);
    expect(
      tester.widget<BottomSheet>(find.byType(BottomSheet)).enableDrag,
      isFalse,
    );
    // Untouched: back just closes.
    await tester.binding.handlePopRoute();
    await _pump(tester, 12);
    expect(find.text('Edit night'), findsNothing);

    await _tap(tester, find.byType(NightTile), 12);
    await tester.enterText(
      find.descendant(
        of: find.byType(NightSheet),
        matching: find.byType(TextField),
      ),
      'Woke up at 4, back asleep by 5',
    );
    await _pump(tester, 4);
    await tester.binding.handlePopRoute();
    await _pump(tester, 8);
    expect(find.text('Discard your changes?'), findsOneWidget);
    await _tap(tester, find.text('Keep editing'), 8);
    expect(find.text('Woke up at 4, back asleep by 5'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await _pump(tester, 8);
    await _tap(tester, find.text('Discard'), 12);
    expect(find.text('Edit night'), findsNothing);
    expect(container.read(pastNightsProvider).single, night);

    // A new night with a quality picked asks with its own title.
    await _tap(tester, find.text('Log a past night'), 12);
    await _tap(
      tester,
      find.descendant(of: find.byType(NightSheet), matching: find.text('Good')),
    );
    await tester.binding.handlePopRoute();
    await _pump(tester, 8);
    expect(find.text('Discard this night?'), findsOneWidget);
    await _tap(tester, find.text('Discard'), 12);
    expect(container.read(allNightsProvider), hasLength(1));
    await _unmount(tester);
  });

  testWidgets('German at large text on a small phone: the quality names '
      'keep apart', (tester) async {
    final services = await _services(tester, locale: 'de');
    final night = _endedJustNow('a');
    await tester.runAsync(
      () => SleepRepository(services.db).nights.put(night.id, night),
    );
    await _launch(tester, services, textScale: 1.3, small: true);
    await tester.scrollUntilVisible(
      find.byType(NightTile),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await _tap(tester, find.byType(NightTile), 12);
    final picker = find.byType(QualityPicker).last;
    await tester.ensureVisible(picker);
    await _pump(tester, 2);
    final labels = ['Furchtbar', 'Schlecht', 'Okay', 'Gut', 'Super'];
    for (var i = 0; i < labels.length - 1; i++) {
      final left = tester.getRect(
        find.descendant(of: picker, matching: find.text(labels[i])),
      );
      final right = tester.getRect(
        find.descendant(of: picker, matching: find.text(labels[i + 1])),
      );
      expect(
        right.left - left.right,
        greaterThanOrEqualTo(4),
        reason: '${labels[i]} | ${labels[i + 1]}',
      );
    }
    await _unmount(tester);
  });

  testWidgets('"Log a past night" opens on a night not logged yet', (
    tester,
  ) async {
    final services = await _services(tester);
    // Last night and the one before are logged.
    final last = _endedJustNow('a');
    // The same clock times a day earlier (Dates.addDays keeps only the
    // date: that made a 24-hour night the new one overlapped at night).
    DateTime dayBefore(DateTime t) =>
        DateTime(t.year, t.month, t.day - 1, t.hour, t.minute, t.second);
    final before = Night(
      id: 'b',
      bedtime: dayBefore(last.bedtime),
      wake: dayBefore(last.wake!),
      quality: 3,
    );
    await tester.runAsync(
      () =>
          SleepRepository(services.db).nights
              .putAll({last.id: last, before.id: before}),
    );
    await _launch(tester, services);
    await _tap(tester, find.text('Log a past night'), 12);
    final sheet = find.byType(NightSheet);
    final expected = DateFormat.MMMMEEEEd('en')
        .format(Dates.addDays(Dates.today(), -2));
    expect(
      find.descendant(of: sheet, matching: find.text(expected)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: sheet,
        matching: find.text('This overlaps another night.'),
      ),
      findsNothing,
    );
    await _unmount(tester);
  });

  testWidgets('"Night updated" shows at the top, off the list', (tester) async {
    final services = await _services(tester);
    final night = _endedJustNow('a');
    await tester.runAsync(
      () => SleepRepository(services.db).nights.put(night.id, night),
    );
    await _launch(tester, services);
    await _tap(tester, find.byType(NightTile), 12);
    await _tap(
      tester,
      find.descendant(
        of: find.byType(NightSheet),
        matching: find.text('Great'),
      ),
    );
    await _tap(tester, find.text('Save'), 12);
    expect(find.text('Night updated'), findsOneWidget);
    // A toast at the bottom sat on the nights and the big button.
    expect(find.byType(SnackBar), findsNothing);
    final note = tester.getRect(find.byKey(const ValueKey('confirmation')));
    expect(note.bottom, lessThan(tester.getRect(find.byType(NightTile)).top));
    await _unmount(tester);
  });

  testWidgets('German at large text on a small phone: "Heute Nacht" stays '
      'on one line in the tab bar', (tester) async {
    final services = await _services(tester, locale: 'de');
    await _launch(tester, services, textScale: 1.3, small: true);
    // At 130 % it broke over two lines and out of the bar; the tab labels
    // grow to 110 % at most (the test font is too wide to check the line).
    final label = find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Heute Nacht'),
    );
    expect(MediaQuery.textScalerOf(tester.element(label)).scale(10), 11);
    // The page itself keeps the user's size.
    expect(
      MediaQuery.textScalerOf(tester.element(find.byType(AppPage))).scale(10),
      13,
    );
    await _unmount(tester);
  });

  testWidgets("Settings' footer uses the Turkish name", (tester) async {
    final services = await _services(tester, locale: 'tr');
    await _launch(tester, services);
    await tester.tap(find.text('Ayarlar').last);
    await _pump(tester, 16);
    await tester.scrollUntilVisible(
      find.textContaining('Sürüm'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Uyku · Sürüm'), findsOneWidget);
    await _unmount(tester);
  });
}
