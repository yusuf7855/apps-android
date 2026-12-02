import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sembast/sembast.dart';
import 'package:uuid/uuid.dart';

import '../data/models.dart';

class MoodRepository {
  MoodRepository(LocalDb db)
    : entries = DocStore<MoodEntry>(
        db,
        storeEntries,
        fromMap: MoodEntry.fromMap,
        toMap: (e) => e.toMap(),
      ),
      tags = DocStore<MoodTag>(
        db,
        storeTags,
        fromMap: MoodTag.fromMap,
        toMap: (t) => t.toMap(),
      ),
      profile = DocStore<MoodProfile>(
        db,
        storeProfile,
        fromMap: MoodProfile.fromMap,
        toMap: (p) => p.toMap(),
      );

  /// Document stores; all of them are in the encrypted backup.
  static const storeEntries = 'entries';
  static const storeTags = 'tags';
  static const storeProfile = 'profile';
  static const _me = 'me';

  final DocStore<MoodEntry> entries;
  final DocStore<MoodTag> tags;
  final DocStore<MoodProfile> profile;

  /// Newest first.
  Stream<List<MoodEntry>> watchEntries() =>
      entries.watchAll(finder: Finder(sortOrders: [SortOrder('at', false)]));

  /// Custom tags, oldest first.
  Stream<List<MoodTag>> watchCustomTags() =>
      tags.watchAll(finder: Finder(sortOrders: [SortOrder('createdAt')]));

  Stream<MoodProfile> watchProfile() =>
      profile.watch(_me).map((p) => p ?? const MoodProfile());

  Future<MoodEntry> add(
    int mood, {
    DateTime? at,
    List<String> tags = const [],
    String note = '',
  }) async {
    final entry = MoodEntry(
      id: const Uuid().v4(),
      at: at ?? DateTime.now(),
      mood: mood,
      tags: tags,
      note: note,
    );
    await entries.put(entry.id, entry);
    return entry;
  }

  Future<void> save(MoodEntry entry) => entries.put(entry.id, entry);

  Future<void> remove(String id) => entries.delete(id);

  Future<MoodTag> addTag(String emoji, String name) async {
    final tag = MoodTag(
      id: '$kCustomTagPrefix${const Uuid().v4()}',
      emoji: emoji,
      name: name.trim(),
      createdAt: DateTime.now(),
    );
    await tags.put(tag.id, tag);
    return tag;
  }

  Future<void> saveTag(MoodTag tag) => tags.put(tag.id, tag);

  /// Removes a custom tag; entries keep their other tags.
  Future<void> removeTag(String id) => tags.delete(id);

  Future<void> saveProfile(MoodProfile p) => profile.put(_me, p);
}

final moodRepositoryProvider = Provider<MoodRepository>(
  (ref) => MoodRepository(ref.watch(localDbProvider)),
);

/// Every check-in, newest first.
final entriesProvider = StreamProvider<List<MoodEntry>>(
  (ref) => ref.watch(moodRepositoryProvider).watchEntries(),
);

final allEntriesProvider = Provider<List<MoodEntry>>(
  (ref) => ref.watch(entriesProvider).value ?? const <MoodEntry>[],
);

/// Check-ins grouped by calendar day (day key → day).
final daysProvider = Provider<Map<String, DayMood>>(
  (ref) => groupByDay(ref.watch(allEntriesProvider)),
);

final todayEntriesProvider = Provider<List<MoodEntry>>((ref) {
  final key = Dates.dayKey(ref.watch(todayProvider));
  return [
    for (final e in ref.watch(allEntriesProvider))
      if (e.dayKey == key) e,
  ];
});

final streakProvider = Provider<int>(
  (ref) =>
      checkInStreak(ref.watch(allEntriesProvider), ref.watch(todayProvider)),
);

final longestStreakProvider = Provider<int>(
  (ref) => longestStreak(ref.watch(allEntriesProvider)),
);

final profileProvider = StreamProvider<MoodProfile>(
  (ref) => ref.watch(moodRepositoryProvider).watchProfile(),
);

/// Current profile (defaults until loaded).
final currentProfileProvider = Provider<MoodProfile>(
  (ref) => ref.watch(profileProvider).value ?? const MoodProfile(),
);

final customTagsProvider = StreamProvider<List<MoodTag>>(
  (ref) => ref.watch(moodRepositoryProvider).watchCustomTags(),
);

/// Built-in tags followed by the user's own, including hidden ones.
final allTagsProvider = Provider<List<MoodTag>>(
  (ref) => [...kBuiltInTags, ...?ref.watch(customTagsProvider).value],
);

final tagsByIdProvider = Provider<Map<String, MoodTag>>(
  (ref) => {for (final t in ref.watch(allTagsProvider)) t.id: t},
);

/// Tags offered when checking in (hidden built-ins left out).
final visibleTagsProvider = Provider<List<MoodTag>>((ref) {
  final hidden = ref.watch(currentProfileProvider).hiddenTags.toSet();
  return [
    for (final t in ref.watch(allTagsProvider))
      if (!hidden.contains(t.id)) t,
  ];
});

/// Custom tags without premium (remote config `mood.freeTags`).
final freeTagsProvider = Provider<int>(
  (ref) => ref
      .watch(remoteConfigProvider)
      .value<num>('mood.freeTags', kDefaultFreeTags)
      .toInt(),
);

/// Months shown in color without premium, this one included (remote
/// config `mood.freeHistoryMonths`).
final freeHistoryMonthsProvider = Provider<int>(
  (ref) => ref
      .watch(remoteConfigProvider)
      .value<num>('mood.freeHistoryMonths', kDefaultFreeHistoryMonths)
      .toInt()
      .clamp(1, 120),
);

final canAddCustomTagProvider = Provider<bool>((ref) {
  if (ref.watch(premiumUnlockedProvider)) return true;
  final custom = ref.watch(customTagsProvider).value ?? const <MoodTag>[];
  return custom.length < ref.watch(freeTagsProvider);
});

/// Whether a month's calendar / year-in-pixels colors are visible.
final monthUnlockedProvider = Provider.family<bool, DateTime>(
  (ref, month) => isMonthUnlocked(
    month,
    ref.watch(todayProvider),
    freeMonths: ref.watch(freeHistoryMonthsProvider),
    premium: ref.watch(premiumUnlockedProvider),
  ),
);
