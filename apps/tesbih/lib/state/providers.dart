import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast.dart';
import 'package:uuid/uuid.dart';

import '../data/counter.dart';
import '../data/days.dart';
import '../data/dhikr.dart';
import '../data/palettes.dart';
import '../data/profile.dart';
import '../data/ramadan.dart';

class TesbihRepository {
  TesbihRepository(this._db)
    : days = DocStore<DayTotal>(
        _db,
        storeDays,
        fromMap: DayTotal.fromMap,
        toMap: (d) => d.toMap(),
      ),
      custom = DocStore<Dhikr>(
        _db,
        storeDhikr,
        fromMap: Dhikr.fromMap,
        toMap: (d) => d.toMap(),
      ),
      profile = DocStore<TesbihProfile>(
        _db,
        storeProfile,
        fromMap: TesbihProfile.fromMap,
        toMap: (p) => p.toMap(),
      );

  /// Document stores; all of them are in the encrypted backup. The counter
  /// itself (where each dhikr stands right now) is device state in the
  /// KvStore.
  static const storeDays = 'days';
  static const storeDhikr = 'dhikr';
  static const storeProfile = 'profile';
  static const _me = 'me';

  final LocalDb _db;

  /// One document per calendar day (id = day key).
  final DocStore<DayTotal> days;

  /// The user's own dhikr (presets live in code).
  final DocStore<Dhikr> custom;
  final DocStore<TesbihProfile> profile;

  /// Day key → day.
  Stream<Map<String, DayTotal>> watchDays() =>
      days.watchAll().map((list) => {for (final d in list) d.key: d});

  /// Custom dhikr, oldest first.
  Stream<List<Dhikr>> watchCustom() =>
      custom.watchAll(finder: Finder(sortOrders: [SortOrder('createdAt')]));

  Stream<TesbihProfile> watchProfile() =>
      profile.watch(_me).map((p) => p ?? const TesbihProfile());

  Future<TesbihProfile> readProfile() async =>
      await profile.get(_me) ?? const TesbihProfile();

  Future<void> saveProfile(TesbihProfile p) => profile.put(_me, p);

  /// Adds counts per day and dhikr (undos are negative) in one
  /// transaction; a day that ends up empty is removed.
  Future<void> addCounts(DayDeltas deltas) async {
    if (deltas.isEmpty) return;
    await _db.database.transaction((txn) async {
      for (final MapEntry(key: key, value: delta) in deltas.entries) {
        final record = days.store.record(key);
        final map = await record.get(txn);
        final current = map == null
            ? DayTotal(Dates.parseDayKey(key), const {})
            : DayTotal.fromMap(key, map);
        final next = current.plus(delta);
        if (next.isEmpty) {
          await record.delete(txn);
        } else {
          await record.put(txn, next.toMap());
        }
      }
    });
  }

  Future<Dhikr> addCustom({
    required String name,
    String? arabic,
    int target = 33,
    DateTime? at,
  }) async {
    final trimmed = arabic?.trim() ?? '';
    final dhikr = Dhikr(
      id: '$kCustomDhikrPrefix${const Uuid().v4()}',
      name: clip(name.trim(), kMaxDhikrNameLength),
      arabic: trimmed.isEmpty ? null : clip(trimmed, kMaxArabicLength),
      target: sanitizeTarget(target),
      createdAt: at ?? DateTime.now(),
    );
    await custom.put(dhikr.id, dhikr);
    return dhikr;
  }

  Future<void> saveCustom(Dhikr dhikr) => custom.put(dhikr.id, dhikr);

  /// Removes a custom dhikr; its counts stay in the days (as "other").
  Future<void> removeCustom(String id) => custom.delete(id);
}

final tesbihRepositoryProvider = Provider<TesbihRepository>(
  (ref) => TesbihRepository(ref.watch(localDbProvider)),
);

/// The time source for taps (tests move it across midnight).
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

// ---------------------------------------------------------------------------
// Writing counts

/// How long taps are collected before they are written.
const kFlushDelay = Duration(milliseconds: 250);

