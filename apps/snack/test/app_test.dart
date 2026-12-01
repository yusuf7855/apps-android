import 'dart:async';
import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' as sb;
import 'package:snack_app/config.dart';
import 'package:snack_app/game/audio.dart';
import 'package:snack_app/game/progress.dart';
import 'package:snack_app/game/sim.dart';
import 'package:snack_app/l10n/gen/app_localizations.dart';
import 'package:snack_app/routes.dart';
import 'package:snack_app/ui/game/controller.dart';
import 'package:snack_app/ui/game/game_view.dart';
import 'package:snack_app/ui/kit.dart';
import 'package:snack_app/ui/parents.dart';

const _info = PlatformInfo(
  platform: 'android',
  version: '1.0.0',
  buildNumber: 1,
  osVersion: 'test',
  deviceModel: 'test',
);

/// A store that sells the unlock at once (payments configured).
class _TestPurchases implements PurchaseService {
  bool _premium = false;
  final _changes = StreamController<bool>.broadcast();

  @override
  bool get isAvailable => true;

  @override
  bool get isConfigured => true;

  @override
  bool get isPremium => _premium;

  @override
  Stream<bool> get premiumChanges => _changes.stream;

  @override
  Future<void> initialize() async {}

  @override
  Future<List<StoreProductInfo>> loadProducts() async => const [
    StoreProductInfo(
      id: 'unlock',
      period: ProductPeriod.lifetime,
      priceString: '€3.99',
      price: 3.99,
      currencyCode: 'EUR',
    ),
  ];

  @override
  Future<PurchaseOutcome> purchase(StoreProductInfo product) async {
    _premium = true;
    _changes.add(true);
    return PurchaseOutcome.success;
  }

  @override
  Future<bool> restore() async => _premium;

  @override
  Future<void> debugSetPremium(bool value) async {}
}

class _App {
  _App(this.services, this.audio, this.container);
  final CoreServices services;
  final SilentGameAudio audio;
  final ProviderContainer container;
}

Future<_App> _boot(
  WidgetTester tester, {
  Size size = const Size(1170, 2532),
  double ratio = 3,
  double textScale = 1,
  bool payments = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = ratio;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  late CoreServices services;
  await tester.runAsync(() async {
    services = await CoreServices.create(
      snackConfig,
      dbFactory: sb.newDatabaseFactoryMemory(),
      platformInfo: _info,
      ads: NoopAdsService(),
      purchases: payments ? _TestPurchases() : null,
      notifications: NoopNotificationService(),
      startTimers: false,
    );
  });
  final audio = SilentGameAudio();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...services.overrides,
        appRoutesProvider.overrideWithValue(snackRoutes),
        gameAudioProvider.overrideWithValue(audio),
        // Tests build without store keys: payments are off unless asked.
        premiumAvailableProvider.overrideWithValue(payments),
      ],
      child: const FactoryApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
      ),
    ),
  );
  await _pump(tester);
  final container = ProviderScope.containerOf(
    tester.element(find.byType(FactoryApp)),
  );
  return _App(services, audio, container);
}

