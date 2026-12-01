import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'config/app_config.dart';
import 'services/ads/ads_service.dart';
import 'services/analytics_service.dart';
import 'services/api_client.dart';
import 'services/backup/backup_service.dart';
import 'services/notifications/notification_service.dart';
import 'services/platform_info.dart';
import 'services/purchases/purchase_service.dart';
import 'services/remote_config.dart';
import 'services/review_service.dart';
import 'services/session_tracker.dart';
import 'settings/app_settings.dart';
import 'storage/kv_store.dart';
import 'storage/local_db.dart';

Never _missing(String name) =>
    throw UnimplementedError('$name must be overridden in runFactoryApp()');

// Services created once at startup (see CoreServices) and injected here.
final appConfigProvider = Provider<AppConfig>((_) => _missing('appConfig'));
final localDbProvider = Provider<LocalDb>((_) => _missing('localDb'));
final kvStoreProvider = Provider<KvStore>((_) => _missing('kvStore'));
final platformInfoProvider = Provider<PlatformInfo>(
  (_) => _missing('platformInfo'),
);
final apiClientProvider = Provider<ApiClient>((_) => _missing('apiClient'));
final analyticsProvider = Provider<AnalyticsService>(
  (_) => _missing('analytics'),
);
final remoteConfigServiceProvider = Provider<RemoteConfigService>(
  (_) => _missing('remoteConfigService'),
);
final purchaseServiceProvider = Provider<PurchaseService>(
  (_) => _missing('purchaseService'),
);
final adsServiceProvider = Provider<AdsService>((_) => _missing('ads'));
final notificationServiceProvider = Provider<NotificationService>(
  (_) => _missing('notifications'),
);
final reviewServiceProvider = Provider<ReviewService>(
  (_) => _missing('review'),
);
final sessionTrackerProvider = Provider<SessionTracker>(
  (_) => _missing('session'),
);
final backupServiceProvider = Provider<BackupService>(
  (_) => _missing('backup'),
);
final appRoutesProvider = Provider<List<RouteBase>>(
  (_) => _missing('appRoutes'),
);

/// User settings (theme, language, onboarding, privacy toggles).
final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

/// The UI language: the one the user picked, else the app's
/// [AppConfig.defaultLocale]; `null` follows the device.
final preferredLocaleProvider = Provider<Locale?>(
  (ref) =>
      ref.watch(settingsProvider).locale ??
      ref.watch(appConfigProvider).defaultLocale,
);

/// Current remote config; rebuilds dependents when the backend sends a new
/// version.
final remoteConfigProvider =
    NotifierProvider<RemoteConfigNotifier, RemoteConfig>(
      RemoteConfigNotifier.new,
    );

class RemoteConfigNotifier extends Notifier<RemoteConfig> {
  @override
  RemoteConfig build() {
    final svc = ref.watch(remoteConfigServiceProvider);
    void listener() => state = svc.current;
    svc.addListener(listener);
    ref.onDispose(() => svc.removeListener(listener));
    return svc.current;
  }
}

/// Whether the user owns premium. Every ad slot and lock watches this.
final premiumProvider = NotifierProvider<PremiumNotifier, bool>(
  PremiumNotifier.new,
);

class PremiumNotifier extends Notifier<bool> {
  @override
  bool build() {
    final svc = ref.watch(purchaseServiceProvider);
    final sub = svc.premiumChanges.listen((value) => state = value);
    ref.onDispose(sub.cancel);
    return svc.isPremium;
  }
}

/// Whether premium is sold in this build ([PurchaseService.isConfigured]):
/// false while the store keys are missing. Then no paywall, upsell,
/// "Premium" tile or restore button is shown anywhere, and every premium
/// feature simply works ([premiumUnlockedProvider]).
final premiumAvailableProvider = Provider<bool>(
  (ref) => ref.watch(purchaseServiceProvider).isConfigured,
);

/// Whether premium features are usable: the user owns premium, or premium
/// isn't sold in this build. Feature locks watch this one; ad slots keep
/// watching [premiumProvider] (ads go away only with a real purchase).
final premiumUnlockedProvider = Provider<bool>(
  (ref) => ref.watch(premiumProvider) || !ref.watch(premiumAvailableProvider),
);

/// Increments after a successful backup restore so apps can react (e.g.
/// reschedule reminders for the restored data).
final dataRestoredProvider = NotifierProvider<DataRestoredNotifier, int>(
  DataRestoredNotifier.new,
);

class DataRestoredNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

extension AnalyticsRef on WidgetRef {
  /// Shorthand: `ref.track('habit_created', {'emoji': '🔥'})`.
  void track(String name, [Map<String, Object?> props = const {}]) =>
      unawaited(read(analyticsProvider).log(name, props));
}