/// Batches the counter's writes so that fast tapping never waits on the
/// database: the counter states and the taps per day are written at most
/// [delay] after a tap, and right away when the app leaves the foreground
/// ([flushOnPauseProvider]). Writes run one after another, in order; the
/// counter state goes first, so a kill in between can cost the stats a
/// few taps but never the count on screen.
class TallyWriter {
  TallyWriter({
    required this.kv,
    required this.repo,
    required this.clock,
    this.delay = kFlushDelay,
  });

  final KvStore kv;
  final TesbihRepository repo;
  final DateTime Function() clock;
  final Duration delay;

  final _states = <String, Map<String, Object?>>{};
  final DayDeltas _deltas = {};
  Timer? _timer;
  Future<void> _last = Future<void>.value();

  bool get hasPending => _states.isNotEmpty || _deltas.isNotEmpty;

  /// Saves a counter state (KvStore key → map) with the next write.
  void saveState(String key, Map<String, Object?> value) {
    _states[key] = value;
    _schedule();
  }

  /// Adds [delta] taps of [dhikrId] to the day it is now.
  void count(String dhikrId, int delta) {
    final day = _deltas.putIfAbsent(Dates.dayKey(clock()), () => {});
    day[dhikrId] = (day[dhikrId] ?? 0) + delta;
    _schedule();
  }

  void _schedule() => _timer ??= Timer(delay, flush);

  /// Writes everything pending now. Completes when this and every earlier
  /// write is done.
  Future<void> flush() {
    _timer?.cancel();
    _timer = null;
    if (!hasPending) return _last;
    final states = {..._states};
    final deltas = <String, Map<String, int>>{
      for (final MapEntry(key: day, value: counts) in _deltas.entries)
        if (counts.values.any((v) => v != 0))
          day: {
            for (final e in counts.entries)
              if (e.value != 0) e.key: e.value,
          },
    };
    _states.clear();
    _deltas.clear();
    final previous = _last;
    return _last = () async {
      try {
        await previous;
      } on Object {
        // An earlier write failed; this one still tries.
      }
      for (final e in states.entries) {
        await kv.set(e.key, e.value);
      }
      await repo.addCounts(deltas);
    }();
  }
}

final tallyWriterProvider = Provider<TallyWriter>((ref) {
  final writer = TallyWriter(
    kv: ref.watch(kvStoreProvider),
    repo: ref.watch(tesbihRepositoryProvider),
    clock: ref.watch(clockProvider),
  );
  ref.onDispose(() => unawaited(writer.flush()));
  return writer;
});

/// Writes pending counts the moment the app leaves the foreground: the
/// system may kill it there without another word.
final flushOnPauseProvider = Provider<void>((ref) {
  final writer = ref.watch(tallyWriterProvider);
  void flush() => unawaited(writer.flush());
  final listener = AppLifecycleListener(
    onInactive: flush,
    onHide: flush,
    onPause: flush,
    onDetach: flush,
  );
  ref.onDispose(listener.dispose);
});

void _track(Ref ref, String name, [Map<String, Object?> props = const {}]) =>
    unawaited(ref.read(analyticsProvider).log(name, props));

// ---------------------------------------------------------------------------
// The counter

/// The counter (KvStore, so it is there synchronously on launch). Taps
/// change the state in memory at once; [TallyWriter] saves it and the day
/// totals moments later.
class CounterNotifier extends Notifier<CounterState> {
  static const kvKey = 'tesbih_counter';

  @override
  CounterState build() =>
      CounterState.fromMap(ref.read(kvStoreProvider).getMap(kvKey));

  TallyWriter get _writer => ref.read(tallyWriterProvider);

  void _set(CounterState next) {
    if (next == state) return;
    state = next;
    _writer.saveState(kvKey, next.toMap());
  }

  /// Counts one; says whether it finished a round or reached the target.
  TapOutcome tap() {
    final id = state.activeId;
    final target = ref.read(targetProvider(id));
    _set(state.tapped());
    _writer.count(id, 1);
    final outcome = outcomeOf(state.count, target);
    if (outcome != TapOutcome.counted) {
      // Aggregate events only: never the dhikr, never per tap.
      _track(
        ref,
        outcome == TapOutcome.target ? 'target_reached' : 'round_completed',
        {'target': target, 'custom': id.startsWith(kCustomDhikrPrefix)},
      );
    }
    return outcome;
  }

