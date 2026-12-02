import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';

import 'calc/prayer_times.dart';
import 'hijri.dart';
import 'holy_days.dart';
import 'models.dart';
import 'verses.dart';

/// Localized texts and formats the planner needs (the app adapts its
/// AppLocalizations; tests use the same adapter).
abstract class NotificationTexts {
  /// "12:58" / "12:58 PM" in the city's clock.
  String time(DateTime local);

  /// "Mon, 4 Dec".
  String date(DateTime local);

  String prayerTitle(Prayer p, String time, String place);
  String prayerBody(Prayer p);
  String preAlertTitle(Prayer p, int minutes);
  String preAlertBody(String time, String place);
  String sahurTitle();
  String sahurBody(int minutes, String imsak, String place);
  String iftarTitle(String time, String place);
  String iftarBody();
  String verseTitle(String reference);
  String eidTitle();
  String eidBody();
  String renewTitle();
  String renewBody(String until);

  /// "Bu gece Berat Kandili" (a night) / "Yarın Kurban Bayramı" (a day).
  String holyDayTitle(HolyDay day);
  String holyDayBody(HolyDay day);
  String fridayTitle();
  String fridayBody(String time, String place);

  /// Android channel names / descriptions (system settings).
  String channelPrayer();
  String channelPrayerDescription();
  String channelReminder();
  String channelReminderDescription();
  String channelRamadan();
  String channelRamadanDescription();
  String channelVerse();
  String channelVerseDescription();
  String channelHolyDays();
  String channelHolyDaysDescription();
}

/// What kind of notification an id is (slots inside a day).
enum PlanKind {
  prayer,
  preAlert,
  sahur,
  iftar,
  verse,
  eid,
  holyDay,
  friday,
  renew,
}

/// Notification ids: 7 000 000 + day × 100 + slot, day counted from
/// 1 Jan 2026. Stable: the same notification always has the same id, so
/// rescheduling replaces rather than duplicates.
abstract final class PlanIds {
  static const base = 7000000;
  static final epoch = DateTime(2026, 1, 1);

  static int of(DateTime date, int slot) =>
      base + Dates.daysBetween(epoch, date) * 100 + slot;

  static int prayer(DateTime date, Prayer p) => of(date, p.index);
  static int preAlert(DateTime date, Prayer p) => of(date, 10 + p.index);
  static int sahur(DateTime date) => of(date, 20);
  static int iftar(DateTime date) => of(date, 21);
  static int verse(DateTime date, int slot) => of(date, 30 + slot);
  static int eid(DateTime date) => of(date, 40);
  static int holyDay(DateTime date, HolyDayKind kind) =>
      of(date, 50 + kind.index);
  static int friday(DateTime date) => of(date, 70);
  static int renew(DateTime date) => of(date, 90);

  /// Ours (the planner owns this whole range).
  static bool owns(int id) => id >= base && id < base + 10000 * 100;
}

/// A notification and what it is (for priorities and tests).
@immutable
class PlannedNotification {
  const PlannedNotification(this.kind, this.notification, {this.prayer});

  final PlanKind kind;
  final AppNotification notification;
  final Prayer? prayer;

  DateTime get at => notification.at;
  int get id => notification.id;

  @override
  String toString() =>
      '${kind.name}${prayer == null ? '' : '/${prayer!.name}'} @ $at';
}

/// The plan and how far it reaches.
@immutable
class NotificationPlan {
  const NotificationPlan(this.items, {this.until});

  final List<PlannedNotification> items;

  /// The last prayer notification in the plan: past it, nothing comes
  /// unless the app is opened again.
  final DateTime? until;

  List<AppNotification> get notifications => [
    for (final i in items) i.notification,
  ];
}

/// Plans every notification ahead (pure: the same input gives the same
/// plan, ids included).
///
/// iOS keeps at most 64 pending notifications per app, so the plan stays
/// within [NotificationService.maxPending] (60) there: prayer times (and
/// sahur/iftar in Ramadan) fill the days in order, reminders before a time
/// and the daily verse only the first [richDays] days, and the last slot
/// asks the user to open the app before the plan runs out. Android has no
/// such limit; it gets [androidDays] days. The app replans on every start,
/// resume and settings change.
class NotificationPlanner {
  const NotificationPlanner({
    required this.calculator,
    required this.prefs,
    required this.texts,
    required this.placeName,
    this.verses,
    this.meal = MealLanguage.en,
    this.languageCode = 'en',
    this.premium = false,
    this.ios = false,
    this.ramadans,
    this.holyDays,
  });

