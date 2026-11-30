import 'package:adhan_dart/adhan_dart.dart' as adhan;
import 'package:flutter/foundation.dart';

/// The six daily times, in order.
enum Prayer { fajr, sunrise, dhuhr, asr, maghrib, isha }

extension PrayerX on Prayer {
  /// Sunrise ends the Fajr prayer's time; it is not a prayer itself.
  bool get isPrayer => this != Prayer.sunrise;
}

/// Calculation methods offered in settings. Diyanet uses our own engine
/// (it reproduces Diyanet's published tables, see diyanet.dart); every
/// other method goes through package:adhan_dart.
enum CalcMethod {
  diyanet,
  mwl,
  isna,
  egypt,
  karachi,
  ummAlQura,
  kemenag,
  singapore,
  uoif,
  moonsighting,
  dubai,
  qatar,
  kuwait,
  gulf,
  jordan,
  morocco,
  tunisia,
  algeria,
  russia,
  portugal,
  tehran,
}

extension CalcMethodX on CalcMethod {
  /// Twilight angles shown under the method name.
  String get angles => switch (this) {
    CalcMethod.diyanet => '18° / 17°',
    CalcMethod.mwl => '18° / 17°',
    CalcMethod.isna => '15° / 15°',
    CalcMethod.egypt => '19.5° / 17.5°',
    CalcMethod.karachi => '18° / 18°',
    CalcMethod.ummAlQura => '18.5° / 90 min',
    CalcMethod.kemenag => '20° / 18°',
    CalcMethod.singapore => '20° / 18°',
    CalcMethod.uoif => '12° / 12°',
    CalcMethod.moonsighting => '18° / 18°',
    CalcMethod.dubai => '18.2° / 18.2°',
    CalcMethod.qatar => '18° / 90 min',
    CalcMethod.kuwait => '18° / 17.5°',
    CalcMethod.gulf => '19.5° / 90 min',
    CalcMethod.jordan => '18° / 18°',
    CalcMethod.morocco => '19° / 17°',
    CalcMethod.tunisia => '18° / 18°',
    CalcMethod.algeria => '18° / 17°',
    CalcMethod.russia => '16° / 15°',
    CalcMethod.portugal => '18° / 77 min',
    CalcMethod.tehran => '17.7° / 14°',
  };

  /// adhan_dart's preset (not used for [CalcMethod.diyanet]).
  adhan.CalculationParameters adhanParameters() => switch (this) {
    CalcMethod.diyanet => adhan.CalculationMethodParameters.turkiye(),
    CalcMethod.mwl => adhan.CalculationMethodParameters.muslimWorldLeague(),
    CalcMethod.isna => adhan.CalculationMethodParameters.northAmerica(),
    CalcMethod.egypt => adhan.CalculationMethodParameters.egyptian(),
    CalcMethod.karachi => adhan.CalculationMethodParameters.karachi(),
    CalcMethod.ummAlQura => adhan.CalculationMethodParameters.ummAlQura(),
    CalcMethod.kemenag => adhan.CalculationMethodParameters.indonesian(),
    CalcMethod.singapore => adhan.CalculationMethodParameters.singapore(),
    CalcMethod.uoif => adhan.CalculationMethodParameters.france(),
    CalcMethod.moonsighting =>
      adhan.CalculationMethodParameters.moonsightingCommittee(),
    CalcMethod.dubai => adhan.CalculationMethodParameters.dubai(),
    CalcMethod.qatar => adhan.CalculationMethodParameters.qatar(),
    CalcMethod.kuwait => adhan.CalculationMethodParameters.kuwait(),
    CalcMethod.gulf => adhan.CalculationMethodParameters.gulfRegion(),
    CalcMethod.jordan => adhan.CalculationMethodParameters.jordan(),
    CalcMethod.morocco => adhan.CalculationMethodParameters.morocco(),
    CalcMethod.tunisia => adhan.CalculationMethodParameters.tunisia(),
    CalcMethod.algeria => adhan.CalculationMethodParameters.algerian(),
    CalcMethod.russia => adhan.CalculationMethodParameters.russia(),
    CalcMethod.portugal => adhan.CalculationMethodParameters.portugal(),
    CalcMethod.tehran => adhan.CalculationMethodParameters.tehran(),
  };

  /// The method a new user gets for their app language.
  static CalcMethod defaultFor(String languageCode) => switch (languageCode) {
    'tr' || 'de' => CalcMethod.diyanet,
    'id' => CalcMethod.kemenag,
    'fr' => CalcMethod.uoif,
    _ => CalcMethod.mwl,
  };
}

/// Asr: the standard (Shafi'i, Maliki, Hanbali; Diyanet's "asr-ı evvel")
/// shadow length or the Hanafi one ("asr-ı sânî").
enum Madhab { standard, hanafi }

/// What to do where twilight never ends (high latitudes in summer).
enum HighLatitudeRule {
  /// The method's own rule (Diyanet's) or adhan's recommendation: one
  /// seventh of the night above 48°, the middle of the night below.
  auto,
  middleOfTheNight,
  seventhOfTheNight,
  twilightAngle,
}

/// Everything that decides the times besides the place and the date.
@immutable
class CalcSettings {
  const CalcSettings({
    this.method = CalcMethod.diyanet,
    this.madhab = Madhab.standard,
    this.highLatitude = HighLatitudeRule.auto,
    this.adjustments = const {},
  });

  final CalcMethod method;
  final Madhab madhab;
  final HighLatitudeRule highLatitude;

  /// User's minute offsets per time (−10…+10).
  final Map<Prayer, int> adjustments;

  int adjustment(Prayer p) => adjustments[p] ?? 0;

  CalcSettings copyWith({
    CalcMethod? method,
    Madhab? madhab,
    HighLatitudeRule? highLatitude,
    Map<Prayer, int>? adjustments,
  }) => CalcSettings(
    method: method ?? this.method,
    madhab: madhab ?? this.madhab,
    highLatitude: highLatitude ?? this.highLatitude,
    adjustments: adjustments ?? this.adjustments,
  );

  Map<String, Object?> toMap() => {
    'method': method.name,
    'madhab': madhab.name,
    'highLatitude': highLatitude.name,
    'adjustments': {
      for (final e in adjustments.entries)
        if (e.value != 0) e.key.name: e.value,
    },
  };

  factory CalcSettings.fromMap(Map<String, Object?> map) {
    T pick<T extends Enum>(List<T> values, Object? name, T fallback) =>
        values.firstWhere((v) => v.name == name, orElse: () => fallback);
    final adj = map['adjustments'];
    return CalcSettings(
      method: pick(CalcMethod.values, map['method'], CalcMethod.diyanet),
      madhab: pick(Madhab.values, map['madhab'], Madhab.standard),
      highLatitude: pick(
        HighLatitudeRule.values,
        map['highLatitude'],
        HighLatitudeRule.auto,
      ),
      adjustments: adj is Map
          ? {
              for (final p in Prayer.values)
                if (adj[p.name] is num)
                  p: (adj[p.name]! as num).toInt().clamp(-10, 10),
            }
          : const {},
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CalcSettings &&
      other.method == method &&
      other.madhab == madhab &&
      other.highLatitude == highLatitude &&
      Prayer.values.every((p) => other.adjustment(p) == adjustment(p));

  @override
  int get hashCode => Object.hash(
    method,
    madhab,
    highLatitude,
    Object.hashAll([for (final p in Prayer.values) adjustment(p)]),
  );
}