  /// Takes the last tap back (false when there is nothing to undo).
  bool undo() {
    if (state.count == 0) return false;
    final id = state.activeId;
    _set(state.undone());
    _writer.count(id, -1);
    return true;
  }

  /// Back to 0 (what was counted today stays in the stats).
  void reset() {
    if (state.count == 0) return;
    _set(state.reset());
    _track(ref, 'counter_reset');
  }

  void select(String id) {
    if (id == state.activeId) return;
    _set(state.select(id));
    _track(ref, 'dhikr_selected', {
      'custom': id.startsWith(kCustomDhikrPrefix),
    });
  }

  /// A custom dhikr was deleted.
  void forget(String id) => _set(state.forget(id));

  /// Undoes [forget]: [id]'s [count] is back and, if it was being
  /// counted ([active]), so is it.
  void bringBack(String id, {required int count, required bool active}) => _set(
    CounterState(
      activeId: active ? id : state.activeId,
      counts: {...state.counts, if (count > 0) id: count},
    ),
  );
}

final counterProvider = NotifierProvider<CounterNotifier, CounterState>(
  CounterNotifier.new,
);

/// The dhikr being counted (Subhanallah if the chosen one was deleted).
final activeDhikrProvider = Provider<Dhikr>((ref) {
  final id = ref.watch(counterProvider.select((s) => s.activeId));
  return ref.watch(dhikrByIdProvider)[id] ?? kPresets.first;
});

/// The target of a dhikr: the user's choice or its default.
final targetProvider = Provider.family<int, String>((ref, id) {
  final preset = kPresetsById[id];
  if (preset != null) return ref.watch(profileProvider).presetTarget(preset);
  return ref.watch(customByIdProvider)[id]?.target ?? 33;
});

/// Where the active dhikr's count stands.
final progressProvider = Provider<Progress>((ref) {
  final dhikr = ref.watch(activeDhikrProvider);
  return Progress(
    ref.watch(counterProvider.select((s) => s.countOf(dhikr.id))),
    ref.watch(targetProvider(dhikr.id)),
  );
});

// ---------------------------------------------------------------------------
// Guided tesbihat

class GuidedNotifier extends Notifier<GuidedState> {
  static const kvKey = 'tesbih_guided';

  @override
  GuidedState build() =>
      GuidedState.fromMap(ref.read(kvStoreProvider).getMap(kvKey));

  TallyWriter get _writer => ref.read(tallyWriterProvider);

  void _set(GuidedState next) {
    if (next == state) return;
    state = next;
    _writer.saveState(kvKey, next.toMap());
  }

  GuidedOutcome tap() {
    final id = state.dhikrId;
    if (id == null) return GuidedOutcome.ignored;
    if (state.isFresh) _track(ref, 'tesbihat_started');
    final (next, outcome) = state.tapped();
    _set(next);
    _writer.count(id, 1);
    if (outcome == GuidedOutcome.finished) _track(ref, 'tesbihat_completed');
    return outcome;
  }

  bool undo() {
    final id = state.undoneId;
    if (id == null) return false;
    _set(state.undone());
    _writer.count(id, -1);
    return true;
  }

  /// Starts again from the first Subhanallah.
  void restart() => _set(const GuidedState());
}

final guidedProvider = NotifierProvider<GuidedNotifier, GuidedState>(
  GuidedNotifier.new,
);

// ---------------------------------------------------------------------------
// Dhikr

final customStreamProvider = StreamProvider<List<Dhikr>>(
  (ref) => ref.watch(tesbihRepositoryProvider).watchCustom(),
);

final customDhikrProvider = Provider<List<Dhikr>>(
  (ref) => ref.watch(customStreamProvider).value ?? const [],
);

final customByIdProvider = Provider<Map<String, Dhikr>>(
  (ref) => {for (final d in ref.watch(customDhikrProvider)) d.id: d},
);

