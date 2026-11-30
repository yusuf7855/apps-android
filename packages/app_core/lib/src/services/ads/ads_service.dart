import 'package:flutter/widgets.dart';

import '../../config/app_config.dart';
import '../remote_config.dart';

/// What an ads implementation gets from the core at startup.
class AdsContext {
  const AdsContext({
    required this.config,
    required this.isPremium,
    required this.remote,
    required this.sessionCount,
    required this.log,
  });

  final AppConfig config;
  final bool Function() isPremium;
  final RemoteConfig Function() remote;
  final int Function() sessionCount;
  final void Function(String name, Map<String, Object?> props) log;
}

/// Creates the ads implementation; see `package:app_ads` (`admobAds`).
typedef AdsBuilder = AdsService Function(AdsContext context);

/// Ads abstraction. Feature code never talks to AdMob directly, so ads can
/// be swapped (or mediated) without touching any app.
abstract class AdsService {
  /// Runs the consent flow (GDPR/UMP, iOS ATT) and initializes the SDK.
  Future<void> initialize();

  bool get isInitialized;

  /// Adaptive banner for [placement]; renders nothing when ads are off.
  Widget banner(String placement);

  /// Call after a meaningful user action (saving, finishing a flow). Shows
  /// an interstitial only when the frequency policy allows it.
  Future<void> onAction(String placement);

  /// Shows a rewarded ad. Returns `true` if the reward was earned.
  Future<bool> showRewarded(String placement);

  /// Whether a rewarded ad is loaded and ready to show.
  bool get rewardedReady;

  /// Called when the app returns to foreground (app-open ads).
  Future<void> onAppForeground();

  /// True when the user must be offered a way to change consent (EEA/UK).
  bool get privacyOptionsRequired;

  Future<void> showPrivacyOptions();
}

/// Pure frequency-capping logic for interstitials (unit tested).
class InterstitialPolicy {
  InterstitialPolicy({
    required this.everyNActions,
    required this.minInterval,
    required this.graceSessions,
    required this.sessionCount,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  int everyNActions;
  Duration minInterval;
  int graceSessions;
  int Function() sessionCount;
  final DateTime Function() _clock;

  int _actions = 0;
  DateTime? _lastShown;

  /// Registers an action and returns whether an interstitial may be shown.
  bool registerAction() {
    _actions++;
    if (sessionCount() <= graceSessions) return false;
    if (_actions < everyNActions) return false;
    final last = _lastShown;
    if (last != null && _clock().difference(last) < minInterval) return false;
    return true;
  }

  void markShown() {
    _actions = 0;
    _lastShown = _clock();
  }
}

/// Used on web, in tests, and whenever ads are disabled.
class NoopAdsService implements AdsService {
  @override
  Future<void> initialize() async {}

  @override
  bool get isInitialized => true;

  @override
  Widget banner(String placement) => const SizedBox.shrink();

  @override
  Future<void> onAction(String placement) async {}

  @override
  Future<bool> showRewarded(String placement) async => false;

  @override
  bool get rewardedReady => false;

  @override
  Future<void> onAppForeground() async {}

  @override
  bool get privacyOptionsRequired => false;

  @override
  Future<void> showPrivacyOptions() async {}
}
