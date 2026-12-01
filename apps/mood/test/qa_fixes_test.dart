// Device-QA fixes: reminder permission, undo inside sheets, the discard
// question, labels that fit small phones, screen-reader days and the
// app's Turkish name.
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mood_app/config.dart';
import 'package:mood_app/data/models.dart';
import 'package:mood_app/l10n/gen/app_localizations.dart';
import 'package:mood_app/routes.dart';
import 'package:mood_app/state/providers.dart';
import 'package:mood_app/ui/day_sheet.dart';
import 'package:mood_app/ui/entries.dart';
import 'package:mood_app/ui/mood_picker.dart';
import 'package:mood_app/ui/tags.dart';
import 'package:mood_app/ui/widgets.dart';
import 'package:sembast/sembast_memory.dart' as sb;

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
      moodConfig,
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
  final size = small ? const Size(1080, 1920) : const Size(1170, 2532);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...services.overrides,
        appRoutesProvider.overrideWithValue(moodRoutes),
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

Future<void> _seed(
  WidgetTester tester,
  CoreServices services,
  List<MoodEntry> entries,
) => tester.runAsync(
  () =>
      MoodRepository(services.db).entries
          .putAll({for (final e in entries) e.id: e}),
);

/// A check-in today, a few minutes ago (never in the future, never
/// yesterday, whatever the time).
MoodEntry _today(String id, int mood, {String note = ''}) {
  final now = DateTime.now();
  final at = now.subtract(const Duration(minutes: 5));
  return MoodEntry(
    id: id,
    at: Dates.isSameDay(at, now) ? at : now,
    mood: mood,
    note: note,
  );
}

Finder get _reminderSwitch => find.descendant(
  of: find.ancestor(
    of: find.text('Daily reminder'),
    matching: find.byType(SettingsSwitchTile),
  ),
  matching: find.byType(Switch),
);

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

/// Texts under [of] that were cut short (ellipsis or lines dropped).
List<String> _cutShort(WidgetTester tester, Finder of) => [
  for (final p in tester.renderObjectList<RenderParagraph>(
    find.descendant(of: of, matching: find.byType(RichText)),
  ))
    if (p.didExceedMaxLines) p.text.toPlainText(),
];

