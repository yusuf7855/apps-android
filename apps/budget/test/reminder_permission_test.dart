import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:budget_app/data/models.dart';
import 'package:budget_app/state/providers.dart';
import 'package:budget_app/ui/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// Notifications the user refuses; [dialog] makes the system take a
/// moment to answer, as when it really shows its permission dialog.
class _Refusing extends FakeNotificationService {
  _Refusing({this.dialog = true})
    : super(enabled: false, grantOnRequest: false);

  bool dialog;

  @override
  Future<bool> requestPermission() {
    if (dialog) sleep(const Duration(milliseconds: 300));
    return super.requestPermission();
  }
}

Finder get _switch => find.descendant(
  of: find.ancestor(
    of: find.text('Evening reminder'),
    matching: find.byType(SettingsSwitchTile),
  ),
  matching: find.byType(Switch),
);

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.text('Settings'));
  await pumpFrames(tester, 16);
  await reveal(tester, find.text('Evening reminder'));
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
  await pumpFrames(tester, 6);
}

void main() {
  testWidgets('reminder: refused notifications keep the switch off and say '
      'why; once the phone stops asking, where to allow them', (tester) async {
    final notifications = _Refusing();
    final services = await createServices(tester, notifications: notifications);
    final container = await launchApp(tester, services);
    await _openSettings(tester);

    // First refusal: off, with a word on why.
    await tap(tester, find.text('Evening reminder'), 12);
    expect(notifications.permissionRequests, 1);
    expect(container.read(profileProvider).reminderOn, isFalse);
    expect(tester.widget<Switch>(_switch).value, isFalse);
    expect(find.text('Reminder time'), findsNothing);
    expect(
      find.text(
        'The reminder needs notifications. Allow them when your phone asks.',
      ),
      findsOneWidget,
    );

    // Second refusal: the phone won't ask again, so say where to go.
    await tap(tester, find.text('Evening reminder'), 12);
    expect(find.text('Notifications are off'), findsOneWidget);
    expect(
      find.textContaining('Settings › Apps › Thrift › Notifications'),
      findsOneWidget,
    );
    // The dialog leads straight to the app's notification settings.
    await tap(tester, find.text('Open settings'), 12);
    expect(notifications.settingsOpened, 1);
    expect(container.read(profileProvider).reminderOn, isFalse);
    expect(tester.widget<Switch>(_switch).value, isFalse);
    expect(await eventProps(tester, services, 'notification_refused'), [
      {'blocked': false},
      {'blocked': true},
    ]);

    // Allowed at last: on.
    notifications.grantOnRequest = true;
    await tap(tester, find.text('Evening reminder'), 12);
    expect(container.read(profileProvider).reminderOn, isTrue);
    expect(tester.widget<Switch>(_switch).value, isTrue);
    expect(find.text('Reminder time'), findsOneWidget);

    // Turned off in the system settings: back in the app, the switch
    // shows off and says notifications are blocked.
    notifications.enabled = false;
    await _resume(tester);
    expect(tester.widget<Switch>(_switch).value, isFalse);
    expect(find.text('Notifications are blocked for this app'), findsOneWidget);
    expect(find.text('Reminder time'), findsNothing);
    // And allowed again: on again, as it was.
    notifications.enabled = true;
    await _resume(tester);
    expect(tester.widget<Switch>(_switch).value, isTrue);
    expect(find.text('Reminder time'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('reminder: blocked before the app ever asked, straight to '
      'where to allow them', (tester) async {
    final notifications = _Refusing(dialog: false);
    final services = await createServices(tester, notifications: notifications);
    final container = await launchApp(tester, services);
    await _openSettings(tester);
    await tap(tester, find.text('Evening reminder'), 12);
    expect(find.text('Notifications are off'), findsOneWidget);
    await tap(tester, find.text('Cancel'), 12);
    expect(notifications.settingsOpened, 0);
    expect(container.read(profileProvider).reminderOn, isFalse);
    await unmount(tester);
  });

  testWidgets('the home ring tells screen readers its percent the Turkish '
      'way', (tester) async {
    final semantics = tester.ensureSemantics();
    final services = await createServices(tester);
    await tester.runAsync(() => services.kv.set('settings_locale', 'tr'));
    await saveProfile(
      tester,
      services,
      const BudgetProfile(currency: 'TRY', budget: 100000),
    );
    await seedEntries(tester, services, [
      Entry(
        id: 'e',
        amount: 25000,
        day: Dates.today(),
        createdAt: Dates.today(),
        categoryId: 'coffee',
      ),
    ]);
    await launchApp(tester, services);
    expect(tester.getSemantics(find.byType(PercentRing)).value, '%25');
    await unmount(tester);
    semantics.dispose();
  });
}
