import 'dart:async';
import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_app/config.dart';
import 'package:kids_app/game/audio.dart';
import 'package:kids_app/game/catalog.dart';
import 'package:kids_app/game/progress.dart';
import 'package:kids_app/l10n/gen/app_localizations.dart';
import 'package:kids_app/routes.dart';
import 'package:kids_app/ui/kit.dart';
import 'package:kids_app/ui/parents.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

const _info = PlatformInfo(
  platform: 'android',
  version: '1.0.0',
  buildNumber: 1,
  osVersion: 'test',
  deviceModel: 'test',
);

class _Harness {
  _Harness(this.services, this.audio);
  final CoreServices services;
  final SilentGameAudio audio;
}

Future<_Harness> _boot(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  late CoreServices services;
  await tester.runAsync(() async {
    services = await CoreServices.create(
      kidsConfig,
      dbFactory: newDatabaseFactoryMemory(),
      platformInfo: _info,
      notifications: NoopNotificationService(),
      startTimers: false,
    );
  });
  final audio = SilentGameAudio();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...services.overrides,
        appRoutesProvider.overrideWithValue(kidsRoutes),
        gameAudioProvider.overrideWithValue(audio),
      ],
      child: const FactoryApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
      ),
    ),
  );
  await _pump(tester);
  return _Harness(services, audio);
}

