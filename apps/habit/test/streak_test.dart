import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_app/data/habit.dart';

Habit _habit({
  List<int> weekdays = const [],
  int goal = 1,
  DateTime? created,
}) => Habit(
  id: 'h',
  name: 'Read',
  emoji: '📚',
  color: 0xFF7C5CFF,
  weekdays: weekdays,
  goal: goal,
  createdAt: created ?? DateTime(2026, 11, 1),
);

Map<String, int> _done(List<DateTime> days, [int count = 1]) => {
  for (final d in days) Dates.dayKey(d): count,
};

void main() {
  final now = DateTime(2026, 11, 29, 15); // Sunday afternoon

  test('consecutive days build the current streak', () {
    final s = computeStats(
      _habit(),
      _done([
        DateTime(2026, 11, 27),
        DateTime(2026, 11, 28),
        DateTime(2026, 11, 29),
      ]),
      now,
    );
    expect(s.currentStreak, 3);
    expect(s.bestStreak, 3);
    expect(s.todayCount, 1);
  });

  test('today not done yet keeps yesterday streak alive', () {
    final s = computeStats(
      _habit(),
      _done([DateTime(2026, 11, 27), DateTime(2026, 11, 28)]),
      now,
    );
    expect(s.currentStreak, 2);
  });

  test('a missed scheduled day breaks the streak', () {
    final s = computeStats(
      _habit(),
      _done([
        DateTime(2026, 11, 20),
        DateTime(2026, 11, 21),
        DateTime(2026, 11, 22),
        // 23 missed
        DateTime(2026, 11, 24),
        DateTime(2026, 11, 25),
      ]),
      now,
    );
    expect(s.currentStreak, 0); // 26, 27, 28 missed
    expect(s.bestStreak, 3);
    expect(s.totalCompletions, 5);
  });

  test('unscheduled days never break a weekday-only streak', () {
    // Mon/Wed/Fri habit. Nov 2026: Mon 23, Wed 25, Fri 27.
    final s = computeStats(
      _habit(weekdays: [1, 3, 5]),
      _done([
        DateTime(2026, 11, 23),
        DateTime(2026, 11, 25),
        DateTime(2026, 11, 27),
      ]),
      now,
    );
    expect(s.currentStreak, 3);
  });

  test('goal > 1 requires reaching the goal', () {
    final s = computeStats(_habit(goal: 3), {
      Dates.dayKey(DateTime(2026, 11, 28)): 3,
      Dates.dayKey(DateTime(2026, 11, 29)): 2,
    }, now);
    expect(s.currentStreak, 1);
    expect(s.todayCount, 2);
  });

  test('30-day rate ignores today until it is done', () {
    final created = DateTime(2026, 11, 26);
    final s = computeStats(
      _habit(created: created),
      _done([DateTime(2026, 11, 26), DateTime(2026, 11, 28)]),
      now,
    );
    // Scheduled & finished days: 26, 27, 28 → 2 of 3.
    expect(s.rate30, closeTo(2 / 3, 0.001));
  });

  test('Habit map roundtrip', () {
    final h = _habit(
      weekdays: [1, 2],
      goal: 4,
    ).copyWith(reminderMinutes: () => 540);
    final back = Habit.fromMap(h.id, h.toMap());
    expect(back.weekdays, [1, 2]);
    expect(back.goal, 4);
    expect(back.reminderMinutes, 540);
    expect(back.isScheduledOn(DateTime(2026, 11, 30)), isTrue); // Monday
    expect(back.isScheduledOn(DateTime(2026, 11, 29)), isFalse); // Sunday
  });
}
