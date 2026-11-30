import 'dart:math';
import 'dart:ui';

import 'package:app_core/app_core.dart';

import 'data/models.dart';
import 'data/timer.dart';
import 'state/providers.dart';

/// `--dart-define=DEMO_DATA=true`: eight weeks of focus sessions (a morning
/// and an afternoon block on weekdays, lighter weekends, an unbroken goal
/// streak for the last two weeks), labels with a clear favourite, two
/// custom labels in the device language, two sessions done today and a
/// focus session running right now — for store screenshots and demos.
Future<void> seedFocusDemo(CoreServices services) async {
  if (services.kv.getBool('demo_seeded')) return;
  final repo = FocusRepository(services.db);
  final lang = PlatformDispatcher.instance.locale.languageCode;
  final demo = buildDemo(now: DateTime.now(), lang: lang);
  await repo.saveProfile(const FocusProfile());
  for (final label in demo.labels) {
    await repo.saveLabel(label);
  }
  await repo.sessions.putAll({for (final s in demo.sessions) s.id: s});
  await services.kv.set(TimerNotifier.kvKey, demo.timer.toMap());
  await services.kv.set('settings_onboarding_done', true);
  await services.kv.set('demo_seeded', true);
}

/// Random seed for [buildDemo], picked so that the stats tell the intended
/// story (goal reached most days, a clear favourite label, mornings as the
/// best hours) on any weekday the screenshots are taken
/// (test/demo_test.dart).
const kDemoSeed = 16;

/// Time left on the demo's running session when it is seeded. The store
/// screenshot tool captures about ten seconds after launch, so the dial
/// reads 14:32.
const kDemoRemaining = Duration(minutes: 14, seconds: 42);

const kDemoThesisId = '${kCustomLabelPrefix}demo-thesis';
const kDemoSideId = '${kCustomLabelPrefix}demo-side';

/// How many days of history the demo has before today.
const kDemoDays = 56;

typedef Demo = ({
  List<FocusLabel> labels,
  List<FocusSession> sessions,
  TimerState timer,
});

