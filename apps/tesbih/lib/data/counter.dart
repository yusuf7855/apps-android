import 'package:flutter/foundation.dart';

import 'dhikr.dart';

/// Where a count stands against a target: the round it is in and how far
/// along that round. Without a target ([kEndless]) a round is a 33-bead
/// loop. A full round shows as full (33 of 33) until the next tap starts
/// the next one.
@immutable
class Progress {
  const Progress(this.count, this.target);

  final int count;

  /// One round; [kEndless] = no target.
  final int target;

  bool get endless => target <= 0;

  int get roundSize => endless ? kEndlessRound : target;

  /// 1…[roundSize] within the current round (0 before the first tap).
  int get position => count <= 0 ? 0 : (count - 1) % roundSize + 1;

  /// The round the count is in, from 1.
  int get round => count <= 0 ? 1 : (count - 1) ~/ roundSize + 1;

  int get completedRounds => count <= 0 ? 0 : count ~/ roundSize;

  double get fraction => position / roundSize;

  bool get targetReached => !endless && count >= target;

  @override
  bool operator ==(Object other) =>
      other is Progress && other.count == count && other.target == target;

  @override
  int get hashCode => Object.hash(count, target);

  @override
  String toString() => 'Progress($position/$roundSize, round $round)';
}

/// What a tap did: counted, finished a round, or reached the target (the
/// first full round; later rounds are [round]).
enum TapOutcome { counted, round, target }

/// The outcome of the tap that brought the count to [count].
TapOutcome outcomeOf(int count, int target) {
  final size = target > 0 ? target : kEndlessRound;
  if (count <= 0 || count % size != 0) return TapOutcome.counted;
  return target > 0 && count == target ? TapOutcome.target : TapOutcome.round;
}

/// The counter: which dhikr is being counted and every dhikr's count since
/// it was last reset (switching keeps each one where it was). Device state,
/// saved in the KvStore so it is there synchronously on launch.
@immutable
class CounterState {
  const CounterState({this.activeId = kSubhanallah, this.counts = const {}});

  final String activeId;
  final Map<String, int> counts;

  int get count => counts[activeId] ?? 0;

  int countOf(String id) => counts[id] ?? 0;

  CounterState _with(String id, int value) => CounterState(
    activeId: activeId,
    counts: {
      for (final e in counts.entries)
        if (e.key != id) e.key: e.value,
      if (value > 0) id: value,
    },
  );

  CounterState tapped() => _with(activeId, count + 1);

  /// One back (never below 0).
  CounterState undone() => count == 0 ? this : _with(activeId, count - 1);

  CounterState reset() => _with(activeId, 0);

  CounterState select(String id) => CounterState(activeId: id, counts: counts);

  /// Forgets a deleted dhikr; the counter falls back to [fallback] if it
  /// was the active one.
  CounterState forget(String id, {String fallback = kSubhanallah}) =>
      CounterState(
        activeId: activeId == id ? fallback : activeId,
        counts: {
          for (final e in counts.entries)
            if (e.key != id) e.key: e.value,
        },
      );

  Map<String, Object?> toMap() => {'active': activeId, 'counts': counts};

  static CounterState fromMap(Map<String, Object?>? m) {
    if (m == null) return const CounterState();
    final raw = m['counts'];
    return CounterState(
      activeId: m['active'] as String? ?? kSubhanallah,
      counts: {
        if (raw is Map)
          for (final e in raw.entries)
            if (e.value is num && (e.value as num) > 0)
              '${e.key}': (e.value as num).toInt(),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CounterState &&
      other.activeId == activeId &&
      mapEquals(other.counts, counts);

  @override
  int get hashCode => Object.hash(
    activeId,
    Object.hashAllUnordered([
      for (final e in counts.entries) Object.hash(e.key, e.value),
    ]),
  );

  @override
  String toString() => 'CounterState($activeId, $counts)';
}

// ---------------------------------------------------------------------------
// Guided after-prayer tesbihat

/// What a tap in the guided tesbihat did.
enum GuidedOutcome { counted, stepDone, finished, ignored }

/// The after-prayer tesbihat: 33 Subhanallah, 33 Alhamdulillah, 33 Allahu
/// Akbar ([kGuidedSteps]), moving on by itself; then the closing words.
@immutable
class GuidedState {
  const GuidedState({this.step = 0, this.count = 0});

  /// 0…2 while counting, 3 when done.
  final int step;

  /// Taps in the current step.
  final int count;

  bool get done => step >= kGuidedSteps.length;

  /// The dhikr being counted (null when done).
  String? get dhikrId => done ? null : kGuidedSteps[step];

  /// Taps over all steps (0…99).
  int get total => done
      ? kGuidedSteps.length * kGuidedPerStep
      : step * kGuidedPerStep + count;

  bool get isFresh => step == 0 && count == 0;

  (GuidedState, GuidedOutcome) tapped() {
    if (done) return (this, GuidedOutcome.ignored);
    final next = count + 1;
    if (next < kGuidedPerStep) {
      return (GuidedState(step: step, count: next), GuidedOutcome.counted);
    }
    final last = step == kGuidedSteps.length - 1;
    return (
      GuidedState(step: step + 1),
      last ? GuidedOutcome.finished : GuidedOutcome.stepDone,
    );
  }

  /// One back, into the previous step if this one has not started (the
  /// dhikr it takes back is [undoneId]).
  GuidedState undone() {
    if (isFresh) return this;
    if (count > 0) return GuidedState(step: step, count: count - 1);
    return GuidedState(step: step - 1, count: kGuidedPerStep - 1);
  }

  /// The dhikr an undo takes a count from (null when there is nothing).
  String? get undoneId {
    if (isFresh) return null;
    return count > 0 ? kGuidedSteps[step] : kGuidedSteps[step - 1];
  }

  Map<String, Object?> toMap() => {'step': step, 'count': count};

  static GuidedState fromMap(Map<String, Object?>? m) {
    if (m == null) return const GuidedState();
    final step = ((m['step'] as num?)?.toInt() ?? 0).clamp(
      0,
      kGuidedSteps.length,
    );
    final count = ((m['count'] as num?)?.toInt() ?? 0).clamp(
      0,
      kGuidedPerStep - 1,
    );
    return GuidedState(
      step: step,
      count: step >= kGuidedSteps.length ? 0 : count,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GuidedState && other.step == step && other.count == count;

  @override
  int get hashCode => Object.hash(step, count);

  @override
  String toString() => 'GuidedState(step $step, $count)';
}
