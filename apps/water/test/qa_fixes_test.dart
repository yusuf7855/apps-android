// Device-QA classes of problems: reminders without permission, controls
// that silently did nothing or ran off the row, drinks logged in the
// future, empty stats that read as data, large-text layout.
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:water_app/config.dart';
import 'package:water_app/data/models.dart';
import 'package:water_app/demo.dart';
import 'package:water_app/l10n/gen/app_localizations.dart';
import 'package:water_app/state/providers.dart';
import 'package:water_app/ui/edit_sheets.dart';
import 'package:water_app/ui/widgets.dart';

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

Finder get _remindersSwitch => find.descendant(
  of: find.ancestor(
    of: find.text('Reminders'),
    matching: find.byType(SettingsSwitchTile),
  ),
  matching: find.byType(Switch),
);

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.text('Settings'));
  await pumpFrames(tester, 12);
  await reveal(tester, find.text('Reminders'));
  await tester.ensureVisible(find.text('Reminders'));
  await pumpFrames(tester, 2);
}

/// Types [hour]:[minute] into the open time picker (24-hour clock) and
/// confirms.
Future<void> _pickTime(WidgetTester tester, int hour, int minute) async {
  await tester.tap(find.byIcon(Icons.keyboard_outlined));
  await pumpFrames(tester, 3);
  final fields = find.descendant(
    of: find.byType(Dialog),
    matching: find.byType(TextField),
  );
  await tester.enterText(fields.at(0), '$hour'.padLeft(2, '0'));
  await tester.enterText(fields.at(1), '$minute'.padLeft(2, '0'));
  await pumpFrames(tester, 2);
  await tester.tap(find.text('OK'));
  await pumpFrames(tester, 8);
}

void main() {
  testWidgets('reminders: never on without notifications; refusals say why '
      'and lead to the settings', (tester) async {
    final notifications = _Refusing();
    final services = await createServices(tester, notifications: notifications);
    final container = await launchApp(tester, services);
    await _openSettings(tester);

    // On by default, but never allowed: shown off, with the reason.
    expect(container.read(currentProfileProvider).remindersEnabled, isTrue);
    expect(tester.widget<Switch>(_remindersSwitch).value, isFalse);
    expect(find.text('Notifications are blocked for this app'), findsOneWidget);
    expect(find.text('Interval'), findsNothing);

    await tap(tester, find.text('Reminders'), 12);
    expect(notifications.permissionRequests, 1);
    expect(tester.widget<Switch>(_remindersSwitch).value, isFalse);
    expect(
      find.text(
        'Reminders need notifications. Allow them when your phone asks.',
      ),
      findsOneWidget,
    );

    await tap(tester, find.text('Reminders'), 12);
    expect(find.text('Notifications are off'), findsOneWidget);
    await tap(tester, find.text('Open settings'), 12);
    expect(notifications.settingsOpened, 1);
    expect(tester.widget<Switch>(_remindersSwitch).value, isFalse);

    notifications.grantOnRequest = true;
    await tap(tester, find.text('Reminders'), 12);
    expect(tester.widget<Switch>(_remindersSwitch).value, isTrue);
    expect(find.text('Interval'), findsOneWidget);

    notifications.enabled = false;
    await resume(tester);
    expect(tester.widget<Switch>(_remindersSwitch).value, isFalse);
    expect(find.text('Notifications are blocked for this app'), findsOneWidget);
    expect(find.text('Interval'), findsNothing);
    await unmount(tester);
  });

  testWidgets('reminder window: an end before the start is refused out '
      'loud; the interval is picked from a sheet', (tester) async {
    tester.platformDispatcher.alwaysUse24HourFormatTestValue = true;
    final services = await createServices(
      tester,
      notifications: FakeNotificationService(),
    );
    final container = await launchApp(tester, services);
    await _openSettings(tester);

    // From 22:00 while they end at 21:00: nothing saved, and why.
    await tap(tester, find.text('From'), 8);
    await _pickTime(tester, 22, 0);
    expect(container.read(currentProfileProvider).startMinutes, 9 * 60);
    expect(find.text('The start must be before the end.'), findsOneWidget);

    // A valid start is saved.
    await tap(tester, find.text('From'), 8);
    await _pickTime(tester, 10, 30);
    expect(container.read(currentProfileProvider).startMinutes, 10 * 60 + 30);

    // Interval: a sheet with the choices.
    await tap(tester, find.text('Interval'), 8);
    await tap(tester, find.text('Every 3 hours'), 8);
    expect(container.read(currentProfileProvider).intervalHours, 3);
    expect(find.text('Every 3 h, 10:30–21:00'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('history with nothing logged shows dashes, not "0 ml"', (
    tester,
  ) async {
    final services = await createServices(tester);
    await launchApp(tester, services);
    await tester.tap(find.text('History'));
    await pumpFrames(tester, 12);
    for (final label in ['Daily average', 'Best day']) {
      final tile = find.ancestor(
        of: find.text(label),
        matching: find.byType(AppCard),
      );
      expect(
        find.descendant(of: tile, matching: find.text('–')),
        findsOneWidget,
        reason: label,
      );
    }
    await unmount(tester);
  });

  testWidgets('an entry cannot be moved to a time still to come', (
    tester,
  ) async {
    final intake = Intake(
      id: 'i',
      ml: 250,
      at: DateTime.now().add(const Duration(hours: 2)),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(
          seed: waterConfig.seedColor,
          gradient: waterConfig.gradient,
          brightness: Brightness.light,
        ),
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          ...CoreLocalizations.localizationsDelegates,
        ],
        home: Scaffold(
          body: EditIntakeSheet(intake: intake, unit: VolumeUnit.ml),
        ),
      ),
    );
    await tester.pump();
    expect(find.text("That time hasn't come yet."), findsOneWidget);
    final save = tester.widget<GradientButton>(find.byType(GradientButton));
    expect(save.onPressed, isNull);
  });

  testWidgets('closing the custom amount sheet without adding shows no ad', (
    tester,
  ) async {
    final ads = RecordingAds();
    final services = await createServices(tester, ads: ads);
    final container = await launchApp(tester, services);
    await tap(tester, find.text('Custom'), 8);
    expect(find.byType(CustomAmountSheet), findsOneWidget);
    await back(tester);
    expect(find.byType(CustomAmountSheet), findsNothing);
    expect(ads.actions, isEmpty);
    expect(container.read(todayTotalProvider), 0);

    await tap(tester, find.text('Custom'), 8);
    await tap(tester, find.text('Add 300 ml'), 12);
    expect(container.read(todayTotalProvider), 300);
    expect(ads.actions, ['custom_add']);
    await unmount(tester);
  });

  for (final lang in ['de', 'tr']) {
    testWidgets('$lang, 360 × 640, text × 1.3: every screen fits', (
      tester,
    ) async {
      final services = await createServices(
        tester,
        locale: lang,
        notifications: FakeNotificationService(),
      );
      await tester.runAsync(() => seedWaterDemo(services));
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
      Future<void> scrollThrough() async {
        for (var i = 0; i < 6; i++) {
          await tester.drag(pageScrollable, const Offset(0, -400));
          await pumpFrames(tester, 3);
        }
      }

      await scrollThrough();
      for (final tab in [l10n.navHistory, l10n.navSettings]) {
        await tester.tap(find.text(tab));
        await pumpFrames(tester, 16);
        await scrollThrough();
      }
      // The interval sheet, from the reminder rows.
      await tap(tester, find.text(l10n.interval), 8);
      expect(find.text(l10n.everyHours(4)), findsOneWidget);
      await unmount(tester);
    });
  }
}
