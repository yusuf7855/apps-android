import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sembast/sembast.dart';
import 'package:uuid/uuid.dart';

import '../data/models.dart';

class WaterRepository {
  WaterRepository(LocalDb db)
    : intakes = DocStore<Intake>(
        db,
        storeIntakes,
        fromMap: Intake.fromMap,
        toMap: (i) => i.toMap(),
      ),
      profile = DocStore<WaterProfile>(
        db,
        storeProfile,
        fromMap: WaterProfile.fromMap,
        toMap: (p) => p.toMap(),
      );

  static const storeIntakes = 'intakes';
  static const storeProfile = 'profile';
  static const _me = 'me';

  final DocStore<Intake> intakes;
  final DocStore<WaterProfile> profile;

  Stream<List<Intake>> watchIntakes() =>
      intakes.watchAll(finder: Finder(sortOrders: [SortOrder('at', false)]));

  Stream<WaterProfile> watchProfile() =>
      profile.watch(_me).map((p) => p ?? const WaterProfile());

  Future<Intake> add(int ml, DrinkType type) async {
    final intake = Intake(
      id: const Uuid().v4(),
      ml: ml,
      at: DateTime.now(),
      type: type,
    );
    await intakes.put(intake.id, intake);
    return intake;
  }

  Future<void> restore(Intake intake) => intakes.put(intake.id, intake);

  /// Saves an edited entry (amount, time) in place; the day key follows
  /// the new time.
  Future<void> update(Intake intake) => intakes.put(intake.id, intake);

  Future<void> remove(String id) => intakes.delete(id);

  Future<void> saveProfile(WaterProfile p) => profile.put(_me, p);
}

final waterRepositoryProvider = Provider<WaterRepository>(
  (ref) => WaterRepository(ref.watch(localDbProvider)),
);

final intakesProvider = StreamProvider<List<Intake>>(
  (ref) => ref.watch(waterRepositoryProvider).watchIntakes(),
);

final profileProvider = StreamProvider<WaterProfile>(
  (ref) => ref.watch(waterRepositoryProvider).watchProfile(),
);

/// Current profile (defaults until loaded).
final currentProfileProvider = Provider<WaterProfile>(
  (ref) => ref.watch(profileProvider).value ?? const WaterProfile(),
);

/// Effective ml per day key.
final dailyTotalsProvider = Provider<Map<String, int>>((ref) {
  final totals = <String, int>{};
  for (final i in ref.watch(intakesProvider).value ?? const <Intake>[]) {
    final key = Dates.dayKey(i.at);
    totals[key] = (totals[key] ?? 0) + i.effectiveMl;
  }
  return totals;
});

final todayIntakesProvider = Provider<List<Intake>>((ref) {
  final today = ref.watch(todayProvider);
  return [
    for (final i in ref.watch(intakesProvider).value ?? const <Intake>[])
      if (Dates.isSameDay(i.at, today)) i,
  ];
});

final todayTotalProvider = Provider<int>((ref) {
  final today = ref.watch(todayProvider);
  return ref.watch(dailyTotalsProvider)[Dates.dayKey(today)] ?? 0;
});

/// Premium drink types can be unlocked for 24 h with a rewarded ad.
final drinksUnlockedProvider = NotifierProvider<DrinksUnlockNotifier, bool>(
  DrinksUnlockNotifier.new,
);

class DrinksUnlockNotifier extends Notifier<bool> {
  static const _key = 'drinks_unlocked_until';

  @override
  bool build() {
    if (ref.watch(premiumUnlockedProvider)) return true;
    final until = ref.watch(kvStoreProvider).getDate(_key);
    if (until == null || until.isBefore(DateTime.now())) return false;
    final timer = Timer(until.difference(DateTime.now()), ref.invalidateSelf);
    ref.onDispose(timer.cancel);
    return true;
  }

  Future<void> unlockForADay() async {
    await ref
        .read(kvStoreProvider)
        .set(_key, DateTime.now().add(const Duration(hours: 24)));
    ref.invalidateSelf();
  }
}
