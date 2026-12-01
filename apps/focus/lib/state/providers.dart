import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast.dart';
import 'package:uuid/uuid.dart';

import '../data/models.dart';
import '../data/timer.dart';

class FocusRepository {
  FocusRepository(LocalDb db)
    : sessions = DocStore<FocusSession>(
        db,
        storeSessions,
        fromMap: FocusSession.fromMap,
        toMap: (s) => s.toMap(),
      ),
      labels = DocStore<FocusLabel>(
        db,
        storeLabels,
        fromMap: FocusLabel.fromMap,
        toMap: (l) => l.toMap(),
      ),
      profile = DocStore<FocusProfile>(
        db,
        storeProfile,
        fromMap: FocusProfile.fromMap,
        toMap: (p) => p.toMap(),
      );

  /// Document stores; all of them are in the encrypted backup. The running
  /// timer is device state (KvStore) and stays out of backups.
  static const storeSessions = 'sessions';
  static const storeLabels = 'labels';
  static const storeProfile = 'profile';
  static const _me = 'me';

  final DocStore<FocusSession> sessions;
  final DocStore<FocusLabel> labels;
  final DocStore<FocusProfile> profile;

  /// Newest first.
  Stream<List<FocusSession>> watchSessions() => sessions.watchAll(
    finder: Finder(sortOrders: [SortOrder('start', false)]),
  );

  /// Custom labels, oldest first.
  Stream<List<FocusLabel>> watchLabels() =>
      labels.watchAll(finder: Finder(sortOrders: [SortOrder('createdAt')]));

  Stream<FocusProfile> watchProfile() =>
      profile.watch(_me).map((p) => p ?? const FocusProfile());

  Future<void> save(FocusSession session) =>
      sessions.put(session.id, session);

  Future<void> remove(String id) => sessions.delete(id);

  Future<FocusLabel> addLabel(String emoji, String name, {DateTime? at}) async {
    final label = FocusLabel(
      id: '$kCustomLabelPrefix${const Uuid().v4()}',
      emoji: emoji,
      name: name.trim(),
      createdAt: at ?? DateTime.now(),
    );
    await labels.put(label.id, label);
    return label;
  }

  Future<void> saveLabel(FocusLabel label) => labels.put(label.id, label);

  /// Removes a custom label; its sessions keep their time (as "no label").
  Future<void> removeLabel(String id) => labels.delete(id);

  Future<void> saveProfile(FocusProfile p) => profile.put(_me, p);
}

final focusRepositoryProvider = Provider<FocusRepository>(
  (ref) => FocusRepository(ref.watch(localDbProvider)),
);

/// The time source for the timer (tests move it forward).
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

// ---------------------------------------------------------------------------
// Sessions

final sessionsStreamProvider = StreamProvider<List<FocusSession>>(
  (ref) => ref.watch(focusRepositoryProvider).watchSessions(),
);

/// Every logged session, newest first.
final allSessionsProvider = Provider<List<FocusSession>>(
  (ref) => ref.watch(sessionsStreamProvider).value ?? const <FocusSession>[],
);

/// Sessions grouped by the day they started.
final daysProvider = Provider<Map<String, FocusDay>>(
  (ref) => groupByDay(ref.watch(allSessionsProvider)),
);

/// Today's sessions (null before the first one).
final todayFocusProvider = Provider<FocusDay?>(
  (ref) => ref.watch(daysProvider)[Dates.dayKey(ref.watch(todayProvider))],
);

final goalStreakProvider = Provider<int>(
  (ref) => goalStreak(
    ref.watch(daysProvider),
    ref.watch(todayProvider),
    ref.watch(profileProvider).dailyGoal,
  ),
);

// ---------------------------------------------------------------------------
// Profile and premium knobs

final profileStreamProvider = StreamProvider<FocusProfile>(
  (ref) => ref.watch(focusRepositoryProvider).watchProfile(),
);

/// Current profile (defaults until loaded).
final profileProvider = Provider<FocusProfile>(
  (ref) => ref.watch(profileStreamProvider).value ?? const FocusProfile(),
);

/// Custom durations need premium; without it the classic 25/5/15 apply.
final customDurationsProvider = Provider<bool>(
  (ref) => ref.watch(premiumUnlockedProvider),
);

final timerSettingsProvider = Provider<TimerSettings>(
  (ref) => TimerSettings.of(
    ref.watch(profileProvider),
    customDurations: ref.watch(customDurationsProvider),
  ),
);

