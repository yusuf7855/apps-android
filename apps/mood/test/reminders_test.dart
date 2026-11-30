import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mood_app/data/models.dart';
import 'package:mood_app/services/mood_reminders.dart';

void main() {
  group('daily reminder plan', () {
    const profile = MoodProfile(reminderMinutes: 20 * 60 + 30);

    test('one a day at the chosen time for a week', () {
      final now = DateTime(2026, 11, 30, 9);
      final plan = planReminders(
        profile: profile,
        now: now,
        checkedInToday: false,
      );
      expect(plan.length, kReminderDays);
      expect(plan.first, DateTime(2026, 11, 30, 20, 30));
      expect(plan.last, DateTime(2026, 12, 6, 20, 30));
    });

    test('no nagging once you checked in, or after the time passed', () {
      final morning = DateTime(2026, 11, 30, 9);
      final done = planReminders(
        profile: profile,
        now: morning,
        checkedInToday: true,
      );
      expect(done.length, kReminderDays - 1);
      expect(done.first, DateTime(2026, 12, 1, 20, 30));

      final late = planReminders(
        profile: profile,
        now: DateTime(2026, 11, 30, 21),
        checkedInToday: false,
      );
      expect(late.first, DateTime(2026, 12, 1, 20, 30));

      expect(
        planReminders(
          profile: profile.copyWith(reminderOn: false),
          now: morning,
          checkedInToday: false,
        ),
        isEmpty,
      );
    });

    test('stays at the same wall-clock time across clock changes', () {
      // EU spring forward (Mar 29) and US/EU autumn changes (Oct 25, Nov 1).
      for (final start in [
        DateTime(2026, 3, 26, 8),
        DateTime(2026, 10, 22, 8),
        DateTime(2026, 10, 29, 8),
      ]) {
        final plan = planReminders(
          profile: const MoodProfile(reminderMinutes: 0),
          now: start.subtract(const Duration(hours: 9)),
          checkedInToday: false,
        );
        for (final (i, at) in plan.indexed) {
          expect(at.hour, 0, reason: '$at');
          expect(at.minute, 0);
          if (i > 0) expect(Dates.daysBetween(plan[i - 1], at), 1);
        }
      }
    });
  });
}
