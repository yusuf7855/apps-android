import 'dart:math';
import 'dart:ui';

import 'package:app_core/app_core.dart';

import 'data/counter.dart';
import 'data/days.dart';
import 'data/dhikr.dart';
import 'data/profile.dart';
import 'services/reminders.dart';
import 'state/providers.dart';

/// `--dart-define=DEMO_DATA=true`: six weeks of dhikr (the after-prayer
/// tesbihat two to four times a day, salawat on Fridays, istighfar and
/// the user's own dhikr now and then), an unbroken streak for the last
/// two weeks and more, two custom dhikr in the device language, today
/// under way with the counter at 21 of 33 Subhanallah and the guided
/// tesbihat in its second step — for store screenshots and demos.
Future<void> seedTesbihDemo(CoreServices services) async {
  if (services.kv.getBool('demo_seeded')) return;
  final repo = TesbihRepository(services.db);
  final lang = PlatformDispatcher.instance.locale.languageCode;
  final demo = buildDemo(now: DateTime.now(), lang: lang);
  await repo.saveProfile(demo.profile);
  for (final d in demo.custom) {
    await repo.saveCustom(d);
  }
  await repo.days.putAll({for (final d in demo.days) d.key: d});
  await services.kv.set(CounterNotifier.kvKey, demo.counter.toMap());
  await services.kv.set(GuidedNotifier.kvKey, demo.guided.toMap());
  await services.kv.set('settings_onboarding_done', true);
  await services.kv.set(kReminderOfferedKey, true);
  await services.kv.set('demo_seeded', true);
}

/// Random seed for [buildDemo], picked so that the stats tell the intended
/// story on any weekday the screenshots are taken (test/demo_test.dart).
const kDemoSeed = 14;

/// Days of history before today.
const kDemoDays = 42;

/// The current streak runs back this many days before today.
const kDemoStreakDays = 16;

/// The demo's daily goal: today's ring is most of the way there.
const kDemoGoal = 300;

const kDemoLatifId = '${kCustomDhikrPrefix}demo-latif';
const kDemoHayyId = '${kCustomDhikrPrefix}demo-hayy';

typedef Demo = ({
  List<DayTotal> days,
  List<Dhikr> custom,
  CounterState counter,
  GuidedState guided,
  TesbihProfile profile,
});

/// The demo data for [now]: custom dhikr names in [lang] (English for
/// languages without demo text).
Demo buildDemo({
  required DateTime now,
  required String lang,
  int seed = kDemoSeed,
}) {
  final random = Random(seed);
  final today = Dates.today(now);
  final names = _names[lang] ?? _names['en']!;
  final created = Dates.addDays(today, -kDemoDays - 3);
  final custom = [
    Dhikr(
      id: kDemoLatifId,
      name: names.latif,
      arabic: 'يَا لَطِيفُ',
      // Traditionally 129 times.
      target: 129,
      createdAt: created.add(const Duration(hours: 20)),
    ),
    Dhikr(
      id: kDemoHayyId,
      name: names.hayy,
      arabic: 'يَا حَيُّ يَا قَيُّومُ',
      target: 100,
      createdAt: created.add(const Duration(hours: 20, minutes: 3)),
    ),
  ];

  final days = <DayTotal>[];
  for (var back = kDemoDays; back >= 1; back--) {
    final day = Dates.addDays(today, -back);
    final inStreak = back <= kDemoStreakDays;
    // The day before the streak was missed; before that, now and then.
    if (back == kDemoStreakDays + 1) continue;
    if (!inStreak && random.nextDouble() < 0.12) continue;
    final counts = <String, int>{};
    void add(String id, int n) => counts[id] = (counts[id] ?? 0) + n;
    // The tesbihat after two to four of the day's prayers.
    final sessions = inStreak ? 2 + random.nextInt(3) : 1 + random.nextInt(4);
    for (var i = 0; i < sessions; i++) {
      for (final id in kGuidedSteps) {
        add(id, kGuidedPerStep);
      }
    }
    if (day.weekday == DateTime.friday) {
      add('salawat', 100 * (1 + random.nextInt(2)));
    } else if (random.nextDouble() < 0.3) {
      add('salawat', 33);
    }
    if (random.nextDouble() < 0.45) add('istighfar', 100);
    if (random.nextDouble() < 0.25) add('tahlil', 100);
    if (random.nextDouble() < 0.2) add('hawqala', 33);
    if (random.nextDouble() < 0.15) add('bihamdihi', 100);
    if (random.nextDouble() < 0.3) add(kDemoLatifId, 129);
    if (random.nextDouble() < 0.15) add(kDemoHayyId, 100);
    // A round left unfinished.
    if (random.nextDouble() < 0.3) add('azim', 10 + random.nextInt(23));
    days.add(DayTotal(day, counts));
  }

  // Today: the tesbihat after the dawn and noon prayers, the guided one
  // now in its second step (33 + 12) and 21 on the counter.
  const counter = CounterState(counts: {kSubhanallah: 21});
  const guided = GuidedState(step: 1, count: 12);
  days.add(
    DayTotal(today, {
      kSubhanallah: 2 * 33 + 33 + 21,
      kAlhamdulillah: 2 * 33 + 12,
      kAllahuAkbar: 2 * 33,
    }),
  );

  return (
    days: days,
    custom: custom,
    counter: counter,
    guided: guided,
    profile: const TesbihProfile(dailyGoal: kDemoGoal, reminderOn: true),
  );
}

const _names = <String, ({String latif, String hayy})>{
  'en': (latif: 'Ya Latif', hayy: 'Ya Hayyu ya Qayyum'),
  'tr': (latif: 'Yâ Latîf', hayy: 'Yâ Hayy, yâ Kayyûm'),
  'de': (latif: 'Ya Latif', hayy: 'Ya Hayyu ya Qayyum'),
  'es': (latif: 'Ya Latif', hayy: 'Ya Hayyu ya Qayyum'),
  'fr': (latif: 'Ya Latif', hayy: 'Ya Hayyou ya Qayyoum'),
  'pt': (latif: 'Ya Latif', hayy: 'Ya Hayyu ya Qayyum'),
  'id': (latif: 'Ya Lathif', hayy: 'Ya Hayyu ya Qayyum'),
};
