import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';

/// "Month starts on day N" (payday) is limited to days every month has.
const kMinStartDay = 1;
const kMaxStartDay = 28;

/// One budget period: from day [startDay] of a month to the day before
/// [startDay] of the next one (1 → a calendar month; 15 → 15 Nov – 14
/// Dec). Built from date components only, so daylight-saving days and
/// month lengths never shift it.
@immutable
class BudgetPeriod {
  const BudgetPeriod._(this.start, this.startDay);

  /// The period that contains [day].
  factory BudgetPeriod.of(DateTime day, int startDay) {
    final s = startDay.clamp(kMinStartDay, kMaxStartDay);
    final d = Dates.dateOnly(day);
    return BudgetPeriod._(
      d.day >= s
          ? DateTime(d.year, d.month, s)
          : DateTime(d.year, d.month - 1, s),
      s,
    );
  }

  /// First day (local midnight).
  final DateTime start;
  final int startDay;

  /// The first day of the next period.
  DateTime get nextStart => DateTime(start.year, start.month + 1, startDay);

  /// Last day, inclusive (day 0 of a month is the last of the one before).
  DateTime get end => DateTime(start.year, start.month + 1, startDay - 1);

  /// Length in days (28–31).
  int get days => Dates.daysBetween(start, nextStart);

  /// Stable id, e.g. `20261115`.
  String get key => Dates.dayKey(start);

  bool contains(DateTime day) {
    final d = Dates.dateOnly(day);
    return !d.isBefore(start) && d.isBefore(nextStart);
  }

  /// [count] periods later (earlier when negative).
  BudgetPeriod shift(int count) => count == 0
      ? this
      : BudgetPeriod._(
          DateTime(start.year, start.month + count, startDay),
          startDay,
        );

  /// How many periods [earlier] is before this one (negative when it is
  /// later): `shift(-periodsSince(p)) == p` for periods of the same start
  /// day.
  int periodsSince(BudgetPeriod earlier) =>
      (start.year - earlier.start.year) * 12 +
      start.month -
      earlier.start.month;

  BudgetPeriod get previous => shift(-1);

  BudgetPeriod get next => shift(1);

  /// 1 on the first day, [days] on the last.
  int dayNumber(DateTime day) => Dates.daysBetween(start, day) + 1;

  /// Days from [today] to the end, today included (0 once it's over,
  /// [days] before it starts).
  int daysLeft(DateTime today) =>
      Dates.daysBetween(today, nextStart).clamp(0, days);

  /// Days of this period up to [today], today included: all of them for
  /// a past period, 0 for a future one. (Today counts in both this and
  /// [daysLeft].)
  int daysElapsed(DateTime today) =>
      (Dates.daysBetween(start, today) + 1).clamp(0, days);

  /// The month the period mostly falls in, for short labels: a period
  /// starting on the 1st–15th is "its" month, a later start belongs to the
  /// next month (25 Nov – 24 Dec is December's budget).
  DateTime get month => startDay <= 15
      ? DateTime(start.year, start.month)
      : DateTime(start.year, start.month + 1);

  /// The last [count] periods ending with this one, oldest first.
  List<BudgetPeriod> lastPeriods(int count) => [
    for (var i = count - 1; i >= 0; i--) shift(-i),
  ];

  @override
  bool operator ==(Object other) =>
      other is BudgetPeriod &&
      other.start == start &&
      other.startDay == startDay;

  @override
  int get hashCode => Object.hash(start, startDay);

  @override
  String toString() =>
      'BudgetPeriod(${Dates.dayKey(start)} – '
      '${Dates.dayKey(end)})';
}
