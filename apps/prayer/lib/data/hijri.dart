import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:hijri/hijri_calendar.dart';

/// A Hijri (lunar) calendar date.
@immutable
class HijriDate {
  const HijriDate(this.year, this.month, this.day);

  final int year;

  /// 1 = Muharram … 9 = Ramadan … 12 = Dhu al-Hijjah.
  final int month;
  final int day;

  /// Umm al-Qura date of [date], moved by [adjustment] days (−2…+2: the
  /// user's setting, since local moon sighting can differ by a day).
  factory HijriDate.of(DateTime date, {int adjustment = 0}) {
    final d = Dates.addDays(Dates.dateOnly(date), adjustment);
    final h = HijriCalendar.fromDate(d);
    return HijriDate(h.hYear, h.hMonth, h.hDay);
  }

  @override
  bool operator ==(Object other) =>
      other is HijriDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '$day/$month/$year AH';
}

/// One Ramadan: its first day and the first day of Eid al-Fitr.
@immutable
class RamadanPeriod {
  const RamadanPeriod({
    required this.hijriYear,
    required this.start,
    required this.eid,
    this.approximate = false,
  });

  final int hijriYear;

  /// The first day of fasting (the first sahur is the night before, the
  /// first tarawih the evening before).
  final DateTime start;

  /// 1 Shawwal: the first day of Eid al-Fitr (no fasting).
  final DateTime eid;

  /// Not yet announced by Diyanet: computed from the Umm al-Qura calendar,
  /// can move by a day.
  final bool approximate;

  /// 29 or 30.
  int get days => Dates.daysBetween(start, eid);

  /// The last day of fasting (arefe, the eve of Eid).
  DateTime get lastDay => Dates.addDays(eid, -1);

  /// The evening that begins the Night of Power (Laylat al-Qadr / Kadir
  /// Gecesi): the night before the 27th day.
  DateTime get qadrEvening => Dates.addDays(start, 25);

  /// Eid al-Fitr lasts three days.
  static const eidDays = 3;

  bool contains(DateTime date) {
    final d = Dates.dateOnly(date);
    return !d.isBefore(start) && d.isBefore(eid);
  }

  bool isEid(DateTime date) {
    final i = Dates.daysBetween(eid, date);
    return i >= 0 && i < eidDays;
  }

  /// 1-based day of Ramadan, or null outside it.
  int? dayOf(DateTime date) =>
      contains(date) ? Dates.daysBetween(start, date) + 1 : null;

  /// Every fasting day, in order.
  List<DateTime> get dates => [
    for (var i = 0; i < days; i++) Dates.addDays(start, i),
  ];
}

/// Ramadan dates. 1447 and 1448 are Diyanet's (1448: 1 Ramadan = Mon 8 Feb
/// 2027, Kadir Gecesi the night of Fri 5 Mar, Eid Tue 9 Mar; Umm al-Qura
/// agrees); 1449 and 1450 come from the Umm al-Qura calendar and are
/// marked approximate until announced.
final List<RamadanPeriod> kRamadans = [
  RamadanPeriod(
    hijriYear: 1447,
    start: DateTime(2026, 2, 19),
    eid: DateTime(2026, 3, 20),
  ),
  RamadanPeriod(
    hijriYear: 1448,
    start: DateTime(2027, 2, 8),
    eid: DateTime(2027, 3, 9),
  ),
  RamadanPeriod(
    hijriYear: 1449,
    start: DateTime(2028, 1, 28),
    eid: DateTime(2028, 2, 26),
    approximate: true,
  ),
  RamadanPeriod(
    hijriYear: 1450,
    start: DateTime(2029, 1, 16),
    eid: DateTime(2029, 2, 14),
    approximate: true,
  ),
];

/// Where [date] stands relative to Ramadan.
@immutable
class RamadanStatus {
  const RamadanStatus({required this.period, required this.date});

  /// The Ramadan that is running, or the next one (or the one whose Eid is
  /// on [date]); null after the last known one.
  final RamadanPeriod? period;
  final DateTime date;

  /// How many days before Ramadan to show the countdown card.
  static const countdownDays = 60;

  static RamadanStatus at(DateTime date, [List<RamadanPeriod>? table]) {
    final d = Dates.dateOnly(date);
    for (final p in table ?? kRamadans) {
      if (d.isBefore(Dates.addDays(p.eid, RamadanPeriod.eidDays))) {
        return RamadanStatus(period: p, date: d);
      }
    }
    return RamadanStatus(period: null, date: d);
  }

  bool get isRamadan => period?.contains(date) ?? false;

  bool get isEid => period?.isEid(date) ?? false;

  /// 1-based day of Ramadan.
  int? get day => period?.dayOf(date);

  /// Days until the first day of fasting (null during or after it).
  int? get daysUntil {
    final p = period;
    if (p == null || !date.isBefore(p.start)) return null;
    return Dates.daysBetween(date, p.start);
  }

  /// Show the "Ramadan in N days" card.
  bool get showCountdown {
    final n = daysUntil;
    return n != null && n <= countdownDays;
  }

  /// Tonight (the evening of [date]) is the Night of Power.
  bool get isQadrEvening =>
      period != null && Dates.isSameDay(period!.qadrEvening, date);

  /// The evening before the first fast: first tarawih, first sahur tonight.
  bool get isEve =>
      period != null && Dates.isSameDay(Dates.addDays(period!.start, -1), date);
}
