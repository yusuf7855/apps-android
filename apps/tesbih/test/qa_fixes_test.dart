import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tesbih_app/data/dhikr.dart';
import 'package:tesbih_app/state/providers.dart';
import 'package:tesbih_app/ui/widgets.dart';

import 'support.dart';

/// Notifications the user refuses, the system taking a moment to answer
/// as when it really shows its permission dialog.
class _Refusing extends FakeNotificationService {
  _Refusing() : super(enabled: false, grantOnRequest: false);

  @override
  Future<bool> requestPermission() {
    sleep(const Duration(milliseconds: 300));
    return super.requestPermission();
  }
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
  await pumpFrames(tester, 6);
}

void main() {
  testWidgets('reminder: on only with notifications allowed; says why, then '
      'where to allow them; follows the system setting on resume', (
    tester,
  ) async {
    final notifications = _Refusing();
    final services = await createServices(tester, notifications: notifications);
    final container = await launchApp(tester, services);
    await tester.tap(find.text('Settings'));
    await pumpFrames(tester, 16);
    await reveal(tester, find.text('Daily reminder'));

    await tap(tester, find.text('Daily reminder'), 12);
    expect(notifications.permissionRequests, 1);
    expect(container.read(profileProvider).reminderOn, isFalse);
    expect(tester.widget<Switch>(_reminderSwitch).value, isFalse);
    expect(find.text('Reminder time'), findsNothing);
    expect(
      find.text(
        'The reminder needs notifications. Allow them when your phone asks.',
      ),
      findsOneWidget,
    );

    await tap(tester, find.text('Daily reminder'), 12);
    expect(find.text('Notifications are off'), findsOneWidget);
    expect(
      find.textContaining('Settings › Apps › Tasbih › Notifications'),
      findsOneWidget,
    );
    await tap(tester, find.text('Open settings'), 12);
    expect(notifications.settingsOpened, 1);
    expect(container.read(profileProvider).reminderOn, isFalse);

    notifications.grantOnRequest = true;
    await tap(tester, find.text('Daily reminder'), 12);
    expect(container.read(profileProvider).reminderOn, isTrue);
    expect(find.text('Reminder time'), findsOneWidget);

    notifications.enabled = false;
    await _resume(tester);
    expect(tester.widget<Switch>(_reminderSwitch).value, isFalse);
    expect(find.text('Notifications are blocked for this app'), findsOneWidget);
    expect(find.text('Reminder time'), findsNothing);
    notifications.enabled = true;
    await _resume(tester);
    expect(tester.widget<Switch>(_reminderSwitch).value, isTrue);

    await unmount(tester);
  });

  testWidgets('custom target: 0 says why Save is off; the cursor never '
      'lands in front of the number', (tester) async {
    final services = await createServices(tester);
    final container = await launchApp(tester, services);
    await tap(tester, find.text('Target 33'), 12);
    await tap(tester, find.text('Custom'));

    await tester.enterText(find.byType(TextField), '0');
    await pumpFrames(tester, 2);
    expect(find.text('Must be at least 1'), findsOneWidget);
    final save = find.ancestor(
      of: find.text('Save'),
      matching: find.byType(GradientButton),
    );
    expect(tester.widget<GradientButton>(save).onPressed, isNull);

    await tester.enterText(find.byType(TextField), '7');
    await pumpFrames(tester, 2);
    expect(find.text('Must be at least 1'), findsNothing);
    final field = tester.widget<TextField>(find.byType(TextField));
    // A tap left of the centred number would put the cursor first: it
    // goes to the end instead, so typing appends and backspace works.
    field.controller!.selection = const TextSelection.collapsed(offset: 0);
    await tester.pump();
    expect(
      field.controller!.selection,
      const TextSelection.collapsed(offset: 1),
    );
    await tap(tester, find.text('Save'), 16);
    expect(find.text('Target 7'), findsOneWidget);

    // Opened again on a custom target, the number is selected: typing
    // replaces it.
    await tap(tester, find.text('Target 7'), 12);
    await pumpFrames(tester, 4);
    final again = tester.widget<TextField>(find.byType(TextField));
    expect(
      again.controller!.selection,
      const TextSelection(baseOffset: 0, extentOffset: 1),
    );
    expect(container.read(profileProvider).targets.values, [7]);
    await unmount(tester);
  });

  testWidgets('deleting a custom dhikr can be undone, count and all', (
    tester,
  ) async {
    final services = await createServices(
      tester,
      custom: [
        Dhikr(id: 'c-a', name: 'Ya Wadud', createdAt: DateTime(2026, 11, 2)),
      ],
    );
    final container = await launchApp(tester, services);
    container.read(counterProvider.notifier).select('c-a');
    for (var i = 0; i < 5; i++) {
      container.read(counterProvider.notifier).tap();
    }
    await pumpFrames(tester, 4);
    await tester.tap(find.text('Dhikr'));
    await pumpFrames(tester, 16);
    await reveal(tester, find.byTooltip('Edit dhikr'));
    await tap(tester, find.byTooltip('Edit dhikr').last, 12);
    await tap(tester, find.text('Delete dhikr'), 12);
    await tap(tester, find.text('Delete'), 20);
    expect(container.read(customDhikrProvider), isEmpty);
    expect(container.read(activeDhikrProvider).id, kSubhanallah);
    expect(find.text('Dhikr deleted'), findsOneWidget);

    await tap(tester, find.text('Undo'), 16);
    expect(container.read(customDhikrProvider).single.name, 'Ya Wadud');
    expect(container.read(counterProvider).activeId, 'c-a');
    expect(container.read(counterProvider).count, 5);
    expect(
      await eventProps(tester, services, 'custom_dhikr_restored'),
      hasLength(1),
    );
    await unmount(tester);
  });

  testWidgets('rings tell screen readers their percent the Turkish way', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final services = await createServices(tester, language: 'tr');
    await launchApp(tester, services);
    final rings = find.byType(PercentRing);
    expect(rings, findsWidgets);
    for (var i = 0; i < rings.evaluate().length; i++) {
      final value = tester.getSemantics(rings.at(i)).value;
      expect(value, startsWith('%'), reason: value);
    }
    await unmount(tester);
    semantics.dispose();
  });
}
