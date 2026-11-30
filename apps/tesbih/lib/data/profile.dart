import 'package:flutter/foundation.dart';

import 'dhikr.dart';
import 'palettes.dart';

const kDefaultDailyGoal = 100;
const kGoalChoices = <int>[33, 99, 100, 300, 500, 1000];
const kMinDailyGoal = 1;
const kMaxDailyGoal = 10000;

/// 21:00, after the evening prayer in most places.
const kDefaultReminderMinutes = 21 * 60;

/// The settings that matter when you change phones: daily goal, reminder,
/// the targets you picked for presets, look and sound. A document (not
/// KvStore) so it is part of backups.
@immutable
class TesbihProfile {
  const TesbihProfile({
    this.dailyGoal = kDefaultDailyGoal,
    this.reminderOn = false,
    this.reminderMinutes = kDefaultReminderMinutes,
    this.targets = const {},
    this.palette = TesbihPalette.classic,
    this.sound = false,
  });

  final int dailyGoal;

  /// The daily "your dhikr is waiting" reminder (off by default).
  final bool reminderOn;

  /// Minutes after local midnight.
  final int reminderMinutes;

  /// Targets chosen for presets (preset id → target; [kEndless] = none).
  final Map<String, int> targets;

  /// The chosen look; premium palettes fall back to classic without it.
  final TesbihPalette palette;

  /// A soft click on every count.
  final bool sound;

  /// The target of a preset: the user's choice or its default.
  int presetTarget(Dhikr preset) => targets[preset.id] ?? preset.target;

  TesbihProfile copyWith({
    int? dailyGoal,
    bool? reminderOn,
    int? reminderMinutes,
    Map<String, int>? targets,
    TesbihPalette? palette,
    bool? sound,
  }) => TesbihProfile(
    dailyGoal: dailyGoal ?? this.dailyGoal,
    reminderOn: reminderOn ?? this.reminderOn,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    targets: targets ?? this.targets,
    palette: palette ?? this.palette,
    sound: sound ?? this.sound,
  );

  TesbihProfile withTarget(String presetId, int target) =>
      copyWith(targets: {...targets, presetId: sanitizeTarget(target)});

  Map<String, Object?> toMap() => {
    'dailyGoal': dailyGoal,
    'reminderOn': reminderOn,
    'reminderMinutes': reminderMinutes,
    'targets': targets,
    'palette': palette.name,
    'sound': sound,
  };

  static TesbihProfile fromMap(String _, Map<String, Object?> m) {
    final raw = m['targets'];
    return TesbihProfile(
      dailyGoal: ((m['dailyGoal'] as num?)?.toInt() ?? kDefaultDailyGoal).clamp(
        kMinDailyGoal,
        kMaxDailyGoal,
      ),
      reminderOn: m['reminderOn'] == true,
      reminderMinutes:
          ((m['reminderMinutes'] as num?)?.toInt() ?? kDefaultReminderMinutes)
              .clamp(0, 24 * 60 - 1),
      targets: {
        if (raw is Map)
          for (final e in raw.entries)
            if (e.value is num)
              '${e.key}': sanitizeTarget((e.value as num).toInt()),
      },
      palette: TesbihPalette.values.firstWhere(
        (p) => p.name == m['palette'],
        orElse: () => TesbihPalette.classic,
      ),
      sound: m['sound'] == true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TesbihProfile &&
      other.dailyGoal == dailyGoal &&
      other.reminderOn == reminderOn &&
      other.reminderMinutes == reminderMinutes &&
      mapEquals(other.targets, targets) &&
      other.palette == palette &&
      other.sound == sound;

  @override
  int get hashCode => Object.hash(
    dailyGoal,
    reminderOn,
    reminderMinutes,
    Object.hashAllUnordered([
      for (final e in targets.entries) Object.hash(e.key, e.value),
    ]),
    palette,
    sound,
  );
}
