import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/calc/prayer_times.dart';
import '../data/high_latitude.dart';
import '../data/holy_days.dart';
import '../data/scheduler.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import '../ui/format.dart';

/// The planner's texts from the app's translations.
class L10nNotificationTexts implements NotificationTexts {
  L10nNotificationTexts(this.l10n, this.locale);

  final AppLocalizations l10n;
  final String locale;

  @override
  String time(DateTime local) => clockFor(locale, local);

  @override
  String date(DateTime local) => DateFormat.MMMEd(locale).format(local);

  @override
  String prayerTitle(Prayer p, String time, String place) =>
      l10n.notifPrayerTitle(prayerName(l10n, p), place, time);

  @override
  String prayerBody(Prayer p) => switch (p) {
    Prayer.fajr => l10n.notifBodyFajr,
    Prayer.sunrise => l10n.notifBodySunrise,
    _ => l10n.notifBodyPrayer,
  };

  @override
  String preAlertTitle(Prayer p, int minutes) =>
      l10n.notifPreAlertTitle(prayerName(l10n, p), minutes);

  @override
  String preAlertBody(String time, String place) =>
      l10n.notifPreAlertBody(place, time);

  @override
  String sahurTitle() => l10n.notifSahurTitle;

  @override
  String sahurBody(int minutes, String imsak, String place) =>
      l10n.notifSahurBody(minutes, imsak, place);

  @override
  String iftarTitle(String time, String place) =>
      l10n.notifIftarTitle(place, time);

  @override
  String iftarBody() => l10n.notifIftarBody;

  @override
  String verseTitle(String reference) => l10n.notifVerseTitle(reference);

  @override
  String eidTitle() => l10n.eidTitle;

  @override
  String eidBody() => l10n.eidBody;

  @override
  String renewTitle() => l10n.notifRenewTitle;

  @override
  String renewBody(String until) => l10n.notifRenewBody(until);

  @override
  String channelPrayer() => l10n.channelPrayer;

  @override
  String channelPrayerDescription() => l10n.channelPrayerDescription;

  @override
  String channelReminder() => l10n.channelReminder;

  @override
  String channelReminderDescription() => l10n.channelReminderDescription;

  @override
  String channelRamadan() => l10n.channelRamadan;

  @override
  String channelRamadanDescription() => l10n.channelRamadanDescription;

  @override
  String channelVerse() => l10n.channelVerse;

  @override
  String channelVerseDescription() => l10n.channelVerseDescription;

  @override
  String holyDayTitle(HolyDay day) {
    final name = holyDayName(l10n, day);
    return day.kind.isNight
        ? l10n.holyTonightTitle(name)
        : l10n.holyTomorrowTitle(name);
  }

  @override
  String holyDayBody(HolyDay day) => switch (day.kind) {
    HolyDayKind.qadr => l10n.holyQadrBody,
    HolyDayKind.regaip ||
    HolyDayKind.mirac ||
    HolyDayKind.berat ||
    HolyDayKind.mawlid => l10n.holyNightBody,
    HolyDayKind.eidFitr || HolyDayKind.eidAdha => l10n.holyEidBody,
    HolyDayKind.ramadanStart => l10n.holyRamadanBody,
    HolyDayKind.threeMonths => l10n.holyThreeMonthsBody,
    HolyDayKind.hijriNewYear || HolyDayKind.ashura => l10n.holyDayBody,
  };

  @override
  String fridayTitle() => l10n.fridayTitle;

  @override
  String fridayBody(String time, String place) => l10n.fridayBody(time, place);

  @override
  String channelHolyDays() => l10n.channelHolyDays;

  @override
  String channelHolyDaysDescription() => l10n.channelHolyDaysDescription;
}

/// AppLocalizations for the app's language, outside the widget tree.
AppLocalizations l10nFor(String languageCode) => lookupAppLocalizations(
  AppLocalizations.supportedLocales.firstWhere(
    (l) => l.languageCode == languageCode,
    orElse: () => const Locale('en'),
  ),
);

/// Until when notifications are scheduled (null before the first plan).
final notificationsUntilProvider =
    NotifierProvider<NotificationsUntilNotifier, DateTime?>(
      NotificationsUntilNotifier.new,
    );

class NotificationsUntilNotifier extends Notifier<DateTime?> {
  static const kvKey = 'notif_until';

  @override
  DateTime? build() => ref.read(kvStoreProvider).getDate(kvKey);

  Future<void> set(DateTime? until) async {
    state = until;
    await ref.read(kvStoreProvider).set(kvKey, until);
  }
}

