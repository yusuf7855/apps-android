import 'package:fasting_app/data/models.dart';
import 'package:fasting_app/services/fasting_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

Fast _fast(
  String id,
  DateTime start,
  Duration length, {
  int targetHours = 16,
  String plan = '16:8',
}) => Fast(
  id: id,
  start: start,
  end: start.add(length),
  targetMinutes: targetHours * 60,
  plan: plan,
);

void main() {
  group('notifications plan', () {
    final now = DateTime(2026, 11, 30, 22);
    final running = Fast(
      id: 'run',
      start: DateTime(2026, 11, 30, 20),
      targetMinutes: 16 * 60,
      plan: '16:8',
    );

    test('running fast: goal alert, optional halfway nudge', () {
      final plan = planFor('16:8');
      expect(
        planAlerts(
          running: running,
          last: null,
          plan: plan,
          profile: const FastingProfile(),
          now: now,
        ),
        [PlannedAlert(FastingAlert.complete, DateTime(2026, 12, 1, 12))],
      );
      expect(
        planAlerts(
          running: running,
          last: null,
          plan: plan,
          profile: const FastingProfile(notifyHalfway: true),
          now: now,
        ),
        [
          PlannedAlert(FastingAlert.halfway, DateTime(2026, 12, 1, 4)),
          PlannedAlert(FastingAlert.complete, DateTime(2026, 12, 1, 12)),
        ],
      );
      // Edited start already past the goal: nothing left to schedule.
      expect(
        planAlerts(
          running: running.copyWith(start: DateTime(2026, 11, 29, 12)),
          last: null,
          plan: plan,
          profile: const FastingProfile(notifyHalfway: true),
          now: now,
        ),
        isEmpty,
      );
      expect(
        planAlerts(
          running: running,
          last: null,
          plan: plan,
          profile: const FastingProfile(notifyComplete: false),
          now: now,
        ),
        isEmpty,
      );
    });

    test('after a fast: one reminder when the eating window closes', () {
      final last = _fast(
        'a',
        DateTime(2026, 11, 30, 4),
        const Duration(hours: 16),
      ); // ended 20:00
      final plan = planFor('18:6');
      final earlier = DateTime(2026, 11, 30, 21);
      expect(
        planAlerts(
          running: null,
          last: last,
          plan: plan,
          profile: const FastingProfile(),
          now: earlier,
        ),
        [PlannedAlert(FastingAlert.start, DateTime(2026, 12, 1, 2))],
      );
      expect(
        planAlerts(
          running: null,
          last: last,
          plan: plan,
          profile: const FastingProfile(notifyStart: false),
          now: earlier,
        ),
        isEmpty,
      );
      // Window already closed: no nagging.
      expect(
        planAlerts(
          running: null,
          last: last,
          plan: plan,
          profile: const FastingProfile(),
          now: DateTime(2026, 12, 1, 3),
        ),
        isEmpty,
      );
      expect(
        alertId(FastingAlert.complete),
        isNot(alertId(FastingAlert.start)),
      );
    });
  });
}
