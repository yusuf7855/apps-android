import 'dart:math';
import 'dart:ui';

import 'package:app_core/app_core.dart';

import 'data/habit.dart';
import 'data/habit_repository.dart';

/// `--dart-define=DEMO_DATA=true`: seeds realistic habits and ~2 months of
/// history on first launch (store screenshots, demos, design reviews).
Future<void> seedHabitDemo(CoreServices services) async {
  if (services.kv.getBool('demo_seeded')) return;
  final repo = HabitRepository(services.db);
  final today = Dates.today();
  final random = Random(7);
  final tr = PlatformDispatcher.instance.locale.languageCode == 'tr';
  String t(String en, String trText) => tr ? trText : en;
  final created = Dates.addDays(today, -62);
  final habits = [
    Habit(
      id: 'demo-read',
      name: t('Read 10 pages', '10 sayfa kitap oku'),
      emoji: '📚',
      color: 0xFF7C5CFF,
      createdAt: created,
      reminderMinutes: 21 * 60,
      order: 0,
    ),
    Habit(
      id: 'demo-water',
      name: t('Drink water', 'Su iç'),
      emoji: '💧',
      color: 0xFF0EA5E9,
      goal: 8,
      createdAt: created,
      order: 1,
    ),
    Habit(
      id: 'demo-walk',
      name: t('Walk 30 minutes', '30 dakika yürü'),
      emoji: '🚶',
      color: 0xFF22C55E,
      createdAt: created,
      order: 2,
    ),
    Habit(
      id: 'demo-meditate',
      name: t('Meditate', 'Meditasyon yap'),
      emoji: '🧘',
      color: 0xFF14B8A6,
      createdAt: created,
      reminderMinutes: 7 * 60 + 30,
      order: 3,
    ),
    Habit(
      id: 'demo-gym',
      name: t('Gym', 'Spor salonu'),
      emoji: '🏋️',
      color: 0xFFF97316,
      weekdays: const [1, 3, 5],
      createdAt: created,
      order: 4,
    ),
  ];
  final rates = {
    'demo-read': 0.9,
    'demo-water': 0.75,
    'demo-walk': 0.7,
    'demo-meditate': 0.82,
    'demo-gym': 0.85,
  };
  for (final h in habits) {
    await repo.save(h);
    for (var d = created; d.isBefore(today); d = Dates.addDays(d, 1)) {
      if (!h.isScheduledOn(d)) continue;
      // Recent days are more consistent → visible current streaks.
      final recent = Dates.daysBetween(d, today) <= 12;
      if (recent || random.nextDouble() < rates[h.id]!) {
        await repo.setCount(h.id, d, h.goal);
      }
    }
  }
  // Today: partly done.
  await repo.setCount('demo-read', today, 1);
  await repo.setCount('demo-water', today, 5);
  await repo.setCount('demo-meditate', today, 1);
  await services.kv.set('settings_onboarding_done', true);
  await services.kv.set('demo_seeded', true);
}
