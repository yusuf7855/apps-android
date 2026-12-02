import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sembast/sembast.dart';
import 'package:uuid/uuid.dart';

import '../data/models.dart';

class SleepRepository {
  SleepRepository(LocalDb db)
    : nights = DocStore<Night>(
        db,
        storeNights,
        fromMap: Night.fromMap,
        toMap: (n) => n.toMap(),
      ),
      profile = DocStore<SleepProfile>(
        db,
        storeProfile,
        fromMap: SleepProfile.fromMap,
        toMap: (p) => p.toMap(),
      );

  /// Document stores; both are in the encrypted backup.
  static const storeNights = 'nights';
  static const storeProfile = 'profile';
  static const _me = 'me';

  final DocStore<Night> nights;
  final DocStore<SleepProfile> profile;

  /// Newest bedtime first.
  Stream<List<Night>> watchNights() =>
      nights.watchAll(finder: Finder(sortOrders: [SortOrder('bed', false)]));

  Stream<SleepProfile> watchProfile() =>
      profile.watch(_me).map((p) => p ?? const SleepProfile());

  /// "Going to bed": an open night from [at] (now).
  Future<Night> goToBed({DateTime? at}) async {
    final night = Night(id: const Uuid().v4(), bedtime: at ?? DateTime.now());
    await nights.put(night.id, night);
    return night;
  }

  /// "Woke up": closes [night] at [at] (now).
  Future<Night> wakeUp(Night night, {DateTime? at}) async {
    final done = night.copyWith(wake: at ?? DateTime.now());
    await nights.put(done.id, done);
    return done;
  }

  Future<void> save(Night night) => nights.put(night.id, night);

  Future<void> remove(String id) => nights.delete(id);

  Future<void> saveProfile(SleepProfile p) => profile.put(_me, p);
}

final sleepRepositoryProvider = Provider<SleepRepository>(
  (ref) => SleepRepository(ref.watch(localDbProvider)),
);

/// Every night, newest bedtime first (an open night included).
final nightsStreamProvider = StreamProvider<List<Night>>(
  (ref) => ref.watch(sleepRepositoryProvider).watchNights(),
);

final allNightsProvider = Provider<List<Night>>(
  (ref) => ref.watch(nightsStreamProvider).value ?? const <Night>[],
);

/// The night in progress ("Going to bed" tapped, not yet "Woke up").
final openNightProvider = Provider<Night?>(
  (ref) => ref.watch(allNightsProvider).where((n) => n.isOpen).firstOrNull,
);

/// Finished nights, most recent wake-up first.
final pastNightsProvider = Provider<List<Night>>((ref) {
  return [
    for (final n in ref.watch(allNightsProvider))
      if (!n.isOpen) n,
  ]..sort((a, b) => b.wake!.compareTo(a.wake!));
});

/// Finished nights grouped by wake-up day.
final daysProvider = Provider<Map<String, SleepDay>>(
  (ref) => groupByDay(ref.watch(pastNightsProvider)),
);

/// Last night: the most recent night that ended today.
final lastNightProvider = Provider<Night?>((ref) {
  final key = Dates.dayKey(ref.watch(todayProvider));
  return ref
      .watch(pastNightsProvider)
      .where((n) => n.dayKey == key)
      .firstOrNull;
});

final profileStreamProvider = StreamProvider<SleepProfile>(
  (ref) => ref.watch(sleepRepositoryProvider).watchProfile(),
);

/// Current profile (defaults until loaded).
final profileProvider = Provider<SleepProfile>(
  (ref) => ref.watch(profileStreamProvider).value ?? const SleepProfile(),
);

/// Defaults for the time wheels: the usual times, or the targets.
final usualTimesProvider = Provider<({int bed, int wake})>((ref) {
  final profile = ref.watch(profileProvider);
  return usualTimes(
    ref.watch(pastNightsProvider),
    fallbackBed: profile.bedtimeMinutes,
    fallbackWake: profile.wakeMinutes,
  );
});

final loggedStreakProvider = Provider<int>(
  (ref) => loggedStreak(ref.watch(daysProvider).keys, ref.watch(todayProvider)),
);

final goalStreakProvider = Provider<int>(
  (ref) => goalStreak(
    ref.watch(daysProvider),
    ref.watch(todayProvider),
    ref.watch(profileProvider).goalMinutes,
  ),
);

/// Insight days without premium (remote config `sleep.freeHistoryDays`).
final freeHistoryDaysProvider = Provider<int>(
  (ref) => ref
      .watch(remoteConfigProvider)
      .value<num>('sleep.freeHistoryDays', kDefaultFreeHistoryDays)
      .toInt()
      .clamp(1, 365),
);

/// Whether "what affects your sleep" is free (remote config
/// `sleep.freeImpacts`).
final impactsUnlockedProvider = Provider<bool>(
  (ref) =>
      ref.watch(premiumUnlockedProvider) ||
      ref
          .watch(remoteConfigProvider)
          .value<bool>('sleep.freeImpacts', kDefaultFreeImpacts),
);

final rangeUnlockedProvider = Provider.family<bool, InsightRange>(
  (ref, range) => isRangeUnlocked(
    range,
    freeDays: ref.watch(freeHistoryDaysProvider),
    premium: ref.watch(premiumUnlockedProvider),
  ),
);
