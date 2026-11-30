import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' as sb;
import 'package:water_app/config.dart';
import 'package:water_app/data/models.dart';
import 'package:water_app/l10n/gen/app_localizations.dart';
import 'package:water_app/routes.dart';
import 'package:water_app/state/providers.dart';
import 'package:water_app/ui/edit_sheets.dart';
import 'package:water_app/ui/widgets.dart';

Future<CoreServices> _services(WidgetTester tester) async {
  late CoreServices services;
  await tester.runAsync(() async {
    services = await CoreServices.create(
      waterConfig,
      dbFactory: sb.newDatabaseFactoryMemory(),
      platformInfo: const PlatformInfo(
        platform: 'ios',
        version: '1.0.0',
        buildNumber: 1,
        osVersion: 'test',
        deviceModel: 'test',
      ),
      ads: NoopAdsService(),
      notifications: NoopNotificationService(),
      startTimers: false,
    );
    // Returning user: onboarding already done.
    await services.kv.set('settings_onboarding_done', true);
  });
  return services;
}

/// Lets real async work (database I/O) finish, then advances frames.
/// The UI has endless ambient animations, so never pumpAndSettle.
Future<void> _pump(WidgetTester tester, [int frames = 12]) async {
  for (var i = 0; i < frames; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Launches the app on the Today screen and returns its provider container.
Future<ProviderContainer> _launch(
  WidgetTester tester,
  CoreServices services,
) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...services.overrides,
        appRoutesProvider.overrideWithValue(waterRoutes),
      ],
      child: const FactoryApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
      ),
    ),
  );
  await _pump(tester, 20);
  return ProviderScope.containerOf(tester.element(find.byType(FactoryApp)));
}

/// Unmounts the app so timers/streams are disposed before the test ends.
Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

/// Moves the slider inside [sheet] to [ml] (through its own onChanged).
void _slide(WidgetTester tester, Finder sheet, int ml) {
  final slider = tester.widget<Slider>(
    find.descendant(of: sheet, matching: find.byType(Slider)),
  );
  slider.onChanged!(ml.toDouble());
}

