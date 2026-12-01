import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sembast/sembast.dart';
import 'package:uuid/uuid.dart';

import '../data/models.dart';

class FastingRepository {
  FastingRepository(LocalDb db)
    : fasts = DocStore<Fast>(
        db,
        storeFasts,
        fromMap: Fast.fromMap,
        toMap: (f) => f.toMap(),
      ),
      profile = DocStore<FastingProfile>(
        db,
        storeProfile,
        fromMap: FastingProfile.fromMap,
        toMap: (p) => p.toMap(),
      );

  static const storeFasts = 'fasts';
  static const storeProfile = 'profile';
  static const _me = 'me';

  final DocStore<Fast> fasts;
  final DocStore<FastingProfile> profile;

  /// Newest first.
  Stream<List<Fast>> watchFasts() =>
      fasts.watchAll(finder: Finder(sortOrders: [SortOrder('start', false)]));

  Stream<FastingProfile> watchProfile() =>
      profile.watch(_me).map((p) => p ?? const FastingProfile());

  Future<Fast> start(FastingPlan plan, {DateTime? at}) async {
    final fast = Fast(
      id: const Uuid().v4(),
      start: at ?? DateTime.now(),
      targetMinutes: plan.fastHours * 60,
      plan: plan.id,
    );
    await fasts.put(fast.id, fast);
    return fast;
  }

  Future<Fast> end(Fast fast, {DateTime? at}) async {
    final ended = fast.withEnd(at ?? DateTime.now());
    await fasts.put(ended.id, ended);
    return ended;
  }

  /// Saves an edited fast in place (start/end); the day key follows.
  Future<void> save(Fast fast) => fasts.put(fast.id, fast);

  Future<void> remove(String id) => fasts.delete(id);

  Future<void> saveProfile(FastingProfile p) => profile.put(_me, p);
}

final fastingRepositoryProvider = Provider<FastingRepository>(
  (ref) => FastingRepository(ref.watch(localDbProvider)),
);

/// All fasts, newest start first.
final fastsProvider = StreamProvider<List<Fast>>(
  (ref) => ref.watch(fastingRepositoryProvider).watchFasts(),
);

final profileProvider = StreamProvider<FastingProfile>(
  (ref) => ref.watch(fastingRepositoryProvider).watchProfile(),
);

/// Current profile (defaults until loaded).
final currentProfileProvider = Provider<FastingProfile>(
  (ref) => ref.watch(profileProvider).value ?? const FastingProfile(),
);

final runningFastProvider = Provider<Fast?>(
  (ref) => (ref.watch(fastsProvider).value ?? const <Fast>[])
      .where((f) => f.isRunning)
      .firstOrNull,
);

/// Finished fasts, most recently ended first.
final pastFastsProvider = Provider<List<Fast>>((ref) {
  final list = [
    for (final f in ref.watch(fastsProvider).value ?? const <Fast>[])
      if (!f.isRunning) f,
  ]..sort((a, b) => b.end!.compareTo(a.end!));
  return list;
});

final lastFastProvider = Provider<Fast?>(
  (ref) => ref.watch(pastFastsProvider).firstOrNull,
);

/// Plan ids available without premium (remote config `fasting.freePlans`).
final freePlansProvider = Provider<Set<String>>((ref) {
  final raw = ref
      .watch(remoteConfigProvider)
      .value<List<Object?>>('fasting.freePlans', kDefaultFreePlans);
  return {for (final id in raw) '$id'};
});

final planUnlockedProvider = Provider.family<bool, String>(
  (ref, id) =>
      ref.watch(premiumUnlockedProvider) ||
      ref.watch(freePlansProvider).contains(id),
);

/// The plan new fasts use. A premium plan picked earlier falls back to the
/// default while premium is inactive (and comes back when it returns).
final activePlanProvider = Provider<FastingPlan>((ref) {
  final plan = ref.watch(currentProfileProvider).plan;
  if (ref.watch(planUnlockedProvider(plan.id))) return plan;
  return planFor(kDefaultPlanId);
});

final streakProvider = Provider<int>(
  (ref) => fastingStreak(
    ref.watch(fastsProvider).value ?? const <Fast>[],
    ref.watch(todayProvider),
  ),
);
