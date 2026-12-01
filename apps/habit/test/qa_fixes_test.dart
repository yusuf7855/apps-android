// Device-QA classes of problems: reminders without permission, typed
// input lost on back, deleting without undo, toasts over the add button,
// labels that don't match the day shown, large-text layout.
import 'dart:async';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_app/demo.dart';
import 'package:habit_app/l10n/gen/app_localizations.dart';
import 'package:habit_app/services/reminder_scheduler.dart';
import 'package:habit_app/state/providers.dart';
import 'package:habit_app/ui/habit_detail_page.dart';
import 'package:habit_app/ui/today_page.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// Notifications the user refuses. The system takes a moment to answer,
/// as when it really shows its permission dialog (an instant answer means
/// it no longer asks).
class _Refusing extends FakeNotificationService {
  _Refusing() : super(enabled: false, grantOnRequest: false);

  @override
  Future<bool> requestPermission() {
    sleep(const Duration(milliseconds: 300));
    return super.requestPermission();
  }
}

Finder get _eveningSwitch => find.descendant(
  of: find.ancestor(
    of: find.text('Evening reminder'),
    matching: find.byType(SettingsSwitchTile),
  ),
  matching: find.byType(Switch),
);

Future<void> _push(WidgetTester tester, String location) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(FactoryApp)),
  );
  unawaited(container.read(routerProvider).push<void>(location));
  await pumpFrames(tester, 12);
}