/// Real async (database, image decoding) plus fixed frames; the scenery
/// animates forever, so never pumpAndSettle.
Future<void> _pump(WidgetTester tester, [int frames = 12]) async {
  for (var i = 0; i < frames; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Advances the game by about [seconds] (the game takes at most 50 ms per
/// frame).
Future<void> _play(WidgetTester tester, double seconds) async {
  for (var t = 0.0; t < seconds; t += 0.05) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _go(WidgetTester tester, _App app, String path) async {
  app.container.read(routerProvider).go(path);
  await _pump(tester, 6);
}

GameController _controller(WidgetTester tester) =>
    tester.widget<GameView>(find.byType(GameView)).controller;

/// Swipes across rope [rope] of the level on screen, through real pointer
/// events, at the rope's current middle.
Future<void> _swipeRope(WidgetTester tester, int rope) async {
  final view = tester.widget<GameView>(find.byType(GameView));
  final box = tester.getRect(find.byType(GameView));
  final layout = GameLayout.fit(
    box.size,
    top: view.topInset,
    bottom: view.bottomInset,
  );
  final c = view.controller;
  final r = c.sim.ropes[rope];
  final ps = c.sim.world.particles;
  final a = ps[r.points[r.points.length ~/ 2]];
  final from = box.topLeft + layout.toScreen(a.x - 50, a.y - 8);
  final to = box.topLeft + layout.toScreen(a.x + 50, a.y + 8);
  await tester.dragFrom(from, to - from);
}

/// Unmounts the app and lets pending timers (animations) finish.
Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 3));
}

void main() {
  testWidgets('kids mode opens on the title screen: no ads, no analytics', (
    tester,
  ) async {
    final app = await _boot(tester);
    expect(find.text('Yum Drop'), findsWidgets);
    expect(find.bySemanticsLabel('Play'), findsOneWidget);
    expect(app.services.ads, isA<NoopAdsService>());
    await app.services.analytics.log('should_not_queue');
    expect(await app.services.analytics.pendingCount(), 0);
    await _go(tester, app, '/map');
    expect(find.text('Sunny Meadow'), findsWidgets);
    // Only level 1 is open on a fresh install.
    expect(find.bySemanticsLabel('Level 1'), findsOneWidget);
    expect(find.bySemanticsLabel('Level 2, Locked'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets(
    'level 1: a real swipe cuts the vine, the friend munches, stars are '
    'saved and Next opens level 2',
    (tester) async {
      final app = await _boot(tester);
      await tester.tap(find.bySemanticsLabel('Play'));
      await _pump(tester, 8);
      await tester.tap(find.bySemanticsLabel('Level 1'));
      await _pump(tester, 6);
      expect(find.byType(GameView), findsOneWidget);
      expect(_controller(tester).level.hint, isNotNull);

      await _play(tester, 0.6);
      await _swipeRope(tester, 0);
      expect(app.audio.played, contains(Sfx.snip));
      final c = _controller(tester);
      expect(c.sim.ropes.single.intact, isFalse);

      await _play(tester, 1.5);
      expect(c.sim.status, SimStatus.won);
      expect(c.sim.starCount, 3);
      expect(app.audio.played, containsAll([Sfx.star1, Sfx.munch]));

      await _play(tester, 2);
      await _pump(tester, 4);
      expect(find.text('Delicious!'), findsWidgets);
      final best = await tester.runAsync(
        () => app.container.read(progressStoreProvider).get('1-1'),
      );
      expect(best?.stars, 3);

      await tester.tap(find.bySemanticsLabel('Next'));
      await _pump(tester, 6);
      expect(_controller(tester).index, 1);
      expect(find.text('Delicious!'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets('a miss is gentle: "oops" and a one-tap retry', (tester) async {
    final app = await _boot(tester);
    await _go(tester, app, '/play/1-3');
    final c = _controller(tester);
    // Let go too early on the swing: the banana flies off the meadow.
    await _play(tester, 1.0);
    await _swipeRope(tester, 0);
    await _play(tester, 3);
    await _pump(tester, 4);
    expect(c.sim.status, SimStatus.lost);
    expect(app.audio.played, contains(Sfx.oops));
    expect(find.text('Oops!'), findsWidgets);
    // One tap on the big retry button starts over.
    await tester.tap(
      find.widgetWithIcon(RoundIconButton, Icons.replay_rounded).last,
    );
    await _pump(tester, 3);
    expect(find.text('Oops!'), findsNothing);
    expect(c.sim.status, SimStatus.playing);
    expect(c.sim.ropes.single.intact, isTrue);
    await _unmount(tester);
  });

  testWidgets('taps pop balloons, puff clouds and remove planks', (
    tester,
  ) async {
    final app = await _boot(tester);

    Future<void> tapWorld(double x, double y) async {
      final view = tester.widget<GameView>(find.byType(GameView));
      final box = tester.getRect(find.byType(GameView));
      final layout = GameLayout.fit(
        box.size,
        top: view.topInset,
        bottom: view.bottomInset,
      );
      await tester.tapAt(box.topLeft + layout.toScreen(x, y));
    }

    await _go(tester, app, '/play/1-5');
    await _play(tester, 0.3);
    await tapWorld(180, 330);
    expect(app.audio.played, contains(Sfx.poof));
    await _play(tester, 2.5);
    expect(_controller(tester).sim.status, SimStatus.won);

    await _go(tester, app, '/play/2-1');
    await _play(tester, 1.2);
    final c = _controller(tester);
    final b = c.sim.world.particles[c.sim.balloons.single.particle];
    await tapWorld(b.x, b.y);
    expect(app.audio.played, contains(Sfx.pop));

    await _go(tester, app, '/play/3-1');
    await _play(tester, 0.3);
    await tapWorld(40, 572);
    expect(app.audio.played, contains(Sfx.whoosh));
    await _play(tester, 1.5);
    expect(_controller(tester).sim.status, SimStatus.won);
    await _unmount(tester);
  });

  testWidgets('without payments every world plays, no purchase UI at all', (
    tester,
  ) async {
    final app = await _boot(tester);
    expect(app.container.read(worldsUnlockedProvider), isTrue);
    await _go(tester, app, '/map?world=3');
    expect(find.text('Sunny Beach'), findsWidgets);
    expect(find.bySemanticsLabel('Level 1'), findsOneWidget);
    expect(find.bySemanticsLabel('Ask a grown-up'), findsNothing);
    await _go(tester, app, '/parents');
    expect(find.text('For parents'), findsWidgets);
    expect(find.text('Unlock every world'), findsNothing);
    expect(find.text('Restore purchase'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('with payments, worlds 2 and 3 open after the grown-up unlock', (
    tester,
  ) async {
    final app = await _boot(tester, payments: true);
    expect(app.container.read(worldsUnlockedProvider), isFalse);
    await _go(tester, app, '/map?world=2');
    expect(find.text('Candy Clouds'), findsWidgets);
    expect(find.bySemanticsLabel('Level 1, Locked'), findsOneWidget);

    // The grown-up button asks for the parental gate first.
    await tester.tap(find.bySemanticsLabel('Ask a grown-up').first);
    await _pump(tester, 5);
    expect(find.text('Ask a grown-up'), findsWidgets);
    final l10n = lookupAppLocalizations(const Locale('en'));
    final prompt = tester
        .widget<Text>(find.textContaining('Enter these numbers'))
        .data!;
    final words = prompt.split(':').last.split(',').map((w) => w.trim());
    final digits = [
      for (final w in words)
        List.generate(10, (d) => numberWord(l10n, d)).indexOf(w),
    ];
    expect(digits, hasLength(3));
    expect(digits.every((d) => d >= 0), isTrue);
    for (final d in digits) {
      await tester.tap(find.widgetWithText(FilledButton, '$d'));
      await _pump(tester, 2);
    }
    await _pump(tester, 8);

    // The parents area: the one-time unlock.
    expect(find.text('For parents'), findsWidgets);
    expect(find.text('Unlock every world'), findsOneWidget);
    await tester.tap(
      find
          .ancestor(
            of: find.textContaining('Unlock for').first,
            matching: find.byType(BubblyButton),
          )
          .first,
    );
    await _pump(tester, 12);
    expect(app.container.read(worldsUnlockedProvider), isTrue);
    expect(find.text('Every world is unlocked. Thank you!'), findsWidgets);

    await _go(tester, app, '/map?world=2');
    expect(find.bySemanticsLabel('Level 1'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('the parental gate refuses a wrong code', (tester) async {
    await _boot(tester);
    final context = tester.element(find.byType(Scaffold).first);
    bool? passed;
    final seq = math.Random(7);
    final first = List.generate(3, (_) => seq.nextInt(10));
    final second = List.generate(3, (_) => seq.nextInt(10));
    unawaited(
      showParentalGate(context, random: math.Random(7)).then((v) => passed = v),
    );
    await _pump(tester, 4);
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
    await _pump(tester, 4);
    expect(passed, isTrue);
    await _unmount(tester);
  });

  for (final locale in ['en', 'de', 'tr']) {
    testWidgets('small phone, large text, $locale: nothing overflows', (
      tester,
    ) async {
      final app = await _boot(
        tester,
        size: const Size(640, 1136),
        ratio: 2,
        textScale: 1.35,
      );
      await tester.runAsync(
        () => app.container.read(settingsProvider.notifier).setLocale(locale),
      );
      await _pump(tester, 4);
      await _go(tester, app, '/map');
      await _go(tester, app, '/map?world=3');
      await _go(tester, app, '/play/2-5');
      final c = _controller(tester);
      c.sim.perform(c.level.solution.single);
      await _play(tester, 4.5);
      await _pump(tester, 6);
      // The celebration card fits.
      expect(_controller(tester).sim.status, isNot(SimStatus.playing));
      await _go(tester, app, '/parents');
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await _pump(tester, 4);
      await _go(tester, app, '/');
      expect(tester.takeException(), isNull);
      await _unmount(tester);
    });
  }
}
