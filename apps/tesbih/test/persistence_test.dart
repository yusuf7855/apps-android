import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart' as sb;
import 'package:tesbih_app/data/counter.dart';
import 'package:tesbih_app/data/days.dart';
import 'package:tesbih_app/data/dhikr.dart';
import 'package:tesbih_app/data/profile.dart';
import 'package:tesbih_app/state/providers.dart';

import 'support.dart';

/// Lets the database streams deliver.
Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 30));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the count and the day totals survive a restart', () async {
    final factory = sb.newDatabaseFactoryMemory();
    final first = await openServices(dbFactory: factory);
    final c1 = containerFor(first);
    final counter = c1.read(counterProvider.notifier);
    for (var i = 0; i < 21; i++) {
      counter.tap();
    }
    // The app goes to the background: everything is written at once.
    await c1.read(tallyWriterProvider).flush();
    await first.db.database.close();

    final again = await openServices(dbFactory: factory);
    final c2 = containerFor(again);
    expect(
      c2.read(counterProvider),
      const CounterState(counts: {kSubhanallah: 21}),
    );
    expect(c2.read(progressProvider), const Progress(21, 33));
    final today = Dates.dayKey(DateTime.now());
    expect((await storedDays(again))[today]!.counts, {kSubhanallah: 21});
  });

  test('taps are written in one batch at most 250 ms later', () async {
    final s = await openServices();
    final c = containerFor(s);
    final counter = c.read(counterProvider.notifier);
    for (var i = 0; i < 500; i++) {
      counter.tap();
    }
    // The screen has every tap at once…
    expect(c.read(counterProvider).count, 500);
    // …the database a moment later.
    expect(await storedDays(s), isEmpty);
    await Future<void>.delayed(kFlushDelay + const Duration(milliseconds: 80));
    await c.read(tallyWriterProvider).flush();
    expect(c.read(tallyWriterProvider).hasPending, isFalse);
    expect(CounterState.fromMap(s.kv.getMap(CounterNotifier.kvKey)).count, 500);
    expect(lifetimeTotal(await storedDays(s)), 500);
  });

  test('overlapping writes land in order, undos included', () async {
    final s = await openServices();
    final c = containerFor(s);
    final counter = c.read(counterProvider.notifier);
    final writer = c.read(tallyWriterProvider);
    for (var i = 0; i < 300; i++) {
      counter.tap();
    }
    unawaited(writer.flush());
    for (var i = 0; i < 200; i++) {
      counter.tap();
    }
    for (var i = 0; i < 10; i++) {
      expect(counter.undo(), isTrue);
    }
    unawaited(writer.flush());
    counter.tap();
    await writer.flush();
    expect(c.read(counterProvider).count, 491);
    expect(lifetimeTotal(await storedDays(s)), 491);
    expect(CounterState.fromMap(s.kv.getMap(CounterNotifier.kvKey)).count, 491);
  });

  test('a round across midnight is split between the two days', () async {
    var now = DateTime(2026, 11, 30, 23, 59, 59, 500);
    final s = await openServices();
    final c = containerFor(
      s,
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    final counter = c.read(counterProvider.notifier);
    for (var i = 0; i < 20; i++) {
      counter.tap();
    }
    now = DateTime(2026, 12, 1, 0, 0, 0, 200);
    final outcomes = [for (var i = 0; i < 13; i++) counter.tap()];
    expect(outcomes.last, TapOutcome.target);
    await c.read(tallyWriterProvider).flush();
    final days = await storedDays(s);
    expect(days['20261130']!.total, 20);
    expect(days['20261201']!.total, 13);
    expect(c.read(counterProvider).count, 33);
  });

  test('the clock change night stays one day', () async {
    var now = DateTime(2027, 3, 28, 1, 59);
    final s = await openServices();
    final c = containerFor(
      s,
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    final counter = c.read(counterProvider.notifier)..tap();
    now = DateTime(2027, 3, 28, 3, 1);
    counter.tap();
    await c.read(tallyWriterProvider).flush();
    expect((await storedDays(s)).keys, ['20270328']);
  });

  test('undo takes back from today, never below zero', () async {
    var now = DateTime(2026, 11, 30, 23, 50);
    final s = await openServices();
    final c = containerFor(
      s,
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    final counter = c.read(counterProvider.notifier);
    final writer = c.read(tallyWriterProvider);
    counter
      ..tap()
      ..tap()
      ..tap();
    expect(counter.undo(), isTrue);
    await writer.flush();
    expect((await storedDays(s))['20261130']!.total, 2);

    // Undone after midnight: today has nothing to take back.
    now = DateTime(2026, 12, 1, 0, 5);
    expect(counter.undo(), isTrue);
    expect(counter.undo(), isTrue);
    expect(counter.undo(), isFalse);
    await writer.flush();
    final days = await storedDays(s);
    expect(days['20261130']!.total, 2);
    expect(days.containsKey('20261201'), isFalse);
    expect(c.read(counterProvider).count, 0);
  });

  test('switching dhikr keeps each count; reset keeps the stats', () async {
    final s = await openServices();
    final c = containerFor(s);
    final counter = c.read(counterProvider.notifier);
    for (var i = 0; i < 10; i++) {
      counter.tap();
    }
    counter.select('istighfar');
    for (var i = 0; i < 4; i++) {
      counter.tap();
    }
    counter
      ..select(kSubhanallah)
      ..reset();
    expect(c.read(counterProvider).counts, {'istighfar': 4});
    await c.read(tallyWriterProvider).flush();
    expect((await storedDays(s)).values.single.counts, {
      kSubhanallah: 10,
      'istighfar': 4,
    });
  });

  test('guided tesbihat: 33 × 3, saved as it goes', () async {
    final s = await openServices();
    final c = containerFor(s);
    final guided = c.read(guidedProvider.notifier);
    final outcomes = [for (var i = 0; i < 99; i++) guided.tap()];
    expect(outcomes[32], GuidedOutcome.stepDone);
    expect(outcomes[65], GuidedOutcome.stepDone);
    expect(outcomes.last, GuidedOutcome.finished);
    expect(c.read(guidedProvider).done, isTrue);
    expect(guided.tap(), GuidedOutcome.ignored);
    await c.read(tallyWriterProvider).flush();
    expect((await storedDays(s)).values.single.counts, {
      kSubhanallah: 33,
      kAlhamdulillah: 33,
      kAllahuAkbar: 33,
    });
    expect(
      GuidedState.fromMap(s.kv.getMap(GuidedNotifier.kvKey)),
      const GuidedState(step: 3),
    );
    // Undo from the end takes back an Allahu Akbar.
    expect(guided.undo(), isTrue);
    expect(c.read(guidedProvider), const GuidedState(step: 2, count: 32));
    guided.restart();
    expect(c.read(guidedProvider).isFresh, isTrue);
    expect(guided.undo(), isFalse);
    await c.read(tallyWriterProvider).flush();
    expect((await storedDays(s)).values.single.counts[kAllahuAkbar], 32);
    final names = [for (final e in await events(s)) e.$1];
    expect(names.where((n) => n == 'tesbihat_started'), hasLength(1));
    expect(names.where((n) => n == 'tesbihat_completed'), hasLength(1));
  });

  test(
    'targets: presets keep the user\'s choice, custom dhikr their own',
    () async {
      final s = await openServices();
      final c = containerFor(s);
      c.listen(profileProvider, (_, _) {});
      c.listen(customDhikrProvider, (_, _) {});
      final repo = c.read(tesbihRepositoryProvider);
      expect(c.read(targetProvider(kSubhanallah)), 33);
      expect(c.read(targetProvider('istighfar')), 100);
      await repo.saveProfile(
        const TesbihProfile()
            .withTarget(kSubhanallah, 99)
            .withTarget('azim', 0),
      );
      final mine = await repo.addCustom(name: '  Ya Latif ', target: 129);
      await settle();
      expect(c.read(targetProvider(kSubhanallah)), 99);
      expect(c.read(targetProvider('azim')), kEndless);
      expect(c.read(targetProvider(mine.id)), 129);
      expect(c.read(dhikrByIdProvider)[mine.id]!.name, 'Ya Latif');

      // Taps report the round or the target against the dhikr's own target.
      final counter = c.read(counterProvider.notifier)..select(mine.id);
      final outcomes = [for (var i = 0; i < 129; i++) counter.tap()];
      expect(outcomes.last, TapOutcome.target);
      expect(outcomes.where((o) => o != TapOutcome.counted), hasLength(1));

      // Deleting it moves the counter back to Subhanallah.
      await repo.removeCustom(mine.id);
      counter.forget(mine.id);
      await settle();
      expect(c.read(activeDhikrProvider).id, kSubhanallah);
    },
  );

  test('rounds and targets are tracked without any dhikr or count', () async {
    final s = await openServices();
    final c = containerFor(s);
    final counter = c.read(counterProvider.notifier);
    for (var i = 0; i < 66; i++) {
      counter.tap();
    }
    await c.read(tallyWriterProvider).flush();
    await settle();
    final all = await events(s);
    final tracked = [
      for (final e in all)
        if (e.$1 == 'target_reached' || e.$1 == 'round_completed') e,
    ];
    expect(tracked.map((e) => e.$1), ['target_reached', 'round_completed']);
    for (final e in tracked) {
      expect(e.$2, {'target': 33, 'custom': false});
    }
    // Nothing per tap, nothing about which dhikr.
    expect(all.length, lessThan(8));
    for (final (_, props) in all) {
      expect(props.values.whereType<String>(), isNot(contains(kSubhanallah)));
    }
  });

  test('crossing the daily goal is announced once', () async {
    final s = await openServices();
    final today = DateTime.now();
    await seedDays(s, [
      DayTotal(today, const {kSubhanallah: 95}),
    ]);
    final c = containerFor(s);
    var announced = 0;
    c.listen(goalEventsProvider, (_, _) => announced++);
    c.listen(profileProvider, (_, _) {});
    await settle();
    expect(c.read(todayTotalProvider), 95);
    final counter = c.read(counterProvider.notifier);
    for (var i = 0; i < 5; i++) {
      counter.tap();
    }
    await c.read(tallyWriterProvider).flush();
    await settle();
    expect(c.read(todayTotalProvider), 100);
    expect(announced, 1);
    for (var i = 0; i < 40; i++) {
      counter.tap();
    }
    await c.read(tallyWriterProvider).flush();
    await settle();
    expect(announced, 1);
    final goals = [
      for (final e in await events(s))
        if (e.$1 == 'goal_reached') e.$2,
    ];
    expect(goals, [
      {'goal': kDefaultDailyGoal},
    ]);
  });
}
