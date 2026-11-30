import 'dart:math';
import 'dart:ui';

import 'package:app_core/app_core.dart';

import 'data/models.dart';
import 'state/providers.dart';

/// `--dart-define=DEMO_DATA=true`: ten weeks of nights (weekday alarm,
/// later weekends, a few late nights, gaps early on and an unbroken recent
/// streak), tags that really move the night (late caffeine and screens
/// worse, exercise better) and last night logged — for store screenshots
/// and demos.
Future<void> seedSleepDemo(CoreServices services) async {
  if (services.kv.getBool('demo_seeded')) return;
  final repo = SleepRepository(services.db);
  final tr = PlatformDispatcher.instance.locale.languageCode == 'tr';
  await repo.saveProfile(const SleepProfile());
  final nights = buildDemoNights(now: DateTime.now(), tr: tr);
  await repo.nights.putAll({for (final n in nights) n.id: n});
  await services.kv.set('settings_onboarding_done', true);
  await services.kv.set('demo_seeded', true);
}

/// Random seed for [buildDemoNights], picked so that "what affects your
/// sleep" and the week's stats tell the intended story on any weekday the
/// screenshots are taken (test/demo_test.dart).
const kDemoSeed = 9843;

/// How each tag moves a night in the demo (the demo's "truth"): bedtime
/// shift, sleep lost or gained in the morning (minutes) and quality.
const _effects = <String, ({int bed, int wake, double quality})>{
  'caffeine': (bed: 25, wake: -10, quality: -0.9),
  'screen': (bed: 30, wake: 0, quality: -0.7),
  'exercise': (bed: -15, wake: 5, quality: 0.8),
  'alcohol': (bed: 20, wake: -25, quality: -0.7),
  'stress': (bed: 15, wake: -15, quality: -0.6),
  'nap': (bed: 30, wake: 0, quality: -0.2),
  'noise': (bed: 0, wake: -25, quality: -0.8),
};

/// The demo nights: the 69 nights before last night (a few skipped early
/// on) plus last night, unless that would end in the future.
List<Night> buildDemoNights({
  required DateTime now,
  required bool tr,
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

  final notes = tr
      ? const [
          'Akşam yürüyüşü iyi geldi, hemen uyudum 🌙',
          'Komşular gece geç saate kadar gürültü yaptı.',
          'Yatakta telefona fazla daldım.',
          'Öğleden sonra ikinci kahve hataydı ☕',
          'Pencere açık uyudum, serin ve sessizdi.',
          'Toplantı stresi, kafam bir türlü susmadı.',
          'Hafta sonu uzun bir uyku, çok dinlendim.',
          'Yogadan sonra derin uyudum 🧘',
        ]
      : const [
          'Evening walk helped, out like a light 🌙',
          'Neighbours were loud until late.',
          'Scrolled in bed for way too long.',
          'That second afternoon coffee was a mistake ☕',
          'Window open, cool and quiet.',
          'Work stress, my mind kept racing.',
          'Long weekend lie-in, felt so rested.',
          'Slept deeply after yoga 🧘',
        ];

  final nights = <Night>[];
  var noteIndex = 0;
  for (var back = 69; back >= 1; back--) {
    final wakeDay = Dates.addDays(today, -back);
    // An unbroken streak for the last three weeks; a few gaps before.
    if (back > 21 && random.nextDouble() < 0.09) continue;
    final weekend = wakeDay.weekday >= DateTime.saturday;
    final tags = <String>{};
    void maybe(String id, double p) {
      if (random.nextDouble() < p) tags.add(id);
    }

    maybe('caffeine', weekend ? 0.15 : 0.3);
    maybe('screen', 0.35);
    maybe('exercise', weekend ? 0.45 : 0.3);
    maybe('alcohol', weekend ? 0.35 : 0.05);
    maybe('stress', weekend ? 0.05 : 0.22);
    maybe('nap', 0.1);
    maybe('noise', 0.07);

    // Bedtime: minutes from midnight (negative = the evening before).
    var bed = weekend ? 25 + gauss() * 25 : -55 + gauss() * 18;
    // A late night now and then (deadline, a film…).
    final late = !weekend && random.nextDouble() < 0.07;
    if (late) bed = 70 + random.nextDouble() * 40;
    // Wake-up: the weekday alarm, a lie-in at weekends.
    var wake = weekend ? 8 * 60 + 40 + gauss() * 30 : 6 * 60 + 55 + gauss() * 7;
    var quality = 3.3 + (weekend ? 0.2 : 0) + gauss() * 0.45 - (late ? 0.5 : 0);
    for (final id in tags) {
      final e = _effects[id]!;
      bed += e.bed;
      wake += weekend ? e.wake : e.wake / 2; // the alarm rings anyway
      quality += e.quality;
    }
    final hours = (wake - bed) / 60;
    quality += (hours - 7.5) * 0.35;

    final bedtime = DateTime(
      wakeDay.year,
      wakeDay.month,
      wakeDay.day,
      0,
      bed.round(),
    );
    final wakeAt = DateTime(
      wakeDay.year,
      wakeDay.month,
      wakeDay.day,
      0,
      wake.round(),
    );
    final withNote = random.nextDouble() < 0.2;
    nights.add(
      Night(
        id: 'demo-$back',
        bedtime: bedtime,
        wake: wakeAt,
        quality: quality.round().clamp(1, 5),
        tags: tags.toList(),
        note: withNote ? notes[noteIndex++ % notes.length] : '',
      ),
    );
  }

  // Last night: on goal after an evening walk, phone away.
  final eve = Dates.addDays(today, -1);
  final lastWake = DateTime(today.year, today.month, today.day, 7, 2);
  if (lastWake.isBefore(now)) {
    nights.add(
      Night(
        id: 'demo-last',
        bedtime: DateTime(eve.year, eve.month, eve.day, 22, 48),
        wake: lastWake,
        quality: SleepQuality.great.value,
        tags: const ['exercise'],
        note: tr
            ? 'Akşam yürüyüşü, yatakta telefon yok. Harika uyudum ✨'
            : 'Evening walk, no phone in bed. Slept great ✨',
      ),
    );
  }
  return nights;
}
