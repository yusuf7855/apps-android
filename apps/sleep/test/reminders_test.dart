import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_app/data/models.dart';
import 'package:sleep_app/services/sleep_reminders.dart';

List<DateTime> _times(List<PlannedReminder> plan, SleepReminder kind) => [
  for (final r in plan)
    if (r.kind == kind) r.at,
];

void main() {
  group('bedtime reminder and morning nudge', () {
    const profile = SleepProfile(); // 23:00 → 07:00, 30 min lead

    test('a week of evening reminders and morning nudges', () {
      final now = DateTime(2026, 11, 30, 9);
      final plan = planReminders(
        profile: profile,
        now: now,
        loggedToday: false,
      );
      final bed = _times(plan, SleepReminder.bedtime);
      final morning = _times(plan, SleepReminder.morning);
      expect(bed, hasLength(kReminderDays));
      expect(bed.first, DateTime(2026, 11, 30, 22, 30));
      expect(bed.last, DateTime(2026, 12, 6, 22, 30));
      // Today's 07:30 nudge has passed.
      expect(morning, hasLength(kReminderDays - 1));
      expect(morning.first, DateTime(2026, 12, 1, 7, 30));
      // Sorted by time, nothing in the past, within the iOS limit.
      expect(
        plan.map((r) => r.at),
        orderedEquals([...plan.map((r) => r.at)]..sort()),
      );
      expect(plan.every((r) => r.at.isAfter(now)), isTrue);
      expect(plan.length, lessThanOrEqualTo(NotificationService.maxPending));
    });

    test('no morning nudge once last night is logged', () {
      final early = DateTime(2026, 11, 30, 6);
      final open = planReminders(
        profile: profile,
        now: early,
        loggedToday: false,
      );
      expect(
        _times(open, SleepReminder.morning).first,
        DateTime(2026, 11, 30, 7, 30),
      );
      final logged = planReminders(
        profile: profile,
        now: early,
        loggedToday: true,
      );
      expect(
        _times(logged, SleepReminder.morning).first,
        DateTime(2026, 12, 1, 7, 30),
      );
    });

    test('no bedtime reminder tonight once you went to bed', () {
      final now = DateTime(2026, 11, 30, 22, 5);
      final plan = planReminders(
        profile: profile,
        now: now,
        loggedToday: true,
        asleepSince: DateTime(2026, 11, 30, 21, 50),
      );
      expect(
        _times(plan, SleepReminder.bedtime).first,
        DateTime(2026, 12, 1, 22, 30),
      );
      // A night left open since yesterday doesn't silence tonight.
      final stale = planReminders(
        profile: profile,
        now: DateTime(2026, 11, 30, 15),
        loggedToday: false,
        asleepSince: DateTime(2026, 11, 29, 22, 10),
      );
      expect(
        _times(stale, SleepReminder.bedtime).first,
        DateTime(2026, 11, 30, 22, 30),
      );
    });

    test('lead times, bedtimes after midnight and the toggles', () {
      final day = DateTime(2026, 11, 30);
      expect(
        bedtimeReminderAt(day, profile.copyWith(reminderLead: 0)),
        DateTime(2026, 11, 30, 23),
      );
      expect(
        bedtimeReminderAt(day, profile.copyWith(reminderLead: 90)),
        DateTime(2026, 11, 30, 21, 30),
      );
      // Bedtime 00:15, 30 min lead: 23:45 the evening before.
      expect(
        bedtimeReminderAt(day, profile.copyWith(bedtimeMinutes: 15)),
        DateTime(2026, 11, 30, 23, 45),
      );
      // Bedtime 01:00, 15 min lead: 00:45 the next calendar date.
      expect(
        bedtimeReminderAt(
          day,
          profile.copyWith(bedtimeMinutes: 60, reminderLead: 15),
        ),
        DateTime(2026, 12, 1, 0, 45),
      );
      final now = DateTime(2026, 11, 30, 9);
      expect(
        planReminders(
          profile: profile.copyWith(bedtimeReminder: false),
          now: now,
          loggedToday: false,
        ).every((r) => r.kind == SleepReminder.morning),
        isTrue,
      );
      expect(
        planReminders(
          profile: profile.copyWith(
            bedtimeReminder: false,
            morningNudge: false,
          ),
          now: now,
          loggedToday: false,
        ),
        isEmpty,
      );
    });

    test('same wall-clock times across clock changes', () {
      // EU spring forward (Mar 29) and autumn (Oct 25); US (Mar 8, Nov 1).
      for (final start in [
        DateTime(2026, 3, 26, 8),
        DateTime(2026, 10, 22, 8),
        DateTime(2026, 3, 5, 8),
        DateTime(2026, 10, 29, 8),
      ]) {
        final plan = planReminders(
          profile: profile,
          now: start,
          loggedToday: true,
        );
        final bed = _times(plan, SleepReminder.bedtime);
        final morning = _times(plan, SleepReminder.morning);
        for (final (i, at) in bed.indexed) {
          expect((at.hour, at.minute), (22, 30), reason: '$at');
          if (i > 0) expect(Dates.daysBetween(bed[i - 1], at), 1);
        }
        for (final at in morning) {
          expect((at.hour, at.minute), (7, 30), reason: '$at');
        }
        expect(bed, hasLength(kReminderDays));
      }
    });
  });
}
