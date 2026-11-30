import 'dart:async';
import 'dart:ui';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:sembast/sembast.dart';
import 'package:uuid/uuid.dart';

import 'config/app_config.dart';
import 'providers.dart';
import 'services/ads/ads_service.dart';
import 'services/analytics_service.dart';
import 'services/api_client.dart';
import 'services/backup/backup_service.dart';
import 'services/notifications/notification_service.dart';
import 'services/notifications/notifications_factory_web.dart'
    if (dart.library.io) 'services/notifications/notifications_factory_mobile.dart';
import 'services/platform_info.dart';
import 'services/purchases/purchase_service.dart';
import 'services/purchases/purchases_factory_web.dart'
    if (dart.library.io) 'services/purchases/purchases_factory_mobile.dart';
import 'services/remote_config.dart';
import 'services/review_service.dart';
import 'services/session_tracker.dart';
import 'settings/app_settings.dart';
import 'storage/kv_store.dart';
import 'storage/local_db.dart';

/// All long-lived services of an app, wired together once at startup.
class CoreServices {
  CoreServices({
    required this.config,
    required this.db,
    required this.kv,
    required this.info,
    required this.api,
    required this.session,
    required this.analytics,
    required this.remoteConfig,
    required this.purchases,
    required this.ads,
    required this.notifications,
    required this.review,
    required this.backup,
  });

  final AppConfig config;
  final LocalDb db;
  final KvStore kv;
  final PlatformInfo info;
  final ApiClient api;
  final SessionTracker session;
  final AnalyticsService analytics;
  final RemoteConfigService remoteConfig;
  final PurchaseService purchases;
  final AdsService ads;
  final NotificationService notifications;
  final ReviewService review;
  final BackupService backup;

  /// Production wiring. [dbFactory], [platformInfo], [ads], [purchases] and
  /// [notifications] can be replaced for tests and previews. [adsBuilder]
  /// plugs in a real ads SDK (e.g. `admobAds` from package:app_ads); without
  /// it — and always in [AppConfig.kidsMode] — the app shows no ads.
  static Future<CoreServices> create(
    AppConfig config, {
    DatabaseFactory? dbFactory,
    PlatformInfo? platformInfo,
    ApiClient? api,
    AdsService? ads,
    AdsBuilder? adsBuilder,
    PurchaseService? purchases,
    NotificationService? notifications,
    bool startTimers = true,
  }) async {
    final db = await LocalDb.open(config.appId, factory: dbFactory);
    final kv = await KvStore.open(db.database);
    final info = platformInfo ?? await PlatformInfo.load();
    final apiClient =
        api ??
        ApiClient(baseUrl: Env.apiBaseUrl, appId: config.appId, info: info);

    var installId = kv.getString('install_id');
    if (installId == null) {
      installId = const Uuid().v4();
      await kv.set('install_id', installId);
    }

    final session = SessionTracker(kv);
    await session.startSession();

    final analytics = AnalyticsService(
      db: db.database,
      api: apiClient,
      info: info,
      installId: installId,
      locale: () => PlatformDispatcher.instance.locale.toLanguageTag(),
      // Apps for children collect no analytics at all (COPPA, Apple Kids
      // category, Google Play Families).
      enabled: () => !config.kidsMode && analyticsEnabledIn(kv),
    );
    if (startTimers) analytics.start();
    void log(String name, Map<String, Object?> props) =>
        unawaited(analytics.log(name, props));

    final remote = RemoteConfigService(
      kv: kv,
      api: apiClient,
      info: info,
      appDefaults: config.remoteDefaults,
    );

    final purchaseService =
        purchases ?? createPlatformPurchaseService(kv, config);
    await purchaseService.initialize();

    final adsService =
        ads ??
        (adsBuilder == null || config.kidsMode
            ? NoopAdsService()
            : adsBuilder(
                AdsContext(
                  config: config,
                  isPremium: () => purchaseService.isPremium,
                  remote: () => remote.current,
                  sessionCount: () => session.sessionCount,
                  log: log,
                ),
              ));

    final notificationService =
        notifications ?? createPlatformNotificationService();

    final services = CoreServices(
      config: config,
      db: db,
      kv: kv,
      info: info,
      api: apiClient,
      session: session,
      analytics: analytics,
      remoteConfig: remote,
      purchases: purchaseService,
      ads: adsService,
      notifications: notificationService,
      review: ReviewService(
        kv: kv,
        session: session,
        remote: () => remote.current,
        links: config.links,
        log: log,
        enabled: !config.kidsMode,
      ),
      backup: BackupService(
        db: db,
        api: apiClient,
        appId: config.appId,
        stores: config.backupStores,
      ),
    );

    log('app_open', {
      'session': session.sessionCount,
      'premium': purchaseService.isPremium,
    });
    if (session.sessionCount == 1) log('first_open', const {});
    return services;
  }

  List<Override> get overrides => [
    appConfigProvider.overrideWithValue(config),
    localDbProvider.overrideWithValue(db),
    kvStoreProvider.overrideWithValue(kv),
    platformInfoProvider.overrideWithValue(info),
    apiClientProvider.overrideWithValue(api),
    sessionTrackerProvider.overrideWithValue(session),
    analyticsProvider.overrideWithValue(analytics),
    remoteConfigServiceProvider.overrideWithValue(remoteConfig),
    purchaseServiceProvider.overrideWithValue(purchases),
    adsServiceProvider.overrideWithValue(ads),
    notificationServiceProvider.overrideWithValue(notifications),
    reviewServiceProvider.overrideWithValue(review),
    backupServiceProvider.overrideWithValue(backup),
  ];
}
