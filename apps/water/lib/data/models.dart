import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

enum DrinkType {
  water('💧', 1.0, free: true),
  tea('🍵', 0.9),
  coffee('☕', 0.8),
  juice('🧃', 0.9),
  milk('🥛', 0.9),
  sparkling('🫧', 1.0);

  const DrinkType(this.emoji, this.hydration, {this.free = false});

  final String emoji;

  /// Share of the volume that counts towards the hydration goal.
  final double hydration;
  final bool free;

  static DrinkType parse(Object? v) =>
      DrinkType.values.where((d) => d.name == v).firstOrNull ?? DrinkType.water;
}

@immutable
class Intake {
  const Intake({
    required this.id,
    required this.ml,
    required this.at,
    this.type = DrinkType.water,
  });

  final String id;
  final int ml;
  final DateTime at;
  final DrinkType type;

  /// Volume counted towards the goal.
  int get effectiveMl => (ml * type.hydration).round();

  Intake copyWith({int? ml, DateTime? at, DrinkType? type}) => Intake(
    id: id,
    ml: ml ?? this.ml,
    at: at ?? this.at,
    type: type ?? this.type,
  );

  Map<String, Object?> toMap() => {
    'ml': ml,
    'at': at.millisecondsSinceEpoch,
    'day': Dates.dayKey(at),
    'type': type.name,
  };

  static Intake fromMap(String id, Map<String, Object?> m) => Intake(
    id: id,
    ml: (m['ml'] as num?)?.toInt() ?? 0,
    at: DateTime.fromMillisecondsSinceEpoch((m['at'] as num?)?.toInt() ?? 0),
    type: DrinkType.parse(m['type']),
  );
}

enum VolumeUnit { ml, oz }

/// User profile & preferences. Stored as a document (not in KvStore) so it
/// is part of backups.
@immutable
class WaterProfile {
  const WaterProfile({
    this.goalMl = 2000,
    this.unit = VolumeUnit.ml,
    this.goalPersonalized = false,
    this.remindersEnabled = true,
    this.intervalHours = 2,
    this.startMinutes = 9 * 60,
    this.endMinutes = 21 * 60,
    this.customSizes = const [],
  });

  final int goalMl;
  final VolumeUnit unit;
  final bool goalPersonalized;
  final bool remindersEnabled;
  final int intervalHours;
  final int startMinutes;
  final int endMinutes;

  /// The user's own quick-add sizes in ml (premium): exactly
  /// [kQuickSizeCount] entries, or empty for the unit's defaults.
  final List<int> customSizes;

  WaterProfile copyWith({
    int? goalMl,
    VolumeUnit? unit,
    bool? goalPersonalized,
    bool? remindersEnabled,
    int? intervalHours,
    int? startMinutes,
    int? endMinutes,
    List<int>? customSizes,
  }) => WaterProfile(
    goalMl: goalMl ?? this.goalMl,
    unit: unit ?? this.unit,
    goalPersonalized: goalPersonalized ?? this.goalPersonalized,
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    intervalHours: intervalHours ?? this.intervalHours,
    startMinutes: startMinutes ?? this.startMinutes,
    endMinutes: endMinutes ?? this.endMinutes,
    customSizes: customSizes ?? this.customSizes,
  );

  Map<String, Object?> toMap() => {
    'goalMl': goalMl,
    'unit': unit.name,
    'goalPersonalized': goalPersonalized,
    'remindersEnabled': remindersEnabled,
    'intervalHours': intervalHours,
    'startMinutes': startMinutes,
    'endMinutes': endMinutes,
    'customSizes': customSizes,
  };

  static WaterProfile fromMap(String _, Map<String, Object?> m) => WaterProfile(
    goalMl: ((m['goalMl'] as num?)?.toInt() ?? 2000).clamp(500, 6000),
    unit: m['unit'] == 'oz' ? VolumeUnit.oz : VolumeUnit.ml,
    goalPersonalized: m['goalPersonalized'] == true,
    remindersEnabled: m['remindersEnabled'] != false,
    intervalHours: ((m['intervalHours'] as num?)?.toInt() ?? 2).clamp(1, 4),
    startMinutes: (m['startMinutes'] as num?)?.toInt() ?? 9 * 60,
    endMinutes: (m['endMinutes'] as num?)?.toInt() ?? 21 * 60,
    customSizes: _parseSizes(m['customSizes']),
  );

  /// Missing (older backups) or malformed lists fall back to the defaults.
  static List<int> _parseSizes(Object? raw) {
    if (raw is! List || raw.length != kQuickSizeCount) return const [];
    if (raw.any((v) => v is! num)) return const [];
    return List.unmodifiable([
      for (final v in raw) (v as num).round().clamp(kMinCupMl, kMaxCupMl),
    ]);
  }

  /// Reminder times (minutes after midnight) between start and end.
  List<int> reminderTimes() => [
    for (
      var t = startMinutes;
      t <= endMinutes && t < 24 * 60;
      t += intervalHours * 60
    )
      t,
  ];

  /// Quick-add sizes in ml: the user's own, or defaults chosen to be round
  /// numbers in the active unit.
  List<int> get quickSizes =>
      customSizes.length == kQuickSizeCount ? customSizes : defaultQuickSizes;

  List<int> get defaultQuickSizes => unit == VolumeUnit.ml
      ? const [150, 250, 330, 500]
      : const [237, 355, 473, 591]; // 8, 12, 16, 20 oz

  /// Returns a profile whose quick-add button [index] logs [ml].
  WaterProfile withQuickSize(int index, int ml) => copyWith(
    customSizes: List.unmodifiable([
      for (final (i, size) in quickSizes.indexed)
        i == index ? ml.clamp(kMinCupMl, kMaxCupMl) : size,
    ]),
  );
}

/// Number of quick-add buttons on the Today screen.
const int kQuickSizeCount = 4;

/// Range (and 10 ml step) of a single logged drink or cup size.
const int kMinCupMl = 50;
const int kMaxCupMl = 1500;
const int kCupStepMl = 10;

const double kMlPerOz = 29.5735;

/// Suggested goal: ~33 ml per kg, +500 ml when active, rounded to 50 ml.
int suggestGoalMl({required double weightKg, required bool active}) {
  final raw = weightKg * 33 + (active ? 500 : 0);
  return ((raw / 50).round() * 50).clamp(1000, 5000);
}

String formatVolume(int ml, VolumeUnit unit, String locale) {
  if (unit == VolumeUnit.oz) {
    return '${NumberFormat.decimalPattern(locale).format((ml / kMlPerOz).round())} oz';
  }
  if (ml >= 1000) {
    final l = NumberFormat('#,##0.##', locale).format(ml / 1000);
    return '$l L';
  }
  return '${NumberFormat.decimalPattern(locale).format(ml)} ml';
}

/// Consecutive days (ending today, or yesterday if today isn't done yet)
/// on which the goal was reached.
int goalStreak(Map<String, int> totals, int goalMl, DateTime today) {
  var streak = 0;
  var day = Dates.dateOnly(today);
  if ((totals[Dates.dayKey(day)] ?? 0) < goalMl) {
    day = Dates.addDays(day, -1);
  }
  while ((totals[Dates.dayKey(day)] ?? 0) >= goalMl) {
    streak++;
    day = Dates.addDays(day, -1);
  }
  return streak;
}
