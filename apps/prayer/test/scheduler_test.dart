import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_app/data/calc/prayer_times.dart';
import 'package:prayer_app/data/holy_days.dart';
import 'package:prayer_app/data/models.dart';
import 'package:prayer_app/data/places.dart';
import 'package:prayer_app/data/scheduler.dart';
import 'package:prayer_app/data/verses.dart';
import 'package:prayer_app/data/zones.dart';

/// Plain texts: the plan's shape is what matters here (the localized
/// texts are covered by the app tests).
class _Texts implements NotificationTexts {
  @override
  String time(DateTime l) =>
      '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
  @override
  String date(DateTime l) => '${l.day}/${l.month}';
  @override
  String prayerTitle(Prayer p, String time, String place) =>
      '${p.name} — $place $time';
  @override
  String prayerBody(Prayer p) => 'body ${p.name}';
  @override
  String preAlertTitle(Prayer p, int minutes) => '$minutes min to ${p.name}';
  @override
  String preAlertBody(String time, String place) => '$place $time';
  @override
  String sahurTitle() => 'Sahur';
  @override
  String sahurBody(int minutes, String imsak, String place) =>
      '$minutes min to imsak $imsak $place';
  @override
  String iftarTitle(String time, String place) => 'Iftar — $place $time';
  @override
  String iftarBody() => 'May it be accepted';
  @override
  String verseTitle(String reference) => 'Verse $reference';
  @override
  String eidTitle() => 'Eid';
  @override
  String eidBody() => 'Eid mubarak';
  @override
  String renewTitle() => 'Open the app';
  @override
  String renewBody(String until) => 'until $until';
  @override
  String channelPrayer() => 'Prayer times';
  @override
  String channelPrayerDescription() => 'At prayer time';
  @override
  String channelReminder() => 'Reminders';
  @override
  String channelReminderDescription() => 'Before prayer time';
  @override
  String channelRamadan() => 'Ramadan';
  @override
  String channelRamadanDescription() => 'Sahur and iftar';
  @override
  String channelVerse() => 'Daily verse';
  @override
  String channelVerseDescription() => 'A verse a day';
  @override
  String holyDayTitle(HolyDay day) =>
      '${day.kind.isNight ? 'Tonight' : 'Tomorrow'} ${day.kind.name}';
  @override
  String holyDayBody(HolyDay day) => 'blessed';
  @override
  String fridayTitle() => 'Jumuah';
  @override
  String fridayBody(String time, String place) => 'Dhuhr $time $place';
  @override
  String channelHolyDays() => 'Holy days';
  @override
  String channelHolyDaysDescription() => 'Holy nights, Eids, Friday';
}