  final PrayerCalculator calculator;
  final NotificationPrefs prefs;
  final NotificationTexts texts;
  final String placeName;
  final VerseBook? verses;
  final MealLanguage meal;
  final String languageCode;
  final bool premium;
  final bool ios;
  final List<RamadanPeriod>? ramadans;

  /// Diyanet's calendar ([kHolyDays] unless a test says).
  final List<HolyDay>? holyDays;

  /// A kandil's "tonight" comes this long before Maghrib.
  static const holyNightLead = Duration(minutes: 60);

  /// A holy day's "tomorrow" comes at 20:00 the evening before.
  static const holyEveHour = 20;

  static const androidDays = 14;
  static const androidRichDays = 7;
  static const iosDays = 14;
  static const iosRichDays = 3;

  int get richDays => ios ? iosRichDays : androidRichDays;

  NotificationChannel get _prayerChannel => switch (prefs.sound) {
    PrayerSound.system => NotificationChannel(
      id: 'prayer_time',
      name: texts.channelPrayer(),
      description: texts.channelPrayerDescription(),
    ),
    PrayerSound.chime => NotificationChannel(
      id: 'prayer_time_chime',
      name: texts.channelPrayer(),
      description: texts.channelPrayerDescription(),
      sound: 'chime',
    ),
    PrayerSound.silent => NotificationChannel(
      id: 'prayer_time_silent',
      name: texts.channelPrayer(),
      description: texts.channelPrayerDescription(),
      silent: true,
    ),
  };

  NotificationChannel get _reminderChannel => NotificationChannel(
    id: 'prayer_reminder',
    name: texts.channelReminder(),
    description: texts.channelReminderDescription(),
  );

  NotificationChannel get _ramadanChannel => NotificationChannel(
    id: 'ramadan',
    name: texts.channelRamadan(),
    description: texts.channelRamadanDescription(),
  );

  NotificationChannel get _holyChannel => NotificationChannel(
    id: 'holy_days',
    name: texts.channelHolyDays(),
    description: texts.channelHolyDaysDescription(),
  );

  NotificationChannel get _verseChannel => NotificationChannel(
    id: 'daily_verse',
    name: texts.channelVerse(),
    description: texts.channelVerseDescription(),
  );