/// Stats days without premium (remote config `focus.freeHistoryDays`).
final freeHistoryDaysProvider = Provider<int>(
  (ref) => ref
      .watch(remoteConfigProvider)
      .value<num>('focus.freeHistoryDays', kDefaultFreeHistoryDays)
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

/// Whether "best hours" is open (premium, or remote config
/// `focus.freeBestHours`).
final bestHoursUnlockedProvider = Provider<bool>(
  (ref) =>
      ref.watch(premiumUnlockedProvider) ||
      ref
          .watch(remoteConfigProvider)
          .value<bool>('focus.freeBestHours', kDefaultFreeBestHours),
);

// ---------------------------------------------------------------------------
// Labels

final customLabelsStreamProvider = StreamProvider<List<FocusLabel>>(
  (ref) => ref.watch(focusRepositoryProvider).watchLabels(),
);

final customLabelsProvider = Provider<List<FocusLabel>>(
  (ref) => ref.watch(customLabelsStreamProvider).value ?? const [],
);

/// Built-in labels followed by the user's own.
final allLabelsProvider = Provider<List<FocusLabel>>(
  (ref) => [...kBuiltInLabels, ...ref.watch(customLabelsProvider)],
);

final labelsByIdProvider = Provider<Map<String, FocusLabel>>(
  (ref) => {for (final l in ref.watch(allLabelsProvider)) l.id: l},
);

/// Custom labels without premium (remote config `focus.freeCustomLabels`).
final freeCustomLabelsProvider = Provider<int>(
  (ref) => ref
      .watch(remoteConfigProvider)
      .value<num>('focus.freeCustomLabels', kDefaultFreeCustomLabels)
      .toInt()
      .clamp(0, 100),
);

final canAddCustomLabelProvider = Provider<bool>(
  (ref) =>
      ref.watch(premiumUnlockedProvider) ||
      ref.watch(customLabelsProvider).length <
          ref.watch(freeCustomLabelsProvider),
);

// ---------------------------------------------------------------------------
// Timer

/// What a timer step did: the phases that ended (oldest first), the
/// sessions it logged and whether the daily goal was just reached.
/// Published on [timerEventsProvider] for the UI (toasts, confetti, ads).
class TimerUpdate {
  TimerUpdate({
    required this.state,
    this.ended = const [],
    this.logged = const [],
    this.goalReached = false,
    this.doneToday = 0,
  });

  final TimerState state;
  final List<PhaseEnd> ended;
  final List<FocusSession> logged;
  final bool goalReached;

  /// Completed sessions today after this step.
  final int doneToday;

  bool get isEmpty => ended.isEmpty;

  /// A break began right now after a focus session ran its full length: a
  /// natural break for an interstitial.
  bool get breakStartedLive =>
      state.isRunning &&
      state.phase.isBreak &&
      ended.any((e) => e.live && e.phase == Phase.focus && e.completed);
}

/// The running timer (persisted in KvStore, so it is there synchronously
/// on launch). Every action computes the next state with the pure engine in
/// `data/timer.dart`, saves it and logs the focus sessions that ended.
class TimerNotifier extends Notifier<TimerState> {
  static const kvKey = 'focus_timer';

  @override
  TimerState build() =>
      TimerState.fromMap(ref.read(kvStoreProvider).getMap(kvKey));

  DateTime get _now => ref.read(clockProvider)();

  TimerSettings get _settings => ref.read(timerSettingsProvider);

  void _set(TimerState next) {
    if (next == state) return;
    state = next;
    unawaited(ref.read(kvStoreProvider).set(kvKey, next.toMap()));
  }

  void _track(String name, Map<String, Object?> props) =>
      unawaited(ref.read(analyticsProvider).log(name, props));

  /// Starts the phase shown (focus or a break).
  Future<TimerUpdate> start() async {
    // Catch up first, in case the clock moved on since the last tick.
    final caught = await sync();
    if (!caught.isEmpty) return caught;
    final before = state;
    _set(startPhase(state, _settings, _now));
    _trackStarted(before);
    ref.read(awayProvider.notifier).clear();
    return TimerUpdate(state: state);
  }

  void pause() {
    if (state.isDue(_now)) {
      unawaited(sync());
      return;
    }
    _set(pausePhase(state, _now));
  }

  void resume() => _set(resumePhase(state, _now));

  Future<TimerUpdate> skip() => _apply(skipPhase(state, _settings, _now));

  Future<TimerUpdate> stop() => _apply(stopPhase(state, _settings, _now));

  /// Completes whatever has run out (call on every tick and on resume).
  Future<TimerUpdate> sync() async {
    if (!state.isDue(_now)) return TimerUpdate(state: state);
    return _apply(advance(state, _settings, _now));
  }

  /// The label for this and the next focus sessions.
  void setLabel(String? id) => _set(state.copyWith(labelId: () => id));

  /// Picks the phase to start next (idle only).
  void selectPhase(Phase phase) {
    if (state.isIdle) _set(state.idle(phase));
  }

  void _trackStarted(TimerState before) {
    final s = state;
    if (s.isRunning &&
        s.phase == Phase.focus &&
        (before.startedAt != s.startedAt || before.phase != s.phase)) {
      _track('focus_started', {'minutes': s.planned.inMinutes});
    }
  }

  Future<TimerUpdate> _apply(TimerStep step) async {
    final before = state;
    _set(step.state);
    _trackStarted(before);
    if (step.ended.isEmpty) return TimerUpdate(state: state);

    final repo = ref.read(focusRepositoryProvider);
    final goal = ref.read(profileProvider).dailyGoal;
    final today = Dates.dayKey(_now);
    final logged = <FocusSession>[];
    for (final e in step.ended) {
      final session = e.toSession(const Uuid().v4());
      if (session != null) logged.add(session);
      if (e.phase == Phase.focus && e.completed) {
        _track('focus_completed', {
          'minutes': e.focused.inMinutes,
          'has_label': e.labelId != null,
        });
      }
    }
    // Goal check against what was there before these sessions.
    final ids = {for (final s in logged) s.id};
    final existing = [
      for (final s in ref.read(allSessionsProvider))
        if (!ids.contains(s.id)) s,
    ];
    int doneOn(String day, Iterable<FocusSession> list) =>
        list.where((s) => s.completed && s.dayKey == day).length;
    var goalReached = false;
    for (final day in {for (final s in logged) s.dayKey}) {
      final was = doneOn(day, existing);
      final now = was + doneOn(day, logged);
      if (was < goal && now >= goal) goalReached = true;
    }
    for (final s in logged) {
      await repo.save(s);
    }
    if (goalReached) _track('goal_reached', {'goal': goal});

    final update = TimerUpdate(
      state: state,
      ended: step.ended,
      logged: logged,
      goalReached: goalReached,
      doneToday: doneOn(today, [...existing, ...logged]),
    );
    final away = [
      for (final e in step.ended)
        if (!e.live) e,
    ];
    if (away.isNotEmpty) ref.read(awayProvider.notifier).add(away);
    ref.read(timerEventsProvider.notifier).publish(update);
    return update;
  }
}

final timerProvider = NotifierProvider<TimerNotifier, TimerState>(
  TimerNotifier.new,
);

/// The latest timer step that ended something (for toasts, confetti, ads).
final timerEventsProvider = NotifierProvider<TimerEvents, TimerUpdate?>(
  TimerEvents.new,
);

class TimerEvents extends Notifier<TimerUpdate?> {
  @override
  TimerUpdate? build() => null;

  void publish(TimerUpdate update) => state = update;
}

/// Phases that ended while the app was closed or in the background, shown
/// on the timer screen until dismissed.
final awayProvider = NotifierProvider<AwayNotifier, List<PhaseEnd>>(
  AwayNotifier.new,
);

class AwayNotifier extends Notifier<List<PhaseEnd>> {
  @override
  List<PhaseEnd> build() => const [];

  void add(List<PhaseEnd> ends) => state = [...state, ...ends];

  void clear() {
    if (state.isNotEmpty) state = const [];
  }
}

/// Completes phases as they run out: every second while the app is in the
/// foreground and right away when it comes back. Waits for the profile and
/// the sessions to load, so the catch-up after a launch uses the right
/// settings and goal.
final timerTickerProvider = Provider<void>((ref) {
  final timer = ref.read(timerProvider.notifier);
  var ready = false;
  void check() {
    if (ready) unawaited(timer.sync());
  }

  void maybeReady() {
    if (ready) return;
    if (ref.read(profileStreamProvider).hasValue &&
        ref.read(sessionsStreamProvider).hasValue) {
      ready = true;
      check();
    }
  }

  ref.listen(profileStreamProvider, (_, _) => maybeReady());
  ref.listen(sessionsStreamProvider, (_, _) => maybeReady());
  final ticker = Timer.periodic(const Duration(seconds: 1), (_) {
    final life = WidgetsBinding.instance.lifecycleState;
    if (life != null && life != AppLifecycleState.resumed) return;
    final s = ref.read(timerProvider);
    if (s.isDue(ref.read(clockProvider)())) check();
  });
  final lifecycle = AppLifecycleListener(onResume: check);
  ref.onDispose(() {
    ticker.cancel();
    lifecycle.dispose();
  });
  maybeReady();
});
