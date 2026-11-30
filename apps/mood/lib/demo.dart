import 'dart:math';
import 'dart:ui';

import 'package:app_core/app_core.dart';

import 'data/models.dart';
import 'state/providers.dart';

/// `--dart-define=DEMO_DATA=true`: ten weeks of check-ins (one to three a
/// day, a few skipped days early on, an unbroken recent streak), activities
/// that really move the mood (so "what lifts your mood" has a story), some
/// notes and a check-in today — for store screenshots and demos.
Future<void> seedMoodDemo(CoreServices services) async {
  if (services.kv.getBool('demo_seeded')) return;
  final repo = MoodRepository(services.db);
  final now = DateTime.now();
  final today = Dates.today(now);
  final tr = PlatformDispatcher.instance.locale.languageCode == 'tr';
  String t(String en, String trText) => tr ? trText : en;

  final yoga = MoodTag(
    id: '${kCustomTagPrefix}demo-yoga',
    emoji: '🧘',
    name: t('Yoga', 'Yoga'),
    createdAt: Dates.addDays(today, -60),
  );
  await repo.saveTag(yoga);
  await repo.saveProfile(const MoodProfile());

  final entries = buildDemoEntries(now: now, tr: tr, yogaId: yoga.id);
  await repo.entries.putAll({for (final e in entries) e.id: e});
  await services.kv.set('settings_onboarding_done', true);
  await services.kv.set('demo_seeded', true);
}

/// Random seed for [buildDemoEntries], picked so that over the insights'
/// 30-day window every activity that lifts the mood also shows as lifting
/// it, on any weekday the screenshots are taken (test/demo_test.dart).
const kDemoSeed = 214;

/// The demo check-ins for the 70 days before [now] plus one today.
List<MoodEntry> buildDemoEntries({
  required DateTime now,
  required bool tr,
  required String yogaId,
  int seed = kDemoSeed,
}) {
  final random = Random(seed);
  final today = Dates.today(now);
  String t(String en, String trText) => tr ? trText : en;

  // How much each activity tends to move the mood (the demo's "truth").
  final effects = <String, double>{
    'sleep': 0.7,
    'exercise': 0.6,
    'nature': 0.6,
    'friends': 0.7,
    'family': 0.3,
    'love': 0.4,
    'work': -0.4,
    'reading': 0.3,
    'rest': 0.2,
    'food': 0.2,
    'music': 0.3,
    'creative': 0.4,
    'selfcare': 0.3,
    'unwell': -1.4,
    yogaId: 0.5,
  };
  final notes = tr
      ? const [
          'Sabah yürüyüşü harikaydı, güneş açtı ☀️',
          'Yoğun bir gün ama akşam kitap okuyabildim.',
          'Arkadaşlarla uzun bir kahvaltı 🥐',
          'Toplantılar beni yordu, erken yatacağım.',
          'Parkta biraz oturdum, iyi geldi.',
          'Annemi aradım, uzun uzun konuştuk.',
          'Biraz başım ağrıyor, dinleniyorum.',
          'Yeni bir tarif denedim, çok güzel oldu!',
          'Yogadan sonra kafam berraklaştı 🧘',
          'Bugün kendime zaman ayırdım.',
        ]
      : const [
          'Morning walk in the sun, felt great ☀️',
          'Busy day, but I got to read in the evening.',
          'Long brunch with friends 🥐',
          'Meetings drained me, early night.',
          'Sat in the park for a while, it helped.',
          'Called mom, we talked for ages.',
          'A bit of a headache, taking it easy.',
          'Tried a new recipe and it turned out great!',
          'Clear head after yoga 🧘',
          'Took some time for myself today.',
        ];

  final entries = <MoodEntry>[];
  var noteIndex = 0;
  for (var back = 70; back >= 1; back--) {
    final day = Dates.addDays(today, -back);
    // An unbroken streak for the last 25 days; a few gaps before that.
    if (back > 25 && random.nextDouble() < 0.1) continue;
    final weekend = day.weekday >= DateTime.saturday;
    final count = random.nextDouble() < 0.3 ? 2 : 1;
    for (var k = 0; k < count; k++) {
      final tags = <String>{};
      void maybe(String id, double p) {
        if (random.nextDouble() < p) tags.add(id);
      }

      maybe('sleep', 0.45);
      maybe('work', weekend ? 0.1 : 0.75);
      maybe('nature', weekend ? 0.5 : 0.12);
      maybe('exercise', 0.35);
      maybe('friends', weekend ? 0.45 : 0.15);
      maybe('family', 0.25);
      maybe('reading', 0.25);
      maybe('music', 0.2);
      maybe('food', 0.2);
      maybe('rest', weekend ? 0.4 : 0.15);
      maybe('love', 0.15);
      maybe('creative', 0.12);
      maybe(yogaId, 0.18);
      maybe('selfcare', 0.1);
      maybe('unwell', 0.07);
      final wave = 0.35 * sin(back / 9);
      final value =
          2.7 +
          (weekend ? 0.3 : 0) +
          wave +
          tags.fold<double>(0, (s, id) => s + (effects[id] ?? 0)) * 0.7 +
          (random.nextDouble() - 0.5) * 1.8;
      final hour = k == 0 && count == 2
          ? 9 + random.nextInt(3)
          : 19 + random.nextInt(3);
      final at = DateTime(
        day.year,
        day.month,
        day.day,
        hour,
        random.nextInt(60),
      );
      final withNote = random.nextDouble() < 0.28;
      entries.add(
        MoodEntry(
          id: 'demo-$back-$k',
          at: at,
          mood: value.round().clamp(1, 5),
          tags: tags.toList(),
          note: withNote ? notes[noteIndex++ % notes.length] : '',
        ),
      );
    }
  }

  // Today: a good morning, ~50 minutes ago (never in the future).
  var at = now.subtract(const Duration(minutes: 50));
  if (!Dates.isSameDay(at, now)) at = now;
  entries.add(
    MoodEntry(
      id: 'demo-today',
      at: at,
      mood: Mood.good.value,
      tags: const ['sleep', 'exercise', 'music'],
      note: t(
        'Slept well and went for a run before work 🏃',
        'İyi uyudum, işten önce koşuya çıktım 🏃',
      ),
    ),
  );
  return entries;
}
