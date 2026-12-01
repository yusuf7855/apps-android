// Device-QA fixes: session alerts need notifications (and say so while a
// session runs without them), undo inside the labels sheet, the Turkish
// name.
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/state/providers.dart';
import 'package:focus_app/ui/labels.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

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

const _hint = 'Notifications are off, so no alert when time is up.';

Finder get _alertsSwitch => find.descendant(
  of: find.ancestor(
    of: find.text('Session alerts'),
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
  testWidgets('the first session asks for notifications once; refused, the '
      'running timer says no alert will come, with a way to allow them', (
    tester,
  ) async {
    final clock = FakeClock.noon();
    final notifications = _Refusing();
    final services = await createServices(tester, notifications: notifications);
    final container = await launchApp(tester, services, clock: clock);
    expect(find.text(_hint), findsNothing);

    await tap(tester, find.text('Start focus'), 12);
    expect(container.read(timerProvider).isRunning, isTrue);
    expect(notifications.permissionRequests, 1);
    await scrollToTop(tester);
    expect(find.text(_hint), findsOneWidget);

    // Stopping and starting again doesn't nag.
    await tap(tester, find.byTooltip('Stop'), 8);
    await tap(tester, find.text('Stop').last, 12);
    await tap(tester, find.text('Start focus'), 12);
    expect(notifications.permissionRequests, 1);

    // "Allow": the phone stopped asking, so where to allow them.
    await scrollToTop(tester);
    await tap(tester, find.text('Allow'), 12);
    expect(notifications.permissionRequests, 2);
    expect(find.text('Notifications are off'), findsOneWidget);
    await tap(tester, find.text('Open settings'), 12);
    expect(notifications.settingsOpened, 1);

    // Allowed in the system settings: back in the app, the hint is gone.
    notifications.enabled = true;
    await _resume(tester);
    expect(find.text(_hint), findsNothing);
    await unmount(tester);
  });

  testWidgets('alerts: refused notifications keep the switch off and say '
      'why; turned off in the system, the switch shows off', (tester) async {
    final notifications = _Refusing();
    final services = await createServices(tester, notifications: notifications);
    final container = await launchApp(tester, services);
    await tester.tap(find.text('Settings'));
    await pumpFrames(tester, 16);
    await reveal(tester, find.text('Session alerts'));
    await tester.ensureVisible(find.text('Session alerts'));
    await pumpFrames(tester, 2);
    // On by default, but notifications are off: shown off.
    expect(tester.widget<Switch>(_alertsSwitch).value, isFalse);
    expect(find.text('Notifications are off for this app'), findsOneWidget);

    await tap(tester, find.text('Session alerts'), 12);
    expect(notifications.permissionRequests, 1);
    expect(tester.widget<Switch>(_alertsSwitch).value, isFalse);
    expect(
      find.text(
        'Session alerts need notifications. Allow them when your phone asks.',
      ),
      findsOneWidget,
    );
    await tap(tester, find.text('Session alerts'), 12);
    expect(
      find.textContaining('Settings › Apps › Tempo › Notifications'),
      findsOneWidget,
    );
    await tap(tester, find.text('Cancel'), 12);

    notifications.grantOnRequest = true;
    await tap(tester, find.text('Session alerts'), 12);
    expect(tester.widget<Switch>(_alertsSwitch).value, isTrue);
    expect(container.read(profileProvider).alerts, isTrue);

    notifications.enabled = false;
    await _resume(tester);
    expect(tester.widget<Switch>(_alertsSwitch).value, isFalse);
    await unmount(tester);
  });

  testWidgets('deleting a label offers Undo inside the sheet and puts it '
      'back on the timer', (tester) async {
    final services = await createServices(tester);
    final container = await launchApp(tester, services);
    final label = await tester.runAsync(
      () => FocusRepository(services.db).addLabel('📗', 'Thesis'),
    );
    container.read(timerProvider.notifier).setLabel(label!.id);
    await pumpFrames(tester, 6);

    await tester.tap(find.text('Settings'));
    await pumpFrames(tester, 16);
    await tap(tester, find.text('Labels'), 12);
    final sheet = find.byType(ManageLabelsSheet);
    await tap(tester, find.byTooltip('Delete'));
    await tap(tester, find.widgetWithText(TextButton, 'Delete'), 12);
    expect(container.read(customLabelsProvider), isEmpty);
    expect(container.read(timerProvider).labelId, isNull);
    final undo = find.descendant(of: sheet, matching: find.text('Undo'));
    expect(undo, findsOneWidget);
    expect(
      find.descendant(of: sheet, matching: find.text('Label deleted')),
      findsOneWidget,
    );
    await tap(tester, undo, 12);
    expect(container.read(customLabelsProvider).single.id, label.id);
    expect(container.read(timerProvider).labelId, label.id);
    await unmount(tester);
  });

  testWidgets("a phase ending says so at the top, leaving the timer's "
      'buttons free', (tester) async {
    final clock = FakeClock.noon();
    final services = await createServices(tester);
    final container = await launchApp(tester, services, clock: clock);
    await tap(tester, find.text('Start focus'), 12);
    clock.advance(const Duration(minutes: 25, seconds: 1));
    await pumpFrames(tester, 14);
    expect(container.read(timerProvider).phase.isBreak, isTrue);
    expect(
      find.text('Session done ✓ Your 5-minute break has started.'),
      findsOneWidget,
    );
    // Not a toast over Pause / Stop at the bottom.
    expect(find.byType(SnackBar), findsNothing);
    final note = tester.getRect(find.byKey(const ValueKey('confirmation')));
    await scrollToTop(tester);
    final pause = tester.getRect(find.text('Pause'));
    expect(note.bottom, lessThan(pause.top));
    // And taps go through at once.
    await tap(tester, find.text('Pause'), 8);
    expect(container.read(timerProvider).isPaused, isTrue);
    await unmount(tester);
  });

  testWidgets("Settings' footer uses the Turkish name", (tester) async {
    final services = await createServices(tester);
    await tester.runAsync(() => services.kv.set('settings_locale', 'tr'));
    await launchApp(tester, services);
    await tester.tap(find.text('Ayarlar').last);
    await pumpFrames(tester, 16);
    await reveal(tester, find.textContaining('Sürüm'));
    expect(find.textContaining('Odak · Sürüm'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Turkish counts read naturally on the timer', (tester) async {
    final services = await createServices(tester);
    await tester.runAsync(() => services.kv.set('settings_locale', 'tr'));
    await launchApp(tester, services);
    // Were "4 oturumdan 1." and "4 oturumdan 0".
    expect(find.text('Oturum 1/4'), findsOneWidget);
    await reveal(tester, find.text('0/4 oturum'));
    expect(find.text('0/4 oturum'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('German at large text on a small phone: the phase names fit', (
    tester,
  ) async {
    final services = await createServices(tester);
    await tester.runAsync(() => services.kv.set('settings_locale', 'de'));
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await launchApp(tester, services);
    tester.view.physicalSize = const Size(1080, 1920); // 360 × 640
    await pumpFrames(tester, 4);
    // Was "Kurze Pa…" / "Lange Pa…".
    for (final name in ['Fokus', 'Kurze Pause', 'Lange Pause']) {
      final p = tester.renderObject<RenderParagraph>(find.text(name).first);
      expect(p.didExceedMaxLines, isFalse, reason: name);
    }
    await unmount(tester);
  });
}
