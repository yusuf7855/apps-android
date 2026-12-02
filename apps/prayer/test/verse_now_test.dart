import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  testWidgets('after the morning verse time, today\'s verse comes at once, '
      'once a day', (tester) async {
    final notifications = FakeNotificationService();
    final services = await createServices(
      tester,
      notifications: notifications,
      profile: istanbulProfile(),
    );
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 14, 0);
    await launchApp(tester, services, clock: clock);
    final shown = notifications.shown;
    expect(shown, hasLength(1));
    expect(shown.single.payload, startsWith('verse:'));
    await unmount(tester);

    // Opened again the same day: nothing new.
    clock.advance(const Duration(hours: 3));
    await launchApp(tester, services, clock: clock);
    expect(notifications.shown, hasLength(1));
    await unmount(tester);

    // The next day the scheduled 09:00 verse covers it.
    clock.advance(const Duration(hours: 20));
    await launchApp(tester, services, clock: clock);
    expect(notifications.shown, hasLength(1));
    await unmount(tester);
  });

  testWidgets('before the verse time it is only scheduled', (tester) async {
    final notifications = FakeNotificationService();
    final services = await createServices(
      tester,
      notifications: notifications,
      profile: istanbulProfile(),
    );
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 7, 0);
    await launchApp(tester, services, clock: clock);
    expect(notifications.shown, isEmpty);
    expect(
      notifications.pending.values.where(
        (n) => n.payload?.startsWith('verse:') ?? false,
      ),
      isNotEmpty,
    );
    await unmount(tester);
  });

  testWidgets('no verse while notifications are off', (tester) async {
    final notifications = FakeNotificationService(enabled: false);
    final services = await createServices(
      tester,
      notifications: notifications,
      profile: istanbulProfile(),
    );
    final clock = FakeClock.istanbul(DateTime(2026, 11, 30), 14, 0);
    await launchApp(tester, services, clock: clock);
    expect(notifications.shown, isEmpty);
    await unmount(tester);
  });
}
