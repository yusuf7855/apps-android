import 'package:flutter/foundation.dart';

import 'calc/methods.dart';
import 'places.dart';
import 'verses.dart';

/// Sound of the at-time prayer notifications.
enum PrayerSound { system, chime, silent }

/// Minutes before a time a reminder can come.
const kPreAlertOptions = [5, 10, 15, 30, 45];

/// What to be notified about. All of it is free.
@immutable
class NotificationPrefs {
  const NotificationPrefs({
    this.atTime = const {
      Prayer.fajr: true,
      Prayer.sunrise: false,
      Prayer.dhuhr: true,
      Prayer.asr: true,
      Prayer.maghrib: true,
      Prayer.isha: true,
    },
    this.preAlert = const {},
    this.sound = PrayerSound.system,
    this.verse = true,
    this.verseTimes = const [9 * 60, 14 * 60, 20 * 60 + 30],
    this.versesPerDay = 1,
    this.sahur = true,
    this.sahurMinutes = 45,
    this.iftar = true,
    this.eid = true,
    this.holyDays = true,
    this.friday = false,
    this.fridayMinutes = 60,
  });

  /// Notification when the time comes, per time.
  final Map<Prayer, bool> atTime;

  /// Reminder N minutes before, per time (absent = none).
  final Map<Prayer, int> preAlert;
  final PrayerSound sound;

  /// Daily verse notification(s).
  final bool verse;

  /// Minutes after midnight of each verse notification (slot 0 is the free
  /// one; premium gets up to three).
  final List<int> verseTimes;
  final int versesPerDay;

  /// Ramadan: wake-up for sahur, N minutes before imsak.
  final bool sahur;
  final int sahurMinutes;

  /// Ramadan: at iftar (maghrib).
  final bool iftar;

  /// A greeting on the first morning of Eid.
  final bool eid;

  /// Holy nights and days (Diyanet's calendar): "tonight" before Maghrib
  /// of a kandil, "tomorrow" the evening before an Eid or holy day.
  final bool holyDays;

  /// On Fridays, a reminder [fridayMinutes] before Dhuhr (Cuma namazı).
  final bool friday;
  final int fridayMinutes;

  bool isOn(Prayer p) => atTime[p] ?? false;

  int preAlertOf(Prayer p) => preAlert[p] ?? 0;

  NotificationPrefs copyWith({
    Map<Prayer, bool>? atTime,
    Map<Prayer, int>? preAlert,
    PrayerSound? sound,
    bool? verse,
    List<int>? verseTimes,
    int? versesPerDay,
    bool? sahur,
    int? sahurMinutes,
    bool? iftar,
    bool? eid,
    bool? holyDays,
    bool? friday,
    int? fridayMinutes,
  }) => NotificationPrefs(
    atTime: atTime ?? this.atTime,
    preAlert: preAlert ?? this.preAlert,
    sound: sound ?? this.sound,
    verse: verse ?? this.verse,
    verseTimes: verseTimes ?? this.verseTimes,
    versesPerDay: versesPerDay ?? this.versesPerDay,
    sahur: sahur ?? this.sahur,
    sahurMinutes: sahurMinutes ?? this.sahurMinutes,
    iftar: iftar ?? this.iftar,
    eid: eid ?? this.eid,
    holyDays: holyDays ?? this.holyDays,
    friday: friday ?? this.friday,
    fridayMinutes: fridayMinutes ?? this.fridayMinutes,
  );

  NotificationPrefs withAtTime(Prayer p, bool on) =>
      copyWith(atTime: {...atTime, p: on});

  NotificationPrefs withPreAlert(Prayer p, int minutes) => copyWith(
    preAlert: {...preAlert, p: minutes}..removeWhere((_, m) => m <= 0),
  );

  Map<String, Object?> toMap() => {
    'atTime': {for (final e in atTime.entries) e.key.name: e.value},
    'preAlert': {for (final e in preAlert.entries) e.key.name: e.value},
    'sound': sound.name,
    'verse': verse,
    'verseTimes': verseTimes,
    'versesPerDay': versesPerDay,
    'sahur': sahur,
    'sahurMinutes': sahurMinutes,
    'iftar': iftar,
    'eid': eid,
    'holyDays': holyDays,
    'friday': friday,
    'fridayMinutes': fridayMinutes,
  };

