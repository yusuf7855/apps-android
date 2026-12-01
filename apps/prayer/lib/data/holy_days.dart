import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';

/// The religious days and nights of Diyanet's calendar.
enum HolyDayKind {
  threeMonths,
  regaip,
  mirac,
  berat,
  ramadanStart,
  qadr,
  eidFitr,
  eidAdha,
  hijriNewYear,
  ashura,
  mawlid;

  /// A night that begins at sunset of its date (kandil, Kadir Gecesi):
  /// "tonight". Otherwise a day: "tomorrow" the evening before.
  bool get isNight => switch (this) {
    regaip || mirac || berat || qadr || mawlid => true,
    _ => false,
  };

  bool get isEid => this == eidFitr || this == eidAdha;
}

@immutable
class HolyDay {
  const HolyDay(this.kind, this.date, {this.days = 1, this.hijriYear});

  final HolyDayKind kind;

  /// The date Diyanet lists: a night is the evening of this date.
  final DateTime date;

  /// Eids last three (Ramazan) or four (Kurban) days.
  final int days;

  /// For the Hijri new year: the year that begins.
  final int? hijriYear;

  DateTime get lastDay => Dates.addDays(date, days - 1);

  @override
  String toString() => '${kind.name} ${Dates.dayKey(date)}';
}

/// Diyanet's dates, late 2026 and 2027.
///
/// Sources (checked on 1 Dec 2026, every date in at least two):
/// - Diyanet İşleri Başkanlığı, "2026 Dini Günler Listesi" and
///   "2027 Dini Günler Listesi", vakithesaplama.diyanet.gov.tr
///   (icerik.php?icerik=153 and 154): the primary source for every row;
/// - Milli Gazete, "2027 dini günler takvimi" (all 2027 rows) and
///   "2027 kandil tarihleri tam listesi" (Miraç 4 Jan, Berat 22 Jan);
/// - Evrensel, "Diyanet 2027 takvimini duyurdu" (24 Aug 2026): Ramadan
///   8 Feb, Kadir Gecesi 5 Mar, Ramazan Bayramı 9–11 Mar;
/// - CNN Türk, "2027 resmi tatiller takvimi": Ramazan Bayramı 9–11 Mar,
///   Kurban Bayramı 16–19 May;
/// - Yeni Asır and Dünya (Nov 2026): Regaip Kandili and the start of the
///   three months, 10 Dec 2026.
/// One outlet (Timetürk) gives 5 Jan for Miraç Kandili; Diyanet's list
/// says 4 Jan (26 Recep 1448, the night of the 27th), which is used.
/// Update with Diyanet's 2028 list before 2028.
final List<HolyDay> kHolyDays = [
  HolyDay(HolyDayKind.threeMonths, DateTime(2026, 12, 10)),
  HolyDay(HolyDayKind.regaip, DateTime(2026, 12, 10)),
  HolyDay(HolyDayKind.mirac, DateTime(2027, 1, 4)),
  HolyDay(HolyDayKind.berat, DateTime(2027, 1, 22)),
  HolyDay(HolyDayKind.ramadanStart, DateTime(2027, 2, 8)),
  HolyDay(HolyDayKind.qadr, DateTime(2027, 3, 5)),
  HolyDay(HolyDayKind.eidFitr, DateTime(2027, 3, 9), days: 3),
  HolyDay(HolyDayKind.eidAdha, DateTime(2027, 5, 16), days: 4),
  HolyDay(HolyDayKind.hijriNewYear, DateTime(2027, 6, 6), hijriYear: 1449),
  HolyDay(HolyDayKind.ashura, DateTime(2027, 6, 15)),
  HolyDay(HolyDayKind.mawlid, DateTime(2027, 8, 13)),
  HolyDay(HolyDayKind.threeMonths, DateTime(2027, 11, 29)),
  HolyDay(HolyDayKind.regaip, DateTime(2027, 12, 2)),
  HolyDay(HolyDayKind.mirac, DateTime(2027, 12, 24)),
];

/// The days still to come on [today] (one running today included).
List<HolyDay> upcomingHolyDays(DateTime today, [List<HolyDay>? table]) {
  final d = Dates.dateOnly(today);
  return [
    for (final h in table ?? kHolyDays)
      if (!h.lastDay.isBefore(d)) h,
  ];
}

/// Days from [today] to [day] (0 = today, also while an Eid lasts).
int daysUntil(DateTime today, HolyDay day) {
  final n = Dates.daysBetween(Dates.dateOnly(today), day.date);
  return n < 0 ? 0 : n;
}