void main() {
  ensureTimeZones();
  final db = CityDatabase.parse(
    File('assets/data/cities.tsv').readAsStringSync(),
  );
  final book = VerseBook.parse(
    File('assets/data/verses.json').readAsStringSync(),
  );
  const istanbul = Place(
    name: 'Istanbul',
    country: 'TR',
    lat: 41.0138,
    lng: 28.9497,
    zone: 'Europe/Istanbul',
  );
  final calc = PrayerCalculator(
    istanbul,
    const CalcSettings(),
    highLatitudeCountries: db.highLatitudeCountries,
  );

  NotificationPlanner planner({
    NotificationPrefs prefs = const NotificationPrefs(),
    bool ios = false,
    bool premium = false,
    bool verses = true,
  }) => NotificationPlanner(
    calculator: calc,
    prefs: prefs,
    texts: _Texts(),
    placeName: 'İstanbul',
    verses: verses ? book : null,
    meal: MealLanguage.tr,
    languageCode: 'tr',
    premium: premium,
    ios: ios,
  );

  // An ordinary weekday afternoon, far from Ramadan.
  final now = calc.at(DateTime(2026, 11, 30), 13, 30);

  test('at-time notifications: text, time, exact, ids', () {
    final plan = planner(verses: false).plan(now);
    final prayers = plan.items.where((i) => i.kind == PlanKind.prayer).toList();
    // Today: Asr, Maghrib, Isha are still ahead (sunrise is off).
    final today = prayers.where(
      (i) => calc.dateAt(i.at) == DateTime(2026, 11, 30),
    );
    expect(
      [for (final i in today) i.prayer],
      [Prayer.asr, Prayer.maghrib, Prayer.isha],
    );
    final asr = today.first.notification;
    expect(asr.title, 'asr — İstanbul 15:22');
    expect(asr.exact, isTrue);
    expect(asr.channel!.id, 'prayer_time');
    expect(asr.id, PlanIds.prayer(DateTime(2026, 11, 30), Prayer.asr));
    expect(asr.payload, 'prayer:asr');
    expect(prayers.any((i) => i.prayer == Prayer.sunrise), isFalse);
    // Nothing in the past, all in order, ids unique and ours.
    expect(plan.items.every((i) => i.at.isAfter(now)), isTrue);
    final ids = plan.items.map((i) => i.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
    expect(ids.every(PlanIds.owns), isTrue);
    for (var i = 1; i < plan.items.length; i++) {
      expect(plan.items[i].at.isBefore(plan.items[i - 1].at), isFalse);
    }
  });

  test('idempotent: the same input gives the same plan', () {
    final a = planner().plan(now).notifications;
    final b = planner().plan(now).notifications;
    expect(a, b);
    // An hour later the plan only loses what has passed.
    final later = planner().plan(now.add(const Duration(hours: 2)));
    expect(
      later.notifications.every((n) => a.any((m) => m.id == n.id && m == n)),
      isTrue,
    );
  });

  test('iOS: never more than 60 pending, prayer times reach furthest', () {
    final prefs = const NotificationPrefs().copyWith(
      preAlert: {Prayer.dhuhr: 10, Prayer.maghrib: 15},
      versesPerDay: 3,
    );
    final plan = planner(prefs: prefs, ios: true, premium: true).plan(now);
    expect(
      plan.items.length,
      lessThanOrEqualTo(NotificationService.maxPending),
    );
    expect(plan.items.length, greaterThanOrEqualTo(55));
    // Reminders and verses only for the first days…
    DateTime lastOf(PlanKind k) => plan.items
        .where((i) => i.kind == k)
        .map((i) => i.at)
        .reduce((a, b) => a.isAfter(b) ? a : b);
    final lastVerse = lastOf(PlanKind.verse);
    final lastPrayer = lastOf(PlanKind.prayer);
    expect(
      Dates.daysBetween(calc.dateAt(now), calc.dateAt(lastVerse)),
      lessThan(NotificationPlanner.iosRichDays),
    );
    // …prayer times beyond them, the plan's horizon is the last of them.
    expect(lastPrayer.isAfter(lastVerse), isTrue);
    expect(plan.until, lastPrayer);
    expect(
      Dates.daysBetween(calc.dateAt(now), calc.dateAt(lastPrayer)),
      greaterThanOrEqualTo(6),
    );
    // The last word asks to open the app, about a day before the end.
    final renew = plan.items.singleWhere((i) => i.kind == PlanKind.renew);
    expect(renew.at.isBefore(plan.until!), isTrue);
    expect(plan.until!.difference(renew.at).inHours, 20);
    // Three verses a day, never the same one twice that day.
    final firstDay = plan.items.where(
      (i) =>
          i.kind == PlanKind.verse &&
          calc.dateAt(i.at) == DateTime(2026, 12, 1),
    );
    expect(firstDay, hasLength(3));
    expect(firstDay.map((i) => i.notification.payload).toSet(), hasLength(3));
  });

  test('Android: two weeks of prayer times', () {
    final plan = planner().plan(now);
    final prayerDays = {
      for (final i in plan.items)
        if (i.kind == PlanKind.prayer) calc.dateAt(i.at),
    };
    expect(prayerDays, hasLength(NotificationPlanner.androidDays));
    expect(plan.items.length, greaterThan(NotificationService.maxPending));
  });

  test('pre-alerts N minutes before, exact, on the reminder channel', () {
    final prefs = const NotificationPrefs().withPreAlert(Prayer.dhuhr, 15);
    final plan = planner(prefs: prefs, verses: false).plan(now);
    final pre = plan.items.firstWhere((i) => i.kind == PlanKind.preAlert);
    final dhuhr = calc.day(DateTime(2026, 12, 1))[Prayer.dhuhr];
    expect(pre.at, dhuhr.subtract(const Duration(minutes: 15)));
    expect(pre.notification.exact, isTrue);
    expect(pre.notification.channel!.id, 'prayer_reminder');
    expect(pre.notification.title, '15 min to dhuhr');
    expect(pre.notification.body, 'İstanbul 12:58');
  });

  test('switched off prayers and sounds', () {
    final prefs = const NotificationPrefs()
        .withAtTime(Prayer.asr, false)
        .withAtTime(Prayer.sunrise, true)
        .copyWith(sound: PrayerSound.chime, verse: false);
    final plan = planner(prefs: prefs).plan(now);
    expect(plan.items.any((i) => i.prayer == Prayer.asr), isFalse);
    expect(plan.items.any((i) => i.prayer == Prayer.sunrise), isTrue);
    expect(plan.items.any((i) => i.kind == PlanKind.verse), isFalse);
    final channel = plan.items.first.notification.channel!;
    expect(channel.id, 'prayer_time_chime');
    expect(channel.sound, 'chime');
    final silent = planner(prefs: prefs.copyWith(sound: PrayerSound.silent))
        .plan(now)
        .items
        .first
        .notification
        .channel!;
    expect((silent.id, silent.silent), ('prayer_time_silent', true));
  });

  test('daily verse: free one, rich, tap opens it', () {
    final plan = planner(
      prefs: const NotificationPrefs().copyWith(versesPerDay: 3),
    ).plan(now);
    final verses = plan.items.where((i) => i.kind == PlanKind.verse).toList();
    // Free: one a day (premium's three are ignored), at 09:00.
    expect(verses, hasLength(NotificationPlanner.androidRichDays - 1));
    final first = verses.first.notification;
    expect(calc.local(first.at).hour, 9);
    final verse = book.forDay(DateTime(2026, 12, 1));
    expect(first.payload, 'verse:${verse.ref}');
    expect(first.bigText, isTrue);
    expect(first.exact, isFalse);
    expect(first.title, 'Verse ${book.reference(verse, 'tr')}');
    expect(first.body, startsWith(verse.meal(MealLanguage.tr)));
    expect(first.body, endsWith(verse.arabic.last));
  });

  group('Ramadan 1448', () {
    // The evening of 7 Feb 2027: the first sahur is tonight.
    final eve = calc.at(DateTime(2027, 2, 7), 20, 0);

    test('sahur 45 min before imsak, iftar replaces Maghrib', () {
      final plan = planner(verses: false).plan(eve);
      final sahur = plan.items.firstWhere((i) => i.kind == PlanKind.sahur);
      final first = calc.day(DateTime(2027, 2, 8));
      expect(
        sahur.at,
        first[Prayer.fajr].subtract(const Duration(minutes: 45)),
      );
      expect(sahur.notification.channel!.id, 'ramadan');
      expect(sahur.notification.exact, isTrue);
      final iftar = plan.items.firstWhere((i) => i.kind == PlanKind.iftar);
      expect(iftar.at, first[Prayer.maghrib]);
      expect(iftar.notification.title, startsWith('Iftar — İstanbul'));
      // No separate Maghrib notification while fasting…
      expect(
        plan.items.any(
          (i) =>
              i.kind == PlanKind.prayer &&
              i.prayer == Prayer.maghrib &&
              calc.dateAt(i.at) == DateTime(2027, 2, 8),
        ),
        isFalse,
      );
      // …but on the eve (not a fasting day) there is none either: it's past.
      final custom = planner(
        prefs: const NotificationPrefs().copyWith(sahurMinutes: 60),
        verses: false,
      ).plan(eve);
      expect(
        custom.items.firstWhere((i) => i.kind == PlanKind.sahur).at,
        first[Prayer.fajr].subtract(const Duration(hours: 1)),
      );
    });

    test('the day\'s Ramadan verse in the first verse slot', () {
      final day12 = calc.at(DateTime(2027, 2, 19), 6, 0);
      final plan = planner().plan(day12);
      final verse = plan.items.firstWhere((i) => i.kind == PlanKind.verse);
      expect(verse.notification.payload, 'verse:${book.ramadanDay(12).ref}');
    });

    test('a gentle Eid greeting, then normal days again', () {
      final lastDay = calc.at(DateTime(2027, 3, 8), 21, 0);
      final plan = planner(verses: false).plan(lastDay);
      final eid = plan.items.singleWhere((i) => i.kind == PlanKind.eid);
      expect(calc.dateAt(eid.at), DateTime(2027, 3, 9));
      expect(calc.local(eid.at).hour, 9);
      expect(plan.items.where((i) => i.kind == PlanKind.sahur), isEmpty);
      expect(plan.items.where((i) => i.kind == PlanKind.iftar), isEmpty);
      // Eid day: Maghrib is an ordinary notification again.
      expect(
        plan.items.any(
          (i) =>
              i.prayer == Prayer.maghrib &&
              i.kind == PlanKind.prayer &&
              calc.dateAt(i.at) == DateTime(2027, 3, 9),
        ),
        isTrue,
      );
      final off = planner(
        prefs: const NotificationPrefs().copyWith(eid: false),
        verses: false,
      ).plan(lastDay);
      expect(off.items.where((i) => i.kind == PlanKind.eid), isEmpty);
    });

    test('iOS budget in Ramadan still covers a week of fasting days', () {
      final plan = planner(ios: true).plan(eve);
      expect(plan.items.length, lessThanOrEqualTo(60));
      final iftars = plan.items.where((i) => i.kind == PlanKind.iftar);
      expect(iftars.length, greaterThanOrEqualTo(6));
    });
  });

  test('ids: one per day and slot, stable across years', () {
    expect(PlanIds.prayer(DateTime(2026, 1, 1), Prayer.fajr), 7000000);
    expect(PlanIds.prayer(DateTime(2026, 1, 2), Prayer.isha), 7000105);
    expect(PlanIds.verse(DateTime(2027, 2, 8), 2), 7000000 + 403 * 100 + 32);
    expect(PlanIds.owns(PlanIds.renew(DateTime(2030, 1, 1))), isTrue);
    expect(PlanIds.owns(520001), isFalse);
  });
}
