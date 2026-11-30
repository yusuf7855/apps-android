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
  final lang = PlatformDispatcher.instance.locale.languageCode;
  // Demo names in the screenshot language (English for any other).
  String t(Map<String, String> byLang) => byLang[lang] ?? byLang['en']!;
  final created = Dates.addDays(today, -62);
  final habits = [
    Habit(
      id: 'demo-read',
      name: t({
        'en': 'Read 10 pages',
        'tr': '10 sayfa kitap oku',
        'de': '10 Seiten lesen',
        'es': 'Leer 10 páginas',
        'fr': 'Lire 10 pages',
        'pt': 'Ler 10 páginas',
        'id': 'Baca 10 halaman',
      }),
      emoji: '📚',
      color: 0xFF7C5CFF,
      createdAt: created,
      reminderMinutes: 21 * 60,
      order: 0,
    ),
    Habit(
      id: 'demo-water',
      name: t({
        'en': 'Drink water',
        'tr': 'Su iç',
        'de': 'Wasser trinken',
        'es': 'Beber agua',
        'fr': "Boire de l'eau",
        'pt': 'Beber água',
        'id': 'Minum air',
      }),
      emoji: '💧',
      color: 0xFF0EA5E9,
      goal: 8,
      createdAt: created,
      order: 1,
    ),
    Habit(
      id: 'demo-walk',
      name: t({
        'en': 'Walk 30 minutes',
        'tr': '30 dakika yürü',
        'de': '30 Minuten gehen',
        'es': 'Caminar 30 minutos',
        'fr': 'Marcher 30 minutes',
        'pt': 'Caminhar 30 minutos',
        'id': 'Jalan kaki 30 menit',
      }),
      emoji: '🚶',
      color: 0xFF22C55E,
      createdAt: created,
      order: 2,
    ),
    Habit(
      id: 'demo-meditate',
      name: t({
        'en': 'Meditate',
        'tr': 'Meditasyon yap',
        'de': 'Meditieren',
        'es': 'Meditar',
        'fr': 'Méditer',
        'pt': 'Meditar',
        'id': 'Meditasi',
      }),
      emoji: '🧘',
      color: 0xFF14B8A6,
      createdAt: created,
      reminderMinutes: 7 * 60 + 30,
      order: 3,
    ),
    Habit(
      id: 'demo-gym',
      name: t({
        'en': 'Gym',
        'tr': 'Spor salonu',
        'de': 'Fitnessstudio',
        'es': 'Gimnasio',
        'fr': 'Salle de sport',
        'pt': 'Academia',
        'id': 'Gym',
      }),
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