void main() {
  testWidgets('evening reminder: never on without notifications; refusals '
      'say why and lead to the settings', (tester) async {
    final notifications = _Refusing();
    final services = await createServices(tester, notifications: notifications);
    await seedHabits(tester, services, [habit('h1', 'Read')]);
    final container = await launchApp(tester, services);
    await tester.tap(find.text('Settings'));
    await pumpFrames(tester, 12);
    await tester.ensureVisible(find.text('Evening reminder'));
    await pumpFrames(tester, 2);

    // On by default, but notifications were never allowed: shown off,
    // with the reason, and no time row.
    expect(container.read(eveningReminderProvider).enabled, isTrue);
    expect(tester.widget<Switch>(_eveningSwitch).value, isFalse);
    expect(find.text('Notifications are blocked for this app'), findsOneWidget);
    expect(find.text('Reminder'), findsNothing);

    // First refusal: still off, with a word on why.
    await tap(tester, find.text('Evening reminder'), 12);
    expect(notifications.permissionRequests, 1);
    expect(tester.widget<Switch>(_eveningSwitch).value, isFalse);
    expect(
      find.text(
        'The reminder needs notifications. Allow them when your phone asks.',
      ),
      findsOneWidget,
    );

    // The phone stopped asking: where to allow them, one tap away.
    await tap(tester, find.text('Evening reminder'), 12);
    expect(find.text('Notifications are off'), findsOneWidget);
    expect(
      find.textContaining('Settings › Apps › Streak › Notifications'),
      findsOneWidget,
    );
    await tap(tester, find.text('Open settings'), 12);
    expect(notifications.settingsOpened, 1);
    expect(tester.widget<Switch>(_eveningSwitch).value, isFalse);

    // Allowed: on, with its time.
    notifications.grantOnRequest = true;
    await tap(tester, find.text('Evening reminder'), 12);
    expect(tester.widget<Switch>(_eveningSwitch).value, isTrue);
    expect(find.text('Reminder'), findsOneWidget);

    // Turned off in the system settings: back in the app it shows off.
    notifications.enabled = false;
    await resume(tester);
    expect(tester.widget<Switch>(_eveningSwitch).value, isFalse);
    expect(find.text('Notifications are blocked for this app'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('habit reminder: a refusal keeps the editor switch off', (
    tester,
  ) async {
    final notifications = _Refusing();
    final services = await createServices(tester, notifications: notifications);
    await seedHabits(tester, services, [
      habit('h1', 'Read', reminderMinutes: 8 * 60),
    ]);
    await launchApp(tester, services);

    // An existing reminder, but notifications are blocked: off, and why.
    await _push(tester, '/habit/h1/edit');
    final reminder = find.byType(Switch);
    await reveal(tester, reminder);
    await tester.ensureVisible(reminder);
    await pumpFrames(tester, 2);
    expect(tester.widget<Switch>(reminder).value, isFalse);
    expect(find.text('Notifications are blocked for this app'), findsOneWidget);

    await tap(tester, reminder, 12);
    expect(notifications.permissionRequests, 1);
    expect(tester.widget<Switch>(reminder).value, isFalse);
    expect(
      find.text(
        'The reminder needs notifications. Allow them when your phone asks.',
      ),
      findsOneWidget,
    );

    notifications.grantOnRequest = true;
    await tap(tester, reminder, 12);
    expect(tester.widget<Switch>(reminder).value, isTrue);
    // The time it had comes back.
    expect(
      find.text(
        const TimeOfDay(hour: 8, minute: 0).format(tester.element(reminder)),
      ),
      findsOneWidget,
    );
    await unmount(tester);
  });

  testWidgets('editor: back asks before throwing away what was typed, and '
      'only then', (tester) async {
    final services = await createServices(tester);
    await seedHabits(tester, services, [habit('h1', 'Read')]);
    final container = await launchApp(tester, services);

    // Nothing typed: back just closes.
    await _push(tester, '/habit/new');
    expect(find.text('New habit'), findsOneWidget);
    await back(tester);
    expect(find.text('New habit'), findsNothing);

    // A name: back asks; "Keep editing" keeps it.
    await _push(tester, '/habit/new');
    await tester.enterText(find.byType(TextField), 'Stretch');
    await pumpFrames(tester, 2);
    await back(tester);
    expect(find.text('Discard this habit?'), findsOneWidget);
    expect(find.text("What you entered won't be saved."), findsOneWidget);
    await tap(tester, find.text('Keep editing'), 10);
    expect(find.text('New habit'), findsOneWidget);
    expect(find.text('Stretch'), findsOneWidget);

    // The close button asks too; "Discard" leaves without saving.
    await tap(tester, find.byTooltip('Close'), 10);
    expect(find.text('Discard this habit?'), findsOneWidget);
    await tap(tester, find.text('Discard'), 12);
    expect(find.text('New habit'), findsNothing);
    expect(container.read(activeHabitsProvider), hasLength(1));
    final discarded = [
      for (final e in await events(tester, services))
        if (e.$1 == 'habit_discarded') e.$2,
    ];
    expect(discarded, [
      {'new': true},
    ]);

    // Saving never asks.
    await _push(tester, '/habit/new');
    await tester.enterText(find.byType(TextField), 'Stretch');
    await tap(tester, find.text('Save'), 16);
    expect(find.text('Discard this habit?'), findsNothing);
    expect(find.text('New habit'), findsNothing);
    expect(container.read(activeHabitsProvider), hasLength(2));

    // Editing: unchanged closes; a changed goal asks.
    await _push(tester, '/habit/h1/edit');
    await back(tester);
    expect(find.text('Edit habit'), findsNothing);
    await _push(tester, '/habit/h1/edit');
    await tap(tester, find.byIcon(Icons.add_rounded).last);
    await back(tester);
    expect(find.text('Discard your changes?'), findsOneWidget);
    await tap(tester, find.text('Discard'), 12);
    expect(find.text('Edit habit'), findsNothing);
    expect(container.read(activeHabitsProvider).first.goal, 1);
    await unmount(tester);
  });

  testWidgets('deleting offers Undo (habit and history come back), and the '
      'toast never covers the add button', (tester) async {
    final services = await createServices(tester);
    final today = Dates.today();
    await seedHabits(
      tester,
      services,
      [habit('h1', 'Read'), habit('h2', 'Walk', order: 1)],
      counts: {
        'h1': {for (var d = 1; d <= 3; d++) Dates.addDays(today, -d): 1},
      },
    );
    final container = await launchApp(tester, services);
    expect(container.read(habitStatsProvider('h1')).currentStreak, 3);

    // Long-press menu → delete → confirm.
    await tester.longPress(find.text('Read'));
    await pumpFrames(tester, 8);
    await tap(tester, find.text('Delete habit'), 8);
    expect(
      find.text('This deletes the habit and its whole history.'),
      findsOneWidget,
    );
    await tap(tester, find.text('Delete'), 12);
    expect(container.read(activeHabitsProvider).map((h) => h.id), ['h2']);
    expect(find.text('Habit deleted'), findsOneWidget);
    final fab = tester.getRect(find.byType(AddHabitButton));
    final toast = tester.getRect(find.byType(SnackBar));
    expect(fab.overlaps(toast), isFalse);

    await tap(tester, find.text('Undo'), 12);
    expect(container.read(activeHabitsProvider).map((h) => h.id), ['h1', 'h2']);
    expect(container.read(habitLogsProvider).value!['h1'], hasLength(3));
    expect(container.read(habitStatsProvider('h1')).currentStreak, 3);

    // From the editor (opened from the detail page): back on Today, the
    // toast is there, above the add button, and Undo works.
    await _push(tester, '/habit/h2');
    await _push(tester, '/habit/h2/edit');
    await tap(tester, find.text('Delete habit'), 8);
    await tap(tester, find.text('Delete'), 16);
    expect(find.byType(TodayPage), findsOneWidget);
    expect(find.text('Edit habit'), findsNothing);
    expect(find.text('Habit deleted'), findsOneWidget);
    expect(
      tester
          .getRect(find.byType(AddHabitButton))
          .overlaps(tester.getRect(find.byType(SnackBar))),
      isFalse,
    );
    await tap(tester, find.text('Undo'), 12);
    expect(container.read(activeHabitsProvider), hasLength(2));
    await unmount(tester);
  });

  testWidgets('archiving says so, with Undo', (tester) async {
    final services = await createServices(tester);
    await seedHabits(tester, services, [
      habit('h1', 'Read'),
      habit('h2', 'Walk', order: 1),
    ]);
    final container = await launchApp(tester, services);

    await tester.longPress(find.text('Read'));
    await pumpFrames(tester, 8);
    await tap(tester, find.text('Archive'), 12);
    expect(container.read(archivedHabitsProvider).single.id, 'h1');
    expect(find.text('Habit archived'), findsOneWidget);
    await tap(tester, find.text('Undo'), 12);
    expect(container.read(archivedHabitsProvider), isEmpty);

    // From the detail page: it closes, the toast stays.
    await _push(tester, '/habit/h2');
    await tap(tester, find.text('Archive'), 12);
    expect(find.byType(HabitDetailPage), findsNothing);
    expect(container.read(archivedHabitsProvider).single.id, 'h2');
    expect(find.text('Habit archived'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a day with nothing scheduled is a rest day, not "0 of 0"; '
      'another day picked in the strip shows its own date', (tester) async {
    final services = await createServices(tester);
    final today = Dates.today();
    final otherDay = today.weekday == 7 ? 1 : today.weekday + 1;
    await seedHabits(tester, services, [
      habit('h1', 'Gym', weekdays: [otherDay]),
    ]);
    await launchApp(tester, services);
    expect(find.text('Rest day'), findsWidgets);
    expect(find.text('Nothing scheduled for this day.'), findsWidgets);
    expect(find.text('0 of 0 done'), findsNothing);

    // Yesterday, picked in the week strip: its date over the greeting, and
    // a way back to today.
    final semantics = tester.ensureSemantics();
    final day = Dates.addDays(today, -1);
    final format = DateFormat.MMMMEEEEd('en');
    expect(find.text(format.format(today)), findsOneWidget);
    expect(find.byTooltip('Back to today'), findsNothing);
    await tap(
      tester,
      find.bySemanticsLabel(RegExp(RegExp.escape(format.format(day)))),
      8,
    );
    expect(find.text(format.format(day)), findsOneWidget);
    expect(find.text(format.format(today)), findsNothing);
    await tap(tester, find.byTooltip('Back to today'), 8);
    expect(find.text(format.format(today)), findsOneWidget);
    expect(find.byTooltip('Back to today'), findsNothing);
    semantics.dispose();
    await unmount(tester);
  });

  testWidgets('stats: "This week" counts the calendar week; with no habits '
      'the page offers to add one', (tester) async {
    final services = await createServices(tester);
    final today = Dates.today();
    await seedHabits(
      tester,
      services,
      [habit('h1', 'Read', createdAt: Dates.addDays(today, -30))],
      counts: {
        'h1': {for (var d = 0; d < 7; d++) Dates.addDays(today, -d): 1},
      },
    );
    await launchApp(tester, services);
    await tester.tap(find.text('Stats'));
    await pumpFrames(tester, 24);
    final tile = find.ancestor(
      of: find.text('This week'),
      matching: find.byType(AppCard),
    );
    expect(
      find.descendant(of: tile, matching: find.text('${today.weekday}')),
      findsOneWidget,
    );
    await unmount(tester);

    final empty = await createServices(tester);
    await launchApp(tester, empty);
    await tester.tap(find.text('Stats'));
    await pumpFrames(tester, 12);
    expect(find.text('Plant your first habit'), findsOneWidget);
    await tap(tester, find.text('Add habit'), 16);
    expect(find.text('New habit'), findsOneWidget);
    await unmount(tester);
  });

  for (final lang in ['de', 'tr']) {
    testWidgets('$lang, 360 × 640, text × 1.3: every screen fits, tab labels '
        'stay on one line', (tester) async {
      final services = await createServices(tester, locale: lang);
      await tester.runAsync(() => seedHabitDemo(services));
      await launchApp(
        tester,
        services,
        size: const Size(360, 640),
        textScale: 1.3,
      );
      final l10n = lookupAppLocalizations(Locale(lang));
      // Tab labels grow with the text only up to 110 %.
      expect(
        MediaQuery.textScalerOf(tester.element(find.text(l10n.navSettings)))
            .scale(10),
        closeTo(11, 0.01),
      );

      final scrollable = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      );
      Future<void> scrollThrough() async {
        for (var i = 0; i < 6; i++) {
          await tester.drag(scrollable.first, const Offset(0, -400));
          await pumpFrames(tester, 3);
        }
      }

      await scrollThrough();
      for (final tab in [l10n.navStats, l10n.navSettings]) {
        await tester.tap(find.text(tab));
        await pumpFrames(tester, 16);
        await scrollThrough();
      }
      final container = ProviderScope.containerOf(
        tester.element(find.byType(FactoryApp)),
      );
      final first = container.read(activeHabitsProvider).first;
      await _push(tester, '/habit/${first.id}');
      await scrollThrough();
      await _push(tester, '/habit/${first.id}/edit');
      await scrollThrough();
      await unmount(tester);
    });
  }

  test('heatmap month labels never overlap or run off the end', () {
    MonthLabel l(double x, String text) => (x: x, width: 24, text: text);
    // The first (partial) month gives way to the next one close by.
    expect(
      placeMonthLabels([
        l(0, 'Aug'),
        l(19, 'Sep'),
        l(114, 'Oct'),
      ], maxWidth: 320).map((p) => p.text),
      ['Sep', 'Oct'],
    );
    // Room enough: all of them, where their weeks start.
    expect(placeMonthLabels([l(0, 'Aug'), l(76, 'Sep')], maxWidth: 320), [
      l(0, 'Aug'),
      l(76, 'Sep'),
    ]);
    // The last one moves left to stay inside.
    expect(placeMonthLabels([l(0, 'Nov'), l(304, 'Dec')], maxWidth: 320).last, (
      x: 296.0,
      width: 24.0,
      text: 'Dec',
    ));
  });

  test('Turkish: restoring an archived habit is not "undo"', () {
    final tr = lookupAppLocalizations(const Locale('tr'));
    expect(tr.unarchive, isNot(tr.undo));
    expect(tr.limitWatchAd, isNot(contains('slot')));
    expect(tr.slotUnlocked, isNot(contains('slot')));
  });
}