  factory NotificationPrefs.fromMap(Map<String, Object?> map) {
    const d = NotificationPrefs();
    final at = map['atTime'];
    final pre = map['preAlert'];
    final times = map['verseTimes'];
    return NotificationPrefs(
      atTime: {
        for (final p in Prayer.values)
          p: at is Map && at[p.name] is bool ? at[p.name]! as bool : d.isOn(p),
      },
      preAlert: {
        if (pre is Map)
          for (final p in Prayer.values)
            if (pre[p.name] is num && (pre[p.name]! as num) > 0)
              p: (pre[p.name]! as num).toInt(),
      },
      sound: PrayerSound.values.firstWhere(
        (s) => s.name == map['sound'],
        orElse: () => d.sound,
      ),
      verse: map['verse'] as bool? ?? d.verse,
      verseTimes: times is List && times.length == 3
          ? [for (final t in times) (t as num).toInt().clamp(0, 24 * 60 - 1)]
          : d.verseTimes,
      versesPerDay: ((map['versesPerDay'] as num?)?.toInt() ?? 1).clamp(1, 3),
      sahur: map['sahur'] as bool? ?? d.sahur,
      sahurMinutes: ((map['sahurMinutes'] as num?)?.toInt() ?? d.sahurMinutes)
          .clamp(10, 120),
      iftar: map['iftar'] as bool? ?? d.iftar,
      eid: map['eid'] as bool? ?? d.eid,
      holyDays: map['holyDays'] as bool? ?? d.holyDays,
      friday: map['friday'] as bool? ?? d.friday,
      fridayMinutes:
          ((map['fridayMinutes'] as num?)?.toInt() ?? d.fridayMinutes).clamp(
            15,
            120,
          ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationPrefs &&
      Prayer.values.every(
        (p) => other.isOn(p) == isOn(p) && other.preAlertOf(p) == preAlertOf(p),
      ) &&
      other.sound == sound &&
      other.verse == verse &&
      listEquals(other.verseTimes, verseTimes) &&
      other.versesPerDay == versesPerDay &&
      other.sahur == sahur &&
      other.sahurMinutes == sahurMinutes &&
      other.iftar == iftar &&
      other.eid == eid &&
      other.holyDays == holyDays &&
      other.friday == friday &&
      other.fridayMinutes == fridayMinutes;

  @override
  int get hashCode => Object.hash(
    Object.hashAll([for (final p in Prayer.values) isOn(p)]),
    Object.hashAll([for (final p in Prayer.values) preAlertOf(p)]),
    sound,
    verse,
    Object.hashAll(verseTimes),
    versesPerDay,
    sahur,
    sahurMinutes,
    iftar,
    eid,
    holyDays,
    friday,
    fridayMinutes,
  );
}

/// Everything the user set up: the place, how times are calculated, the
/// Hijri adjustment, the meal language and notifications. One document in
/// a backed-up store.
@immutable
class PrayerProfile {
  const PrayerProfile({
    this.place,
    this.calc = const CalcSettings(),
    this.hijriAdjustment = 0,
    this.mealLanguage,
    this.notifications = const NotificationPrefs(),
  });

  /// null until the user picks a city.
  final Place? place;
  final CalcSettings calc;

  /// Days added to the Umm al-Qura date (−2…+2).
  final int hijriAdjustment;

  /// null = from the app language.
  final MealLanguage? mealLanguage;
  final NotificationPrefs notifications;

  MealLanguage mealFor(String languageCode) =>
      mealLanguage ?? MealLanguageX.defaultFor(languageCode);

  PrayerProfile copyWith({
    Place? place,
    CalcSettings? calc,
    int? hijriAdjustment,
    MealLanguage? Function()? mealLanguage,
    NotificationPrefs? notifications,
  }) => PrayerProfile(
    place: place ?? this.place,
    calc: calc ?? this.calc,
    hijriAdjustment: hijriAdjustment ?? this.hijriAdjustment,
    mealLanguage: mealLanguage != null ? mealLanguage() : this.mealLanguage,
    notifications: notifications ?? this.notifications,
  );

  Map<String, Object?> toMap() => {
    if (place != null) 'place': place!.toMap(),
    'calc': calc.toMap(),
    'hijriAdjustment': hijriAdjustment,
    if (mealLanguage != null) 'mealLanguage': mealLanguage!.name,
    'notifications': notifications.toMap(),
  };

  factory PrayerProfile.fromMap(Map<String, Object?> map) {
    Map<String, Object?> sub(String key) => map[key] is Map
        ? Map<String, Object?>.from(map[key]! as Map)
        : const {};
    return PrayerProfile(
      place: Place.tryParse(map['place']),
      calc: CalcSettings.fromMap(sub('calc')),
      hijriAdjustment: ((map['hijriAdjustment'] as num?)?.toInt() ?? 0).clamp(
        -2,
        2,
      ),
      mealLanguage: MealLanguage.values
          .where((l) => l.name == map['mealLanguage'])
          .firstOrNull,
      notifications: NotificationPrefs.fromMap(sub('notifications')),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PrayerProfile &&
      other.place == place &&
      other.calc == calc &&
      other.hijriAdjustment == hijriAdjustment &&
      other.mealLanguage == mealLanguage &&
      other.notifications == notifications;

  @override
  int get hashCode =>
      Object.hash(place, calc, hijriAdjustment, mealLanguage, notifications);
}

/// A verse the user saved.
@immutable
class Favorite {
  const Favorite({required this.ref, required this.savedAt});

  final String ref;
  final DateTime savedAt;

  Map<String, Object?> toMap() => {
    'ref': ref,
    'savedAt': savedAt.millisecondsSinceEpoch,
  };

  factory Favorite.fromMap(String id, Map<String, Object?> map) => Favorite(
    ref: map['ref'] as String? ?? id,
    savedAt: DateTime.fromMillisecondsSinceEpoch(
      (map['savedAt'] as num?)?.toInt() ?? 0,
    ),
  );
}

/// A place picked before (the city picker lists the last few).
@immutable
class RecentPlace {
  const RecentPlace({required this.place, required this.usedAt});

  final Place place;
  final DateTime usedAt;

  Map<String, Object?> toMap() => {
    'place': place.toMap(),
    'usedAt': usedAt.millisecondsSinceEpoch,
  };

  static RecentPlace? fromMap(String id, Map<String, Object?> map) {
    final place = Place.tryParse(map['place']);
    if (place == null) return null;
    return RecentPlace(
      place: place,
      usedAt: DateTime.fromMillisecondsSinceEpoch(
        (map['usedAt'] as num?)?.toInt() ?? 0,
      ),
    );
  }
}