void main() {
  testWidgets('reminder: refused notifications keep the switch off and say '
      'why; once the phone stops asking, where to allow them', (tester) async {
    final notifications = _Refusing();
    final services = await _services(tester, notifications: notifications);
    // Switched off earlier, so turning it on asks.
    await tester.runAsync(
      () =>
          MoodRepository(services.db)
              .saveProfile(const MoodProfile(reminderOn: false)),
    );
    final container = await _launch(tester, services);
    await tester.tap(find.text('Settings'));
    await _pump(tester, 16);
    await tester.ensureVisible(find.text('Daily reminder'));
    await _pump(tester, 2);

    // First refusal: off, with a word on why.
    await _tap(tester, find.text('Daily reminder'), 12);
    expect(notifications.permissionRequests, 1);
    expect(container.read(currentProfileProvider).reminderOn, isFalse);
    expect(tester.widget<Switch>(_reminderSwitch).value, isFalse);
    expect(find.text('Reminder time'), findsNothing);
    expect(
      find.text(
        'The reminder needs notifications. Allow them when your phone asks.',
      ),
      findsOneWidget,
    );

    // Second refusal: the phone won't ask again, so say where to go, with
    // a way there.
    await _tap(tester, find.text('Daily reminder'), 12);
    expect(find.text('Notifications are off'), findsOneWidget);
    expect(
      find.textContaining('Settings › Apps › Hue › Notifications'),
      findsOneWidget,
    );
    await _tap(tester, find.text('Open settings'), 12);
    expect(notifications.settingsOpened, 1);
    expect(container.read(currentProfileProvider).reminderOn, isFalse);
    expect(tester.widget<Switch>(_reminderSwitch).value, isFalse);

    // Allowed at last: on.
    notifications.grantOnRequest = true;
    await _tap(tester, find.text('Daily reminder'), 12);
    expect(container.read(currentProfileProvider).reminderOn, isTrue);
    expect(tester.widget<Switch>(_reminderSwitch).value, isTrue);
    expect(find.text('Reminder time'), findsOneWidget);

    // Turned off in the system settings: back in the app the switch shows
    // off and says so; allowed again, on again.
    notifications.enabled = false;
    await _resume(tester);
    expect(tester.widget<Switch>(_reminderSwitch).value, isFalse);
    expect(find.text('Notifications are off for this app'), findsOneWidget);
    expect(find.text('Reminder time'), findsNothing);
    notifications.enabled = true;
    await _resume(tester);
    expect(tester.widget<Switch>(_reminderSwitch).value, isTrue);

    await _unmount(tester);
  });

  testWidgets('a reminder on by default while notifications are off shows '
      'off, and one tap asks for them', (tester) async {
    final notifications = FakeNotificationService(enabled: false);
    final services = await _services(tester, notifications: notifications);
    final container = await _launch(tester, services);
    await tester.tap(find.text('Settings'));
    await _pump(tester, 16);
    await tester.ensureVisible(find.text('Daily reminder'));
    await _pump(tester, 2);
    expect(tester.widget<Switch>(_reminderSwitch).value, isFalse);
    expect(find.text('Notifications are off for this app'), findsOneWidget);
    await _tap(tester, find.text('Daily reminder'), 12);
    expect(notifications.permissionRequests, 1);
    expect(tester.widget<Switch>(_reminderSwitch).value, isTrue);
    expect(container.read(currentProfileProvider).reminderOn, isTrue);
    await _unmount(tester);
  });

  testWidgets('deleting an activity offers Undo inside the sheet', (
    tester,
  ) async {
    final services = await _services(tester);
    final container = await _launch(tester, services);
    final tag = await tester.runAsync(
      () => MoodRepository(services.db).addTag('🧘', 'Yoga'),
    );
    await tester.tap(find.text('Settings'));
    await _pump(tester, 16);
    await _tap(tester, find.text('Activities'), 12);
    final sheet = find.byType(ManageTagsSheet);
    await _tap(tester, find.byTooltip('Delete'));
    await _tap(tester, find.widgetWithText(TextButton, 'Delete'), 12);
    expect(container.read(customTagsProvider).value, isEmpty);
    // Undo where the eye is: in the sheet, not under it.
    final undo = find.descendant(of: sheet, matching: find.text('Undo'));
    expect(undo, findsOneWidget);
    expect(
      find.descendant(of: sheet, matching: find.text('Activity deleted')),
      findsOneWidget,
    );
    expect(tester.hitTestOnBinding(tester.getCenter(undo)), isNotNull);
    await _tap(tester, undo, 12);
    expect(container.read(customTagsProvider).value!.single.id, tag!.id);
    expect(find.text('Undo'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('deleting a check-in from a day offers Undo inside that day', (
    tester,
  ) async {
    final services = await _services(tester);
    await _seed(tester, services, [_today('a', 4, note: 'Lunch with Ana')]);
    final container = await _launch(tester, services);
    final today = DateFormat.MMMMEEEEd('en').format(DateTime.now());
    await _tap(tester, find.bySemanticsLabel(RegExp('^$today, ')).first, 12);
    final daySheet = find.byType(DaySheet);
    expect(daySheet, findsOneWidget);
    await _tap(
      tester,
      find.descendant(of: daySheet, matching: find.byType(EntryTile)),
      12,
    );
    await _tap(tester, find.text('Delete check-in'), 12);
    expect(container.read(allEntriesProvider), isEmpty);
    final undo = find.descendant(of: daySheet, matching: find.text('Undo'));
    expect(undo, findsOneWidget);
    await _tap(tester, undo, 12);
    expect(container.read(allEntriesProvider).single.note, 'Lunch with Ana');
    expect(
      find.descendant(of: daySheet, matching: find.byType(EntryTile)),
      findsOneWidget,
    );
    await _unmount(tester);
  });

  testWidgets('back with a typed note asks before throwing it away; the '
      'sheet cannot be swiped away', (tester) async {
    final services = await _services(tester);
    await _seed(tester, services, [_today('a', 4)]);
    final container = await _launch(tester, services);

    // Untouched: back just closes.
    await _tap(tester, find.byType(EntryTile), 12);
    expect(find.text('Edit check-in'), findsOneWidget);
    expect(
      tester.widget<BottomSheet>(find.byType(BottomSheet)).enableDrag,
      isFalse,
    );
    await tester.binding.handlePopRoute();
    await _pump(tester, 12);
    expect(find.text('Edit check-in'), findsNothing);

    // A note typed: back asks; "Keep editing" keeps it.
    await _tap(tester, find.byType(EntryTile), 12);
    await tester.enterText(
      find.descendant(
        of: find.byType(EntrySheet),
        matching: find.byType(TextField),
      ),
      'Long walk by the sea',
    );
    await _pump(tester, 4);
    await tester.binding.handlePopRoute();
    await _pump(tester, 8);
    expect(find.text('Discard your changes?'), findsOneWidget);
    await _tap(tester, find.text('Keep editing'), 8);
    expect(find.text('Edit check-in'), findsOneWidget);
    expect(find.text('Long walk by the sea'), findsOneWidget);

    // "Discard" closes without saving.
    await tester.binding.handlePopRoute();
    await _pump(tester, 8);
    expect(find.text('Discard your changes?'), findsOneWidget);
    await _tap(tester, find.text('Discard'), 12);
    expect(find.text('Edit check-in'), findsNothing);
    expect(container.read(allEntriesProvider).single.note, isEmpty);

    // A new check-in with a face picked asks with its own title.
    final today = DateFormat.MMMMEEEEd('en').format(DateTime.now());
    await _tap(tester, find.bySemanticsLabel(RegExp('^$today, ')).first, 12);
    await _tap(tester, find.text('Add a check-in'), 12);
    expect(find.text('New check-in'), findsOneWidget);
    await _tap(
      tester,
      find.descendant(
        of: find.byType(EntrySheet),
        matching: find.text('Great'),
      ),
    );
    await tester.binding.handlePopRoute();
    await _pump(tester, 8);
    expect(find.text('Discard this check-in?'), findsOneWidget);
    await _tap(tester, find.text('Discard'), 12);
    expect(find.text('New check-in'), findsNothing);
    expect(container.read(allEntriesProvider), hasLength(1));
    await _unmount(tester);
  });

  testWidgets('German at large text on a small phone: the mood names under '
      'the faces keep apart', (tester) async {
    final services = await _services(tester, locale: 'de');
    await _launch(tester, services, textScale: 1.3, small: true);
    // Shrunk to fit, "Furchtbar" and "Schlecht" ran into each other.
    final picker = find.byType(MoodPicker).first;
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

  for (final scale in [1.0, 1.3]) {
    testWidgets('Turkish on a 360 dp phone at text ×$scale: the month average '
        'and the stat captions are not cut short', (tester) async {
      final services = await _services(tester, locale: 'tr');
      await _seed(tester, services, [_today('a', 5)]);
      await _launch(tester, services, textScale: scale, small: true);

      await tester.tap(find.text('Takvim').last);
      await _pump(tester, 16);
      final summary = find.ancestor(
        of: find.text('Ay ortalaması'),
        matching: find.byType(AppCard),
      );
      await tester.ensureVisible(summary.last);
      await _pump(tester, 4);
      // Was "Harik…": the mood's name and the average on one line.
      expect(find.text('5,0'), findsOneWidget);
      expect(_cutShort(tester, summary.last), isEmpty);

      await tester.tap(find.text('Analiz').last);
      await _pump(tester, 16);
      // Was "Ortalama ruh …".
      expect(find.text('Ortalama ruh hâli'), findsOneWidget);
      expect(_cutShort(tester, find.byType(StatTile)), isEmpty);
      await _unmount(tester);
    });
  }

  testWidgets('every day of the month is its own button for screen readers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final services = await _services(tester);
    await _seed(tester, services, [_today('a', 5)]);
    await _launch(tester, services);
    await tester.tap(find.text('Calendar').last);
    await _pump(tester, 16);
    final today = DateFormat.MMMMd('en').format(DateTime.now());
    // One node per day (the month used to be a single merged node).
    expect(
      tester.getSemantics(find.bySemanticsLabel('$today, Great')),
      containsSemantics(label: '$today, Great', isButton: true),
    );
    final yesterday = Dates.addDays(Dates.today(), -1);
    if (yesterday.month == DateTime.now().month) {
      final label = DateFormat.MMMMd('en').format(yesterday);
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
    await _unmount(tester);
    semantics.dispose();
  });

  testWidgets('"Check-in updated" shows at the top, off the list', (
    tester,
  ) async {
    final services = await _services(tester);
    await _seed(tester, services, [_today('a', 4)]);
    await _launch(tester, services);
    await _tap(tester, find.byType(EntryTile), 12);
    await _tap(
      tester,
      find.descendant(
        of: find.byType(EntrySheet),
        matching: find.text('Great'),
      ),
    );
    await _tap(tester, find.text('Save'), 12);
    expect(find.text('Check-in updated'), findsOneWidget);
    // A toast at the bottom sat on today's check-ins.
    expect(find.byType(SnackBar), findsNothing);
    final note = tester.getRect(find.byKey(const ValueKey('confirmation')));
    expect(note.bottom, lessThan(tester.getRect(find.byType(EntryTile)).top));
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
    expect(find.textContaining('Hal · Sürüm'), findsOneWidget);
    await _unmount(tester);
  });
}