  NotificationPlan plan(DateTime now) {
    final days = ios ? iosDays : androidDays;
    final today = calculator.dateAt(now);
    final essential = <PlannedNotification>[];
    final extra = <PlannedNotification>[];
    for (var i = 0; i < days; i++) {
      final date = Dates.addDays(today, i);
      final day = calculator.day(date);
      final status = RamadanStatus.at(date, ramadans);
      final fasting = status.isRamadan;
      for (final p in Prayer.values) {
        final at = day[p];
        final time = texts.time(calculator.local(at));
        // In Ramadan the iftar notification stands in for Maghrib's.
        final replacedByIftar = fasting && prefs.iftar && p == Prayer.maghrib;
        if (prefs.isOn(p) && !replacedByIftar) {
          essential.add(
            PlannedNotification(
              PlanKind.prayer,
              prayer: p,
              AppNotification(
                id: PlanIds.prayer(date, p),
                at: at,
                title: texts.prayerTitle(p, time, placeName),
                body: texts.prayerBody(p),
                channel: _prayerChannel,
                exact: true,
                payload: 'prayer:${p.name}',
              ),
            ),
          );
        }
        final before = prefs.preAlertOf(p);
        if (before > 0 && i < richDays) {
          extra.add(
            PlannedNotification(
              PlanKind.preAlert,
              prayer: p,
              AppNotification(
                id: PlanIds.preAlert(date, p),
                at: at.subtract(Duration(minutes: before)),
                title: texts.preAlertTitle(p, before),
                body: texts.preAlertBody(time, placeName),
                channel: _reminderChannel,
                exact: true,
                payload: 'prayer:${p.name}',
              ),
            ),
          );
        }
      }
      if (fasting && prefs.sahur) {
        final imsak = day[Prayer.fajr];
        essential.add(
          PlannedNotification(
            PlanKind.sahur,
            AppNotification(
              id: PlanIds.sahur(date),
              at: imsak.subtract(Duration(minutes: prefs.sahurMinutes)),
              title: texts.sahurTitle(),
              body: texts.sahurBody(
                prefs.sahurMinutes,
                texts.time(calculator.local(imsak)),
                placeName,
              ),
              channel: _ramadanChannel,
              exact: true,
              payload: 'ramadan',
            ),
          ),
        );
      }
      if (fasting && prefs.iftar) {
        final iftar = day[Prayer.maghrib];
        essential.add(
          PlannedNotification(
            PlanKind.iftar,
            prayer: Prayer.maghrib,
            AppNotification(
              id: PlanIds.iftar(date),
              at: iftar,
              title: texts.iftarTitle(
                texts.time(calculator.local(iftar)),
                placeName,
              ),
              body: texts.iftarBody(),
              channel: _ramadanChannel,
              exact: true,
              payload: 'ramadan',
            ),
          ),
        );
      }
      if (prefs.eid &&
          status.period != null &&
          Dates.isSameDay(status.period!.eid, date)) {
        essential.add(
          PlannedNotification(
            PlanKind.eid,
            AppNotification(
              id: PlanIds.eid(date),
              at: calculator.at(date, 9),
              title: texts.eidTitle(),
              body: texts.eidBody(),
              channel: _ramadanChannel,
              payload: 'eid',
            ),
          ),
        );
      }
      if (prefs.holyDays) {
        for (final h in holyDays ?? kHolyDays) {
          final DateTime at;
          if (h.kind.isNight && Dates.isSameDay(h.date, date)) {
            at = day[Prayer.maghrib].subtract(holyNightLead);
          } else if (!h.kind.isNight &&
              Dates.isSameDay(Dates.addDays(h.date, -1), date)) {
            at = calculator.at(date, holyEveHour);
          } else {
            continue;
          }
          essential.add(
            PlannedNotification(
              PlanKind.holyDay,
              AppNotification(
                id: PlanIds.holyDay(date, h.kind),
                at: at,
                title: texts.holyDayTitle(h),
                body: texts.holyDayBody(h),
                channel: _holyChannel,
                payload: 'holy:${h.kind.name}',
              ),
            ),
          );
        }
      }
      if (prefs.friday && date.weekday == DateTime.friday) {
        final dhuhr = day[Prayer.dhuhr];
        essential.add(
          PlannedNotification(
            PlanKind.friday,
            prayer: Prayer.dhuhr,
            AppNotification(
              id: PlanIds.friday(date),
              at: dhuhr.subtract(Duration(minutes: prefs.fridayMinutes)),
              title: texts.fridayTitle(),
              body: texts.fridayBody(
                texts.time(calculator.local(dhuhr)),
                placeName,
              ),
              channel: _holyChannel,
              payload: 'friday',
            ),
          ),
        );
      }
      final book = verses;
      if (prefs.verse && book != null && i < richDays) {
        final count = premium ? prefs.versesPerDay : 1;
        for (var slot = 0; slot < count; slot++) {
          final verse = slot == 0 && fasting
              ? book.ramadanDay(status.day!)
              : book.forDay(date, slot: slot);
          final minutes = prefs.verseTimes[slot];
          extra.add(
            PlannedNotification(
              PlanKind.verse,
              AppNotification(
                id: PlanIds.verse(date, slot),
                at: calculator.at(date, minutes ~/ 60, minutes % 60),
                title: texts.verseTitle(book.reference(verse, languageCode)),
                body: '${verse.meal(meal)}\n\n${verse.arabic.join(' ')}',
                channel: _verseChannel,
                bigText: true,
                payload: 'verse:${verse.ref}',
              ),
            ),
          );
        }
      }
    }

    bool ahead(PlannedNotification n) => n.at.isAfter(now);
    final all = [...essential.where(ahead), ...extra.where(ahead)]
      ..sort((a, b) {
        final byTime = a.at.compareTo(b.at);
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });
    final budget = ios ? NotificationService.maxPending - 1 : 200;
    final taken = all.take(budget).toList();
    final lastPrayer = taken
        .where((n) => n.kind != PlanKind.verse && n.kind != PlanKind.preAlert)
        .lastOrNull;
    final until = lastPrayer?.at;
    if (until != null && taken.length >= 2) {
      // The last word: open the app before the notifications run out.
      final untilLocal = calculator.local(until);
      final remindAt = until.subtract(const Duration(hours: 20));
      if (remindAt.isAfter(now)) {
        final date = calculator.dateAt(remindAt);
        taken.add(
          PlannedNotification(
            PlanKind.renew,
            AppNotification(
              id: PlanIds.renew(date),
              at: remindAt,
              title: texts.renewTitle(),
              body: texts.renewBody(
                '${texts.date(untilLocal)} ${texts.time(untilLocal)}',
              ),
              payload: 'renew',
            ),
          ),
        );
        taken.sort((a, b) => a.at.compareTo(b.at));
      }
    }
    return NotificationPlan(taken, until: until);
  }
}
