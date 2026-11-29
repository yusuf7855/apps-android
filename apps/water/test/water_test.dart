import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:water_app/config.dart';
import 'package:water_app/data/models.dart';
import 'package:water_app/l10n/gen/app_localizations.dart';
import 'package:water_app/routes.dart';
import 'package:water_app/state/providers.dart';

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
  });

  testWidgets('quick add fills the goal and celebrates', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    late CoreServices services;
    await tester.runAsync(() async {
      services = await CoreServices.create(
        waterConfig,
        dbFactory: newDatabaseFactoryMemory(),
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

    Future<void> pump([int frames = 12]) async {
      for (var i = 0; i < frames; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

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
    await pump(20);

    expect(find.text('Stay hydrated'), findsOneWidget);
    expect(find.text('2 L to go'), findsOneWidget);

    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('500 ml').first);
      await pump(4);
    }
    await pump(20);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(FactoryApp)),
    );
    expect(container.read(todayTotalProvider), 2000);
    expect(find.text('Goal reached! 🎉'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