/// The demo data for [now]: custom label names in [lang] (English for
/// languages without demo text).
Demo buildDemo({
  required DateTime now,
  required String lang,
  int seed = kDemoSeed,
}) {
  final random = Random(seed);
  final today = Dates.today(now);
  double gauss() {
    // Box–Muller: a standard normal draw.
    final u = 1 - random.nextDouble();
    final v = random.nextDouble();
    return sqrt(-2 * log(u)) * cos(2 * pi * v);
  }

  String pick(Map<String, double> weights) {
    var r = random.nextDouble() * weights.values.fold(0.0, (a, b) => a + b);
    for (final e in weights.entries) {
      r -= e.value;
      if (r <= 0) return e.key;
    }
    return weights.keys.last;
  }

  final names = _labelNames[lang] ?? _labelNames['en']!;
  final created = Dates.addDays(today, -kDemoDays - 4);
  final labels = [
    FocusLabel(
      id: kDemoThesisId,
      emoji: '🎓',
      name: names.thesis,
      createdAt: created,
    ),
    FocusLabel(
      id: kDemoSideId,
      emoji: '🚀',
      name: names.side,
      createdAt: created.add(const Duration(minutes: 1)),
    ),
  ];

  // Who works on what, when (label id → weight; '' = no label).
  const weekdayMorning = {
    'code': 0.62,
    'work': 0.2,
    'writing': 0.08,
    '': 0.1,
  };
  const weekdayAfternoon = {
    kDemoThesisId: 0.5,
    'writing': 0.2,
    'reading': 0.15,
    'code': 0.15,
  };
  const weekend = {
    kDemoSideId: 0.34,
    'reading': 0.3,
    'creative': 0.2,
    kDemoThesisId: 0.16,
  };

  final sessions = <FocusSession>[];
  var n = 0;

  /// A block of back-to-back sessions from [start]: 25 minutes each, a
  /// 5-minute break between (a long one after every fourth), a minute or
  /// two to get going. Returns when the block ended.
  DateTime block(
    DateTime start,
    int count,
    Map<String, double> labelsFor, {
    bool partialAtEnd = false,
  }) {
    var at = start;
    for (var i = 0; i < count; i++) {
      at = at.add(Duration(seconds: 30 + random.nextInt(150)));
      final label = pick(labelsFor);
      final manual = random.nextDouble() < 0.03;
      sessions.add(
        manual
            ? FocusSession.manual(
                id: 'demo-${n++}',
                start: at,
                minutes: 25,
                labelId: label.isEmpty ? null : label,
              )
            : FocusSession(
                id: 'demo-${n++}',
                start: at,
                end: at.add(const Duration(minutes: 25)),
                seconds: 25 * 60,
                labelId: label.isEmpty ? null : label,
              ),
      );
      at = at.add(
        Duration(minutes: 25 + ((i + 1) % kLongBreakEvery == 0 ? 15 : 5)),
      );
    }
    if (partialAtEnd) {
      // Got interrupted: stopped early.
      final minutes = 8 + random.nextInt(12);
      sessions.add(
        FocusSession(
          id: 'demo-${n++}',
          start: at,
          end: at.add(Duration(minutes: minutes)),
          seconds: minutes * 60,
          labelId: pick(labelsFor).nullIfEmpty,
          completed: false,
        ),
      );
      at = at.add(Duration(minutes: minutes));
    }
    return at;
  }

  for (var back = kDemoDays; back >= 1; back--) {
    final day = Dates.addDays(today, -back);
    // The last two weeks: on goal every day.
    final streak = back <= 14;
    final int target;
    switch (day.weekday) {
      case DateTime.saturday:
        target = streak || random.nextDouble() < 0.55
            ? 4
            : 1 + random.nextInt(3);
      case DateTime.sunday:
        target = streak
            ? 4
            : random.nextDouble() < 0.3
            ? 4
            : random.nextInt(3);
      default:
        target = !streak && random.nextDouble() < 0.12
            ? 2 + random.nextInt(2)
            : 4 + random.nextInt(3);
    }
    if (target == 0) continue;
    final weekendDay = day.weekday >= DateTime.saturday;
    DateTime at(double hour, double spread) {
      final minutes = (hour * 60 + gauss() * spread).round();
      return DateTime(day.year, day.month, day.day, 0, minutes);
    }

    if (weekendDay) {
      final morning = min(target, 2 + random.nextInt(2));
      block(at(10, 20), morning, weekend);
      if (target > morning) block(at(15.5, 25), target - morning, weekend);
      continue;
    }
    final morning = min(target, 2 + random.nextInt(3));
    final interrupted = random.nextDouble() < 0.12;
    block(at(8.75, 12), morning, weekdayMorning, partialAtEnd: interrupted);
    if (target > morning) {
      block(at(14, 18), target - morning, weekdayAfternoon);
    }
  }

  // Today: two sessions done and the third one running right now.
  final runningSince = now.subtract(
    const Duration(minutes: kDefaultFocusMinutes) - kDemoRemaining,
  );
  var end = runningSince.subtract(const Duration(minutes: 5));
  for (final (i, label) in ['code', kDemoThesisId].indexed) {
    final start = end.subtract(const Duration(minutes: 25));
    sessions.add(
      FocusSession(
        id: 'demo-today-$i',
        start: start,
        end: end,
        seconds: 25 * 60,
        labelId: label,
      ),
    );
    end = start.subtract(const Duration(minutes: 5));
  }
  final timer = TimerState(
    startedAt: runningSince,
    planned: const Duration(minutes: kDefaultFocusMinutes),
    cycle: 2,
    cycleDay: Dates.dayKey(runningSince),
    labelId: kDemoThesisId,
  );
  return (labels: labels, sessions: sessions, timer: timer);
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}

const _labelNames = <String, ({String thesis, String side})>{
  'en': (thesis: 'Thesis', side: 'Side project'),
  'tr': (thesis: 'Tez', side: 'Yan proje'),
  'de': (thesis: 'Abschlussarbeit', side: 'Nebenprojekt'),
  'es': (thesis: 'Tesis', side: 'Proyecto personal'),
  'fr': (thesis: 'Mémoire', side: 'Projet perso'),
  'pt': (thesis: 'TCC', side: 'Projeto pessoal'),
  'id': (thesis: 'Skripsi', side: 'Proyek sampingan'),
};
