import 'package:app_core/app_core.dart';

/// Ramadan by Gregorian date, from the Diyanet and Umm al-Qura calendars.
/// The start can differ by a day where the month begins with a local moon
/// sighting, so the app only shows a gentle "day N" chip and a suggested
/// dhikr, nothing that depends on the exact day.
///
/// Add the next year here (with a test) before it begins; 1449 starts
/// around 28 January 2028.
const kRamadans = <({int hijriYear, int year, int month, int day, int days})>[
  // 1448: Monday 8 February – Monday 8 March 2027 (Eid al-Fitr: 9 March).
  (hijriYear: 1448, year: 2027, month: 2, day: 8, days: 29),
];

/// The day of Ramadan [date] falls on (1…29/30), or null outside Ramadan.
/// Calendar days only, so the clock change in spring does not matter.
int? ramadanDay(DateTime date) {
  final day = Dates.dateOnly(date);
  for (final r in kRamadans) {
    final n = Dates.daysBetween(DateTime(r.year, r.month, r.day), day) + 1;
    if (n >= 1 && n <= r.days) return n;
  }
  return null;
}