void main() {
  group('models', () {
    test('goal suggestion is ~33 ml/kg rounded to 50 ml', () {
      expect(suggestGoalMl(weightKg: 70, active: false), 2300);
      expect(suggestGoalMl(weightKg: 70, active: true), 2800);
      expect(suggestGoalMl(weightKg: 20, active: false), 1000);
    });

    test('goal streak counts back from today or yesterday', () {
      final today = DateTime(2026, 11, 29);
      final totals = {
        Dates.dayKey(DateTime(2026, 11, 26)): 2000,
        Dates.dayKey(DateTime(2026, 11, 27)): 2100,
        Dates.dayKey(DateTime(2026, 11, 28)): 2500,
        Dates.dayKey(today): 500,
      };
      expect(goalStreak(totals, 2000, today), 3);
      totals[Dates.dayKey(today)] = 2000;
      expect(goalStreak(totals, 2000, today), 4);
    });

    test('volume formatting and hydration factors', () {
      expect(formatVolume(250, VolumeUnit.ml, 'en'), '250 ml');
      expect(formatVolume(1500, VolumeUnit.ml, 'en'), '1.5 L');
      expect(formatVolume(1500, VolumeUnit.ml, 'tr'), '1,5 L');
      expect(formatVolume(237, VolumeUnit.oz, 'en'), '8 oz');
      final coffee = Intake(
        id: 'x',
        ml: 200,
        at: DateTime(2026),
        type: DrinkType.coffee,
      );
      expect(coffee.effectiveMl, 160);
    });

    test('reminder times between start and end', () {
      const p = WaterProfile(
        startMinutes: 9 * 60,
        endMinutes: 21 * 60,
        intervalHours: 3,
      );
      expect(p.reminderTimes(), [540, 720, 900, 1080, 1260]);
    });

    test('custom cup sizes serialize and stay backward compatible', () {
      const profile = WaterProfile(goalMl: 2500, unit: VolumeUnit.oz);
      expect(profile.customSizes, isEmpty);
      expect(profile.quickSizes, [237, 355, 473, 591]);

      final custom = profile.withQuickSize(1, 400);
      expect(custom.customSizes, [237, 400, 473, 591]);
      expect(custom.quickSizes, custom.customSizes);
      expect(profile.withQuickSize(0, 9000).quickSizes.first, kMaxCupMl);

      // Round trip through JSON, as in encrypted backups.
      final json =
          jsonDecode(jsonEncode(custom.toMap())) as Map<String, Object?>;
      final restored = WaterProfile.fromMap('me', json);
      expect(restored.customSizes, [237, 400, 473, 591]);
      expect(restored.goalMl, 2500);
      expect(restored.unit, VolumeUnit.oz);

      // Profiles and backups written before the field existed.
      final legacy = WaterProfile.fromMap('me', {'goalMl': 1800, 'unit': 'ml'});
      expect(legacy.customSizes, isEmpty);
      expect(legacy.quickSizes, [150, 250, 330, 500]);

      // Malformed lists fall back to the defaults; values are clamped.
      List<int> parse(Object? sizes) =>
          WaterProfile.fromMap('me', {'customSizes': sizes}).customSizes;
      expect(parse([100, 200]), isEmpty);
      expect(parse([100, 'x', 300, 400]), isEmpty);
      expect(parse('500'), isEmpty);
      expect(parse([10, 200.4, 300, 9000]), [50, 200, 300, 1500]);

      // Resetting goes back to the unit's defaults.
      expect(custom.copyWith(customSizes: const []).quickSizes, [
        237,
        355,
        473,
        591,
      ]);
    });

    test('repository edits an entry in place', () async {
      final db = await sb.newDatabaseFactoryMemory().openDatabase('w.db');
      final repo = WaterRepository(LocalDb(db));
      final intake = await repo.add(250, DrinkType.tea);
      final other = await repo.add(500, DrinkType.water);
      final morning = DateTime(
        intake.at.year,
        intake.at.month,
        intake.at.day,
        8,
        15,
      );

      await repo.update(intake.copyWith(ml: 400, at: morning));

      final all = await repo.intakes.getAll();
      expect(all, hasLength(2));
      final edited = all.singleWhere((i) => i.id == intake.id);
      expect(edited.ml, 400);
      expect(edited.at, morning);
      expect(edited.type, DrinkType.tea);
      expect(all.singleWhere((i) => i.id == other.id).ml, 500);
      final raw = await repo.intakes.store.record(intake.id).get(db);
      expect(raw!['day'], Dates.dayKey(morning));
      await db.close();
    });
  });

  testWidgets('quick add fills the goal and celebrates', (tester) async {
    final services = await _services(tester);
    final container = await _launch(tester, services);

    expect(find.text('Stay hydrated'), findsOneWidget);
    expect(find.text('2 L to go'), findsOneWidget);

    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('500 ml').first);
      await _pump(tester, 4);
    }
    await _pump(tester, 20);

    expect(container.read(todayTotalProvider), 2000);
    expect(find.text('Goal reached! 🎉'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('tap a log entry to edit it, swipe to delete it', (tester) async {
    final services = await _services(tester);
    final container = await _launch(tester, services);

    await tester.tap(find.text('250 ml').first);
    await _pump(tester, 8);
    expect(container.read(todayTotalProvider), 250);
    // Today's log is below the fold.
    await tester.ensureVisible(find.byType(IntakeTile, skipOffstage: false));
    await _pump(tester, 4);
    expect(find.byType(IntakeTile), findsOneWidget);

    await tester.tap(find.byType(IntakeTile));
    await _pump(tester, 8);
    final sheet = find.byType(EditIntakeSheet);
    expect(sheet, findsOneWidget);
    expect(find.text('Edit entry'), findsOneWidget);

    _slide(tester, sheet, 800);
    await tester.pump();
    expect(
      find.descendant(of: sheet, matching: find.text('800 ml')),
      findsOneWidget,
    );
    await tester.tap(find.descendant(of: sheet, matching: find.text('Save')));
    await _pump(tester, 10);

    expect(sheet, findsNothing);
    expect(find.text('Entry updated'), findsOneWidget);
    expect(container.read(todayTotalProvider), 800);
    final entries = container.read(todayIntakesProvider);
    expect(entries.single.ml, 800);

    // Swipe-to-delete still works on the edited entry.
    await tester.drag(find.byType(IntakeTile), const Offset(-800, 0));
    await _pump(tester, 10);
    expect(find.byType(IntakeTile), findsNothing);
    expect(container.read(todayTotalProvider), 0);
    expect(find.text('Entry deleted'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('long-press a quick-add size: paywall, then custom size', (
    tester,
  ) async {
    final services = await _services(tester);
    final container = await _launch(tester, services);

    // Free users are sent to the paywall.
    await tester.longPress(find.text('500 ml'));
    await _pump(tester, 20);
    expect(find.text('Unlock Premium'), findsOneWidget);
    expect(find.byType(CupSizeSheet), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await _pump(tester, 20);

    await tester.runAsync(() => services.purchases.debugSetPremium(true));
    await _pump(tester, 4);
    expect(container.read(premiumProvider), isTrue);

    await tester.longPress(find.text('500 ml'));
    await _pump(tester, 8);
    final sheet = find.byType(CupSizeSheet);
    expect(sheet, findsOneWidget);
    expect(find.text('Cup size'), findsOneWidget);

    _slide(tester, sheet, 750);
    await tester.pump();
    await tester.tap(find.descendant(of: sheet, matching: find.text('Save')));
    await _pump(tester, 10);

    expect(sheet, findsNothing);
    expect(container.read(currentProfileProvider).customSizes, [
      150,
      250,
      330,
      750,
    ]);
    expect(find.text('500 ml'), findsNothing);
    await tester.tap(find.text('750 ml'));
    await _pump(tester, 8);
    expect(container.read(todayTotalProvider), 750);

    // Persisted in the profile document (part of backups).
    final stored = await tester.runAsync(
      () => container.read(waterRepositoryProvider).profile.get('me'),
    );
    expect(stored!.customSizes, [150, 250, 330, 750]);

    // Reset brings the defaults back.
    await tester.longPress(find.text('750 ml').first);
    await _pump(tester, 8);
    await tester.tap(find.text('Reset to default sizes'));
    await _pump(tester, 10);
    expect(container.read(currentProfileProvider).customSizes, isEmpty);
    expect(find.text('500 ml'), findsOneWidget);

    await _unmount(tester);
  });
}
