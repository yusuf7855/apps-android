// Shared helpers for the widget tests.
import 'package:app_core/app_core.dart';
import 'package:budget_app/config.dart';
import 'package:budget_app/data/models.dart';
import 'package:budget_app/l10n/gen/app_localizations.dart';
import 'package:budget_app/routes.dart';
import 'package:budget_app/services/budget_reminders.dart';
import 'package:budget_app/state/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' as sb;

/// A notification service that remembers what is scheduled and when.
class RecordingNotifications extends NoopNotificationService {
  final scheduled = <int, DateTime>{};

  @override
  Future<void> scheduleOnce({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  }) async {
    scheduled[id] = at;
    await super.scheduleOnce(id: id, at: at, title: title, body: body);
  }

  @override
  Future<void> cancelAll() async {
    scheduled.clear();
    await super.cancelAll();
  }
}

/// An ads service that records where interstitials were offered.
class RecordingAds extends NoopAdsService {
  final actions = <String>[];

  @override
  Future<void> onAction(String placement) async => actions.add(placement);
}

/// Services for a returning user (onboarding done, the first-run reminder
/// check behind them), or with [firstRun] for someone who just installed.
Future<CoreServices> createServices(
  WidgetTester tester, {
  NotificationService? notifications,
  AdsService? ads,
  bool firstRun = false,
}) async {
  late CoreServices services;
  await tester.runAsync(() async {
    services = await CoreServices.create(
      budgetConfig,
      dbFactory: sb.newDatabaseFactoryMemory(),
      platformInfo: const PlatformInfo(
        platform: 'android',
        version: '1.0.0',
        buildNumber: 1,
        osVersion: 'test',
        deviceModel: 'test',
      ),
      ads: ads ?? NoopAdsService(),
      notifications: notifications ?? NoopNotificationService(),
      startTimers: false,
    );
    if (firstRun) return;
    // Returning user: onboarding already done.
    await services.kv.set('settings_onboarding_done', true);
    await services.kv.set(kReminderOfferedKey, true);
  });
  return services;
}

/// Lets real async work (database I/O) finish, then advances frames.
/// The UI has endless ambient animations, so never pumpAndSettle.
Future<void> pumpFrames(WidgetTester tester, [int frames = 12]) async {
  for (var i = 0; i < frames; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<ProviderContainer> launchApp(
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
        appRoutesProvider.overrideWithValue(budgetRoutes),
      ],
      child: const FactoryApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
      ),
    ),
  );
  await pumpFrames(tester, 20);
  return ProviderScope.containerOf(tester.element(find.byType(FactoryApp)));
}

/// Unmounts the app so timers/streams are disposed before the test ends.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

/// Analytics events queued locally (name → props), oldest first.
Future<List<(String, Map<String, Object?>)>> events(
  WidgetTester tester,
  CoreServices services,
) async {
  final records = await tester.runAsync(
    () => sb.intMapStoreFactory
        .store('analytics_queue')
        .find(services.db.database),
  );
  return [
    for (final r in records!)
      (
        r.value['n']! as String,
        Map<String, Object?>.from(r.value['p']! as Map),
      ),
  ];
}

Future<List<Map<String, Object?>>> eventProps(
  WidgetTester tester,
  CoreServices services,
  String name,
) async => [
  for (final e in await events(tester, services))
    if (e.$1 == name) e.$2,
];

Future<void> tap(WidgetTester tester, Finder finder, [int frames = 8]) async {
  await reveal(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await pumpFrames(tester, frames);
}

/// Types [keys] on the amount keypad (`<` = backspace).
Future<void> typeAmount(WidgetTester tester, String keys) async {
  for (final k in keys.split('')) {
    final key = k == '<'
        ? find.byIcon(Icons.backspace_outlined)
        : find.descendant(of: find.byType(InkWell), matching: find.text(k));
    await tester.tap(key.last);
    await tester.pump(const Duration(milliseconds: 50));
  }
  await pumpFrames(tester, 2);
}

/// The page's vertical scroll view (the first one: sheets come later).
Finder get pageScrollable => find
    .byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    )
    .first;

/// Scrolls the page (lazy slivers) until [finder] is built: down first,
/// then back up.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  bool found() {
    try {
      return finder.evaluate().isNotEmpty;
    } on StateError {
      return false; // a `.first` finder without matches
    }
  }

  if (found()) return;
  for (final delta in [300.0, -300.0]) {
    for (var i = 0; i < 40 && !found(); i++) {
      await tester.drag(pageScrollable, Offset(0, -delta));
      await tester.pump(const Duration(milliseconds: 50));
    }
    if (found()) break;
  }
  await pumpFrames(tester, 2);
}

/// Back to the top of the page.
Future<void> scrollToTop(WidgetTester tester) async {
  await tester.drag(pageScrollable, const Offset(0, 6000));
  await pumpFrames(tester, 6);
}

/// Writes entries straight into the database.
Future<void> seedEntries(
  WidgetTester tester,
  CoreServices services,
  List<Entry> entries,
) => tester.runAsync(
  () =>
      BudgetRepository(services.db).entries
          .putAll({for (final e in entries) e.id: e}),
);

Future<void> saveProfile(
  WidgetTester tester,
  CoreServices services,
  BudgetProfile profile,
) => tester.runAsync(() => BudgetRepository(services.db).saveProfile(profile));

Future<Set<int>> pending(WidgetTester tester, CoreServices services) async =>
    (await tester.runAsync(services.notifications.pendingIds))!;
