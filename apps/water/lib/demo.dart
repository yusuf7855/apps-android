import 'dart:math';

import 'package:app_core/app_core.dart';

import 'data/models.dart';
import 'state/providers.dart';

/// `--dart-define=DEMO_DATA=true`: seeds a profile and 3 weeks of intakes.
Future<void> seedWaterDemo(CoreServices services) async {
  if (services.kv.getBool('demo_seeded')) return;
  final repo = WaterRepository(services.db);
  final random = Random(3);
  final today = Dates.today();
  await repo.saveProfile(
    const WaterProfile(goalMl: 2400, goalPersonalized: true),
  );
  for (var back = 21; back >= 1; back--) {
    final day = Dates.addDays(today, -back);
    final glasses = 5 + random.nextInt(6);
    for (var i = 0; i < glasses; i++) {
      final ml = [250, 330, 500][random.nextInt(3)];
      await repo.intakes.put(
        'demo-$back-$i',
        Intake(
          id: 'demo-$back-$i',
          ml: ml,
          at: DateTime(
            day.year,
            day.month,
            day.day,
            8 + i * 1,
            random.nextInt(60),
          ),
          type: i == 1 ? DrinkType.coffee : DrinkType.water,
        ),
      );
    }
  }
  final now = DateTime.now();
  for (final (i, ml) in [330, 250, 500].indexed) {
    final at = DateTime(today.year, today.month, today.day, 8 + i * 2, 15);
    if (at.isAfter(now)) break;
    await repo.intakes.put(
      'demo-today-$i',
      Intake(id: 'demo-today-$i', ml: ml, at: at),
    );
  }
  await services.kv.set('settings_onboarding_done', true);
  await services.kv.set('demo_seeded', true);
}