/// Keeps the scheduled notifications equal to the plan: on start, on
/// resume, every new day and after any change to the place, the settings,
/// the language, premium or a restore. Runs one sync at a time; only
/// notifications that changed are rescheduled.
final notificationSyncProvider = Provider<void>((ref) {
  var running = false;
  var again = false;
  Future<void> run() async {
    if (running) {
      again = true;
      return;
    }
    running = true;
    try {
      do {
        again = false;
        await syncNotifications(ref);
      } while (again && ref.mounted);
    } catch (e, st) {
      Log.e('notification_sync', e, st);
    } finally {
      running = false;
    }
  }

  void schedule() => unawaited(run());
  ref.listen(profileProvider, (_, _) => schedule());
  ref.listen(premiumUnlockedProvider, (_, _) => schedule());
  ref.listen(languageProvider, (_, _) => schedule());
  ref.listen(verseBookProvider, (_, _) => schedule());
  ref.listen(dataRestoredProvider, (_, _) => schedule());
  ref.listen(cityDateProvider, (_, _) => schedule());
  final lifecycle = AppLifecycleListener(onResume: schedule);
  ref.onDispose(lifecycle.dispose);
  schedule();
});

/// The stored fingerprints of what is scheduled (id → hash).
const _kvPlan = 'notif_plan';

/// A short stable fingerprint (FNV-1a) of a notification's content.
String fingerprint(AppNotification n) {
  final text = [
    n.at.millisecondsSinceEpoch,
    n.title,
    n.body,
    n.channel?.id,
    n.exact,
    n.bigText,
    n.payload,
  ].join('|');
  var h = 0x811c9dc5;
  for (final c in text.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h.toRadixString(36);
}

Future<void> syncNotifications(Ref ref) async {
  if (!ref.mounted || !ref.read(profileLoadedProvider)) return;
  final svc = ref.read(notificationServiceProvider);
  final kv = ref.read(kvStoreProvider);
  // Straight from the profile: derived providers nobody on screen watches
  // can still hold their previous value here.
  final profile = ref.read(profileProvider);
  final place = profile.place;
  final previous = kv.getMap(_kvPlan) ?? const {};
  final pending = await svc.pendingIds();
  if (place == null) {
    for (final id in pending.where(PlanIds.owns)) {
      await svc.cancel(id);
    }
    await kv.set(_kvPlan, null);
    return;
  }
  final calc = PrayerCalculator(
    place,
    profile.calc,
    highLatitudeCountries: kHighLatitudeCountries,
  );
  final lang = ref.read(languageProvider);
  final l10n = l10nFor(lang);
  // Date formats outside the widget tree (normally loaded by the app).
  await initializeDateFormatting(l10n.localeName);
  final planner = NotificationPlanner(
    calculator: calc,
    prefs: profile.notifications,
    texts: L10nNotificationTexts(l10n, l10n.localeName),
    placeName: place.nameIn(lang),
    verses: ref.read(verseBookProvider).value,
    meal: profile.mealFor(lang),
    languageCode: lang,
    premium: ref.read(premiumUnlockedProvider),
    ios: ref.read(platformInfoProvider).isIos,
  );
  final now = ref.read(clockProvider)();
  final plan = planner.plan(now);
  final next = <String, Object?>{
    for (final n in plan.notifications) '${n.id}': fingerprint(n),
  };
  // Gone from the plan (or never ours to keep): cancel.
  for (final id in {
    ...previous.keys.map(int.parse),
    ...pending.where(PlanIds.owns),
  }) {
    if (!next.containsKey('$id')) await svc.cancel(id);
  }
  // New or changed (or lost by the system): schedule.
  for (final n in plan.notifications) {
    final key = '${n.id}';
    if (previous[key] != next[key] || !pending.contains(n.id)) {
      await svc.schedule(n);
    }
  }
  await kv.set(_kvPlan, next);
  if (profile.notifications.verse && await svc.areEnabled()) {
    await _verseToday(svc, kv, planner, calc, plan, now);
  }
  if (ref.mounted) {
    await ref.read(notificationsUntilProvider.notifier).set(plan.until);
  }
}

/// Day key (yyyyMMdd) of the last day whose verse was scheduled or shown.
const _kvVerseDay = 'verse_day';

/// Today's verse right away when the system will not bring it: the first
/// time notifications or verses are turned on after the morning verse time
/// (otherwise the first verse would only come tomorrow). Once a day at most.
Future<void> _verseToday(
  NotificationService svc,
  KvStore kv,
  NotificationPlanner planner,
  PrayerCalculator calc,
  NotificationPlan plan,
  DateTime now,
) async {
  final today = calc.dateAt(now);
  final key = Dates.dayKey(today);
  final covered = kv.getString(_kvVerseDay) ?? '';
  var last = covered;
  var plannedToday = false;
  for (final item in plan.items) {
    if (item.kind != PlanKind.verse) continue;
    final day = Dates.dayKey(calc.dateAt(item.at));
    if (day == key) plannedToday = true;
    if (day.compareTo(last) > 0) last = day;
  }
  if (covered.compareTo(key) < 0 && !plannedToday) {
    final id = PlanIds.verse(today, 0);
    for (final item in planner.plan(calc.at(today, 0, 0)).items) {
      if (item.kind == PlanKind.verse && item.id == id) {
        await svc.show(item.notification);
        if (key.compareTo(last) > 0) last = key;
        break;
      }
    }
  }
  if (last != covered) await kv.set(_kvVerseDay, last);
}
