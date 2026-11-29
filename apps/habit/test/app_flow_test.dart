import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_app/config.dart';
import 'package:habit_app/l10n/gen/app_localizations.dart';
import 'package:habit_app/routes.dart';
import 'package:habit_app/state/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

const _info = PlatformInfo(
  platform: 'android',
  version: '1.0.0',
  buildNumber: 1,
  osVersion: 'test',
  deviceModel: 'test',
);

Future<CoreServices> _services(WidgetTester tester) async {
  late CoreServices services;
  await tester.runAsync(() async {
    services = await CoreServices.create(
      habitConfig,
      dbFactory: newDatabaseFactoryMemory(),
      platformInfo: _info,
      ads: NoopAdsService(),
      notifications: NoopNotificationService(),
      startTimers: false,
    );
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

void main() {
  testWidgets('onboarding → paywall → create habit → check in', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final services = await _services(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...services.overrides,
          appRoutesProvider.overrideWithValue(habitRoutes),
        ],
        child: const FactoryApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
        ),
      ),
    );
    await _pump(tester);

    // Onboarding is shown on first launch.
    expect(find.text('Build habits that stick'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await _pump(tester, 20);

    // Soft paywall after onboarding (store simulator in debug).
    expect(find.text('Unlock Premium'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await _pump(tester, 20);

    // Empty state → create the first habit.
    expect(find.text('Plant your first habit'), findsOneWidget);
    await tester.tap(find.text('Add habit'));
    await _pump(tester, 20);
    expect(find.text('New habit'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Read a book');
    await tester.tap(find.text('Save'));
    await _pump(tester, 20);

    expect(find.text('Read a book'), findsOneWidget);
    expect(find.text('No streak yet'), findsOneWidget);

    // Check in → streak starts.
    await tester.tap(find.bySemanticsLabel('Mark Read a book as done'));
    await _pump(tester, 20);
    expect(find.text('1-day streak'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(FactoryApp)),
    );
    final logs = container.read(habitLogsProvider).value!;
    expect(logs.values.single.values.single, 1);

    // Detail page renders (regression: a banner slot used as a Scaffold's
    // bottomNavigationBar once swallowed the whole screen).
    await tester.tap(find.text('Read a book'));
    await _pump(tester, 20);
    expect(find.text('Current streak'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);

    // Unmount so timers/streams are disposed before the test ends.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
