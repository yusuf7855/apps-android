import 'dart:math';

import 'package:app_core/app_core.dart';

import 'data/models.dart';
import 'state/providers.dart';

/// `--dart-define=DEMO_DATA=true`: five weeks of 16:8 fasts (a few 18:6
/// weekends, some early stops, a recent streak) and a fast in progress —
/// for store screenshots and demos.
Future<void> seedFastingDemo(CoreServices services) async {
  if (services.kv.getBool('demo_seeded')) return;
  final repo = FastingRepository(services.db);
  final random = Random(16);
  final now = DateTime.now();
  final today = Dates.today(now);
  await repo.saveProfile(const FastingProfile());

  // The fast in progress started ~13.5 h ago (ring at ~85%).
  final runningStart = now.subtract(const Duration(hours: 13, minutes: 25));

  for (var back = 35; back >= 1; back--) {
    final endDay = Dates.addDays(today, -back);
    final recent = back <= 9;
    if (!recent && random.nextDouble() < 0.12) continue; // a skipped day
    final eve = Dates.addDays(endDay, -1);
    final start = DateTime(
      eve.year,
      eve.month,
      eve.day,
      19 + random.nextInt(2),
      random.nextInt(60),
    );
    final weekend = endDay.weekday >= DateTime.saturday;
    final plan = weekend ? planFor('18:6') : planFor('16:8');
    var minutes = plan.fastHours * 60 + random.nextInt(75);
    if (!recent && random.nextDouble() < 0.18) {
      minutes = plan.fastHours * 60 - 60 - random.nextInt(150); // early stop
    }
    final end = start.add(Duration(minutes: minutes));
    // Leave room before the running fast.
    if (end.isAfter(runningStart.subtract(const Duration(hours: 3)))) continue;
    final id = 'demo-$back';
    await repo.fasts.put(
      id,
      Fast(
        id: id,
        start: start,
        end: end,
        targetMinutes: plan.fastHours * 60,
        plan: plan.id,
      ),
    );
  }
  await repo.fasts.put(
    'demo-running',
    Fast(
      id: 'demo-running',
      start: runningStart,
      targetMinutes: 16 * 60,
      plan: kDefaultPlanId,
    ),
  );
  await services.kv.set('settings_onboarding_done', true);
  await services.kv.set('demo_seeded', true);
}