/// Presets followed by the user's own.
final allDhikrProvider = Provider<List<Dhikr>>(
  (ref) => [...kPresets, ...ref.watch(customDhikrProvider)],
);

final dhikrByIdProvider = Provider<Map<String, Dhikr>>(
  (ref) => {for (final d in ref.watch(allDhikrProvider)) d.id: d},
);

/// Custom dhikr without premium (remote config `tesbih.freeCustomDhikr`).
final freeCustomDhikrProvider = Provider<int>(
  (ref) => ref
      .watch(remoteConfigProvider)
      .value<num>('tesbih.freeCustomDhikr', kDefaultFreeCustomDhikr)
      .toInt()
      .clamp(0, 100),
);

final canAddCustomDhikrProvider = Provider<bool>(
  (ref) => canAddCustomDhikr(
    customCount: ref.watch(customDhikrProvider).length,
    free: ref.watch(freeCustomDhikrProvider),
    premium: ref.watch(premiumUnlockedProvider),
  ),
);

// ---------------------------------------------------------------------------
// Days and stats

final daysStreamProvider = StreamProvider<Map<String, DayTotal>>(
  (ref) => ref.watch(tesbihRepositoryProvider).watchDays(),
);

/// Every day with dhikr (day key → day).
final daysProvider = Provider<Map<String, DayTotal>>(
  (ref) => ref.watch(daysStreamProvider).value ?? const {},
);

/// Today's total, null until the days have loaded (so the first load is
/// never mistaken for reaching the goal).
final todayTotalProvider = Provider<int?>((ref) {
  if (!ref.watch(daysStreamProvider).hasValue) return null;
  final key = Dates.dayKey(ref.watch(todayProvider));
  return ref.watch(daysProvider)[key]?.total ?? 0;
});

/// Bumps each time today's total crosses the daily goal (the counter
/// screens show a quiet banner; never a toast that could catch a tap).
final goalEventsProvider = NotifierProvider<GoalEvents, int>(GoalEvents.new);

class GoalEvents extends Notifier<int> {
  @override
  int build() {
    ref.listen(todayTotalProvider, (previous, next) {
      final goal = ref.read(profileProvider).dailyGoal;
      if (previous == null || next == null) return;
      if (previous < goal && next >= goal) {
        state++;
        _track(ref, 'goal_reached', {'goal': goal});
      }
    });
    return 0;
  }
}

final streakProvider = Provider<int>(
  (ref) => dayStreak(ref.watch(daysProvider), ref.watch(todayProvider)),
);

final bestStreakProvider = Provider<int>(
  (ref) => longestStreak(ref.watch(daysProvider)),
);

final lifetimeProvider = Provider<int>(
  (ref) => lifetimeTotal(ref.watch(daysProvider)),
);

/// History days without premium (remote config `tesbih.freeHistoryDays`).
final freeHistoryDaysProvider = Provider<int>(
  (ref) => ref
      .watch(remoteConfigProvider)
      .value<num>('tesbih.freeHistoryDays', kDefaultFreeHistoryDays)
      .toInt()
      .clamp(1, 365),
);

final rangeUnlockedProvider = Provider.family<bool, StatsRange>(
  (ref, range) => isRangeUnlocked(
    range,
    freeDays: ref.watch(freeHistoryDaysProvider),
    premium: ref.watch(premiumUnlockedProvider),
  ),
);

// ---------------------------------------------------------------------------
// Profile, look, Ramadan

final profileStreamProvider = StreamProvider<TesbihProfile>(
  (ref) => ref.watch(tesbihRepositoryProvider).watchProfile(),
);

/// Current profile (defaults until loaded).
final profileProvider = Provider<TesbihProfile>(
  (ref) => ref.watch(profileStreamProvider).value ?? const TesbihProfile(),
);

final paletteProvider = Provider<TesbihPalette>(
  (ref) => effectivePalette(
    ref.watch(profileProvider).palette,
    premium: ref.watch(premiumUnlockedProvider),
  ),
);

/// The day of Ramadan today is (null outside Ramadan).
final ramadanDayProvider = Provider<int?>(
  (ref) => ramadanDay(ref.watch(todayProvider)),
);
