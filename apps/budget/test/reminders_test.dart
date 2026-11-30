import 'package:app_core/app_core.dart';
import 'package:budget_app/data/models.dart';
import 'package:budget_app/services/budget_reminders.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('reminders', () {
    const on = BudgetProfile(reminderOn: true);

    test('off: nothing', () {
      expect(
        planReminders(
          profile: const BudgetProfile(),
          now: DateTime(2026, 11, 30, 12),
          loggedToday: false,
        ),
        isEmpty,
      );
    });

    test('every evening for a week, today too until something is logged', () {
      final now = DateTime(2026, 11, 30, 12);
      final times = planReminders(profile: on, now: now, loggedToday: false);
      expect(times, hasLength(kReminderDays));
      expect(times.first, DateTime(2026, 11, 30, 21));
      expect(times.last, DateTime(2026, 12, 6, 21));
      final logged = planReminders(profile: on, now: now, loggedToday: true);
      expect(logged.first, DateTime(2026, 12, 1, 21));
      expect(logged, hasLength(kReminderDays - 1));
    });

    test('after the reminder time, today is skipped', () {
      final times = planReminders(
        profile: on.copyWith(reminderMinutes: 20 * 60 + 15),
        now: DateTime(2026, 11, 30, 22),
        loggedToday: false,
      );
      expect(times.first, DateTime(2026, 12, 1, 20, 15));
    });

    test('keeps the wall-clock time across a DST change', () {
      final times = planReminders(
        profile: on,
        now: DateTime(2026, 3, 27, 9),
        loggedToday: false,
      );
      for (final t in times) {
        expect((t.hour, t.minute), (21, 0), reason: '$t');
      }
      expect(Dates.dayKey(times[2]), '20260329');
    });
  });
}