/// Real async (database) + fixed frames; the scenery animates forever.
Future<void> _pump(WidgetTester tester, [int frames = 12]) async {
  for (var i = 0; i < frames; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _go(WidgetTester tester, String path) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(FactoryApp)),
  );
  container.read(routerProvider).go(path);
  await _pump(tester, 15);
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  test('catalog is consistent', () {
    final foods = kFeedPairs.map((p) => p.food).toSet();
    expect(foods.length, kFeedPairs.length, reason: 'foods must be unique');
    expect(
      kMemoryAnimals.length,
      greaterThanOrEqualTo(kMemoryLevels.last.pairs),
    );
    expect(kFreeMemoryLevels, lessThan(kMemoryLevels.length));
  });

  testWidgets('kids mode opens straight on the hub, no ads, no analytics', (
    tester,
  ) async {
    final h = await _boot(tester);
    expect(find.text('Poffy'), findsWidgets); // KidText renders 2 layers
    expect(find.text('Memory'), findsWidgets);
    expect(h.services.ads, isA<NoopAdsService>());
    await h.services.analytics.log('should_not_queue');
    expect(await h.services.analytics.pendingCount(), 0);
    await _pump(tester, 10);
    expect(h.audio.spoken, contains("Let's play!"));
    await _unmount(tester);
  });

  testWidgets('memory: finding every pair finishes the level with stars', (
    tester,
  ) async {
    final h = await _boot(tester);
    await _go(tester, '/memory');
    final cards = find.byWidgetPredicate(
      (w) => w.runtimeType.toString() == '_MemoryCard',
    );
    expect(cards, findsNWidgets(4)); // level 1 = 2 pairs

    final matched = <int>{};
    for (var a = 0; a < 4; a++) {
      if (matched.contains(a)) continue;
      await tester.tap(cards.at(a));
      await _pump(tester, 3);
      final animal = h.audio.spoken.last;
      for (var b = 0; b < 4; b++) {
        if (b == a || matched.contains(b)) continue;
        await tester.tap(cards.at(b));
        await _pump(tester, 12);
        if (h.audio.spoken.last == animal &&
            h.audio.played.where((s) => s == Sfx.ding).length >
                matched.length ~/ 2) {
          matched.addAll([a, b]);
          break;
        }
        // Mismatch: both flip back; turn [a] over again.
        await tester.tap(cards.at(a));
        await _pump(tester, 3);
      }
    }
    await _pump(tester, 20);
    expect(matched, hasLength(4));
    expect(
      find.text('Amazing!').evaluate().isNotEmpty ||
          find.text('Great job!').evaluate().isNotEmpty,
      isTrue,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(FactoryApp)),
    );
    expect(container.read(progressProvider).stars, greaterThan(0));
    expect(container.read(progressProvider).memoryLevel, 1);
    await _unmount(tester);
  });

  testWidgets('feed: wrong food is rejected, right food is eaten', (
    tester,
  ) async {
    final h = await _boot(tester);
    await _go(tester, '/feed');
    final l10n = lookupAppLocalizations(const Locale('en'));
    final pair = kFeedPairs.firstWhere(
      (p) => find
          .text(l10n.feedPrompt(animalName(l10n, p.animal)))
          .evaluate()
          .isNotEmpty,
    );
    final tiles = find.byWidgetPredicate(
      (w) => w.runtimeType.toString() == '_FoodTile',
    );
    expect(tiles, findsNWidgets(3));
    final foods = [
      for (final e in tiles.evaluate()) (e.widget as dynamic).food as String,
    ];
    final wrong = foods.firstWhere((f) => f != pair.food);
    await tester.tap(tiles.at(foods.indexOf(wrong)));
    await _pump(tester, 4);
    expect(h.audio.spoken.last, l10n.notThat);
    expect(h.audio.played, contains(Sfx.wrong));

    await tester.tap(tiles.at(foods.indexOf(pair.food)));
    await _pump(tester, 4);
    expect(h.audio.spoken, contains(l10n.yum));
    expect(h.audio.played, contains(Sfx.yum));
    await _pump(tester, 20); // next animal
    await _unmount(tester);
  });

  testWidgets('balloons: the voice announces a color to pop', (tester) async {
    final h = await _boot(tester);
    await _go(tester, '/balloons');
    await _pump(tester, 20);
    expect(h.audio.spoken.any((s) => s.startsWith('Pop the ')), isTrue);
    await _unmount(tester);
  });

  testWidgets('count: counting along and picking the right number', (
    tester,
  ) async {
    final h = await _boot(tester);
    await _go(tester, '/count');
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(h.audio.spoken.any((s) => s.startsWith('How many ')), isTrue);
    final mat = find.byWidgetPredicate(
      (w) => w.runtimeType.toString() == '_Mat',
    );
    final count = (tester.widget(mat) as dynamic).count as int;
    // Count along by tapping the first item.
    final items = find.descendant(
      of: mat,
      matching: find.byType(GestureDetector),
    );
    await tester.tap(items.first);
    await _pump(tester, 3);
    expect(h.audio.spoken.last, l10n.num1);
    // Pick the right answer.
    await tester.tap(
      find
          .ancestor(
            of: find.text('$count'),
            matching: find.byType(BubblyButton),
          )
          .first,
    );
    await _pump(tester, 4);
    expect(h.audio.played, contains(Sfx.ding));
    await _pump(tester, 20);
    await _unmount(tester);
  });

  testWidgets('parental gate: wrong code is refused, the right one passes', (
    tester,
  ) async {
    await _boot(tester);
    final context = tester.element(find.byType(Scaffold).first);
    bool? passed;
    // The gate draws a new 3-digit code from this Random after each miss.
    final seq = math.Random(42);
    final first = List.generate(3, (_) => seq.nextInt(10));
    final second = List.generate(3, (_) => seq.nextInt(10));

    unawaited(
      showParentalGate(
        context,
        random: math.Random(42),
      ).then((v) => passed = v),
    );
    await _pump(tester, 5);
    expect(find.text('Ask a grown-up'), findsOneWidget);
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(
      find.textContaining(numberWord(l10n, first[0])),
      findsOneWidget,
      reason: 'numbers are shown as words',
    );

    final wrong = (first[0] + 1) % 10;
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.widgetWithText(FilledButton, '$wrong'));
      await _pump(tester, 2);
    }
    expect(passed, isNull);

    for (final d in second) {
      await tester.tap(find.widgetWithText(FilledButton, '$d'));
      await _pump(tester, 2);
    }
    await _pump(tester, 5);
    expect(passed, isTrue);
    await _unmount(tester);
  });
}
