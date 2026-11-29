import 'dart:async';
import 'dart:math';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../config/app_config.dart';
import '../../utils/log.dart';
import '../remote_config.dart';
import 'ads_service.dart';

/// Google AdMob implementation with UMP consent (GDPR/KVKK) and iOS ATT.
///
/// Rules baked in (all tunable from remote config):
/// * no ads at all for premium users,
/// * no interstitials during the first `graceSessions` sessions,
/// * interstitials at most every N actions and every M seconds,
/// * full-screen ads never stack, failed loads retry with backoff.
class AdMobAdsService implements AdsService {
  AdMobAdsService({
    required AppConfig config,
    required bool Function() isPremium,
    required RemoteConfig Function() remote,
    required int Function() sessionCount,
    required void Function(String name, Map<String, Object?> props) log,
  }) : _config = config,
       _isPremium = isPremium,
       _remote = remote,
       _log = log {
    final ads = remote().ads;
    _policy = InterstitialPolicy(
      everyNActions: ads.interstitialEveryN,
      minInterval: ads.interstitialMinInterval,
      graceSessions: ads.graceSessions,
      sessionCount: sessionCount,
    );
  }

  final AppConfig _config;
  final bool Function() _isPremium;
  final RemoteConfig Function() _remote;
  final void Function(String, Map<String, Object?>) _log;
  late final InterstitialPolicy _policy;

  /// Flips to true once ads may be requested; banners listen to it.
  final ValueNotifier<bool> ready = ValueNotifier(false);

  bool _initializing = false;
  bool _initialized = false;
  bool _privacyRequired = false;
  bool _showingFullScreen = false;

  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  AppOpenAd? _appOpen;
  DateTime? _appOpenLoadedAt;
  final Map<AdType, int> _retries = {};

  AdsRemoteSettings get _ads => _remote().ads;
  bool get _allowed => ready.value && !_isPremium() && _ads.enabled;

  @override
  bool get isInitialized => _initialized;

  @override
  bool get privacyOptionsRequired => _privacyRequired;

  @override
  bool get rewardedReady => _rewarded != null;

  @override
  Future<void> initialize() async {
    if (_initialized || _initializing) return;
    _initializing = true;
    try {
      await _gatherConsent();
      if (defaultTargetPlatform == TargetPlatform.iOS) await _requestAtt();
      final canRequest = await ConsentInformation.instance.canRequestAds();
      _privacyRequired =
          await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
      if (canRequest) {
        await MobileAds.instance.initialize();
        ready.value = true;
        _preloadAll();
      }
      _initialized = true;
    } catch (e, st) {
      Log.e('ads', e, st);
    } finally {
      _initializing = false;
    }
  }

  Future<void> _gatherConsent() {
    final done = Completer<void>();
    void finish([Object? _]) {
      if (!done.isCompleted) done.complete();
    }

    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired(finish),
      finish,
    );
    return done.future.timeout(const Duration(seconds: 30), onTimeout: () {});
  }

  Future<void> _requestAtt() async {
    try {
      final status = await AppTrackingTransparency.trackingAuthorizationStatus;
      if (status == TrackingStatus.notDetermined) {
        // iOS ignores the request if the app is not fully active yet.
        await Future<void>.delayed(const Duration(milliseconds: 600));
        await AppTrackingTransparency.requestTrackingAuthorization();
      }
    } catch (e) {
      Log.d('ads', 'ATT failed: $e');
    }
  }

  void _preloadAll() {
    if (_isPremium()) return;
    _loadInterstitial();
    _loadRewarded();
    if (_ads.appOpen) _loadAppOpen();
  }

  void _scheduleRetry(AdType type, void Function() load) {
    final attempt = (_retries[type] ?? 0) + 1;
    _retries[type] = attempt;
    final seconds = min(120, 1 << min(attempt, 7));
    Timer(Duration(seconds: seconds), load);
  }

  // ---------------------------------------------------------------- banner

  @override
  Widget banner(String placement) {
    final unit = _config.ads.unitFor(AdType.banner);
    if (unit == null) return const SizedBox.shrink();
    return ValueListenableBuilder<bool>(
      valueListenable: ready,
      builder: (context, isReady, _) {
        if (!isReady || _isPremium() || !_ads.banner) {
          return const SizedBox.shrink();
        }
        return _AdaptiveBanner(
          unitId: unit,
          onLoaded: () => _log('ad_banner_loaded', {'placement': placement}),
        );
      },
    );
  }

  // ---------------------------------------------------------- interstitial

  void _loadInterstitial() {
    final unit = _config.ads.unitFor(AdType.interstitial);
    if (unit == null || !_allowed || !_ads.interstitial) return;
    if (_interstitial != null) return;
    InterstitialAd.load(
      adUnitId: unit,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _retries[AdType.interstitial] = 0;
          _interstitial = ad;
        },
        onAdFailedToLoad: (error) {
          Log.d('ads', 'interstitial failed: ${error.message}');
          _scheduleRetry(AdType.interstitial, _loadInterstitial);
        },
      ),
    );
  }

  @override
  Future<void> onAction(String placement) async {
    if (!_allowed || !_ads.interstitial || _showingFullScreen) return;
    final ads = _ads;
    _policy
      ..everyNActions = ads.interstitialEveryN
      ..minInterval = ads.interstitialMinInterval
      ..graceSessions = ads.graceSessions;
    if (!_policy.registerAction()) return;
    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      return;
    }
    _interstitial = null;
    _showingFullScreen = true;
    _policy.markShown();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) =>
          _log('ad_interstitial_shown', {'placement': placement}),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _showingFullScreen = false;
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _showingFullScreen = false;
        _loadInterstitial();
      },
    );
    await ad.show();
  }

  // -------------------------------------------------------------- rewarded

  void _loadRewarded() {
    final unit = _config.ads.unitFor(AdType.rewarded);
    if (unit == null || !ready.value || !_ads.rewarded) return;
    if (_rewarded != null) return;
    RewardedAd.load(
      adUnitId: unit,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _retries[AdType.rewarded] = 0;
          _rewarded = ad;
        },
        onAdFailedToLoad: (error) {
          Log.d('ads', 'rewarded failed: ${error.message}');
          _scheduleRetry(AdType.rewarded, _loadRewarded);
        },
      ),
    );
  }

  @override
  Future<bool> showRewarded(String placement) async {
    if (!ready.value || !_ads.rewarded || _showingFullScreen) return false;
    final ad = _rewarded;
    if (ad == null) {
      _loadRewarded();
      return false;
    }
    _rewarded = null;
    _showingFullScreen = true;
    var earned = false;
    final result = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _showingFullScreen = false;
        _loadRewarded();
        if (!result.isCompleted) result.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _showingFullScreen = false;
        _loadRewarded();
        if (!result.isCompleted) result.complete(false);
      },
    );
    await ad.show(
      onUserEarnedReward: (_, _) {
        earned = true;
        _log('ad_reward_earned', {'placement': placement});
      },
    );
    return result.future;
  }

  // -------------------------------------------------------------- app open

  void _loadAppOpen() {
    final unit = _config.ads.unitFor(AdType.appOpen);
    if (unit == null || !_allowed || !_ads.appOpen) return;
    AppOpenAd.load(
      adUnitId: unit,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpen = ad;
          _appOpenLoadedAt = DateTime.now();
        },
        onAdFailedToLoad: (error) =>
            Log.d('ads', 'app open failed: ${error.message}'),
      ),
    );
  }

  @override
  Future<void> onAppForeground() async {
    if (!_allowed || !_ads.appOpen || _showingFullScreen) return;
    if (_policy.sessionCount() <= _ads.graceSessions) return;
    final ad = _appOpen;
    final loadedAt = _appOpenLoadedAt;
    // App-open ads expire after 4 hours.
    if (ad == null ||
        loadedAt == null ||
        DateTime.now().difference(loadedAt) > const Duration(hours: 4)) {
      unawaited(ad?.dispose());
      _appOpen = null;
      _loadAppOpen();
      return;
    }
    _appOpen = null;
    _showingFullScreen = true;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _showingFullScreen = false;
        _loadAppOpen();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _showingFullScreen = false;
        _loadAppOpen();
      },
    );
    await ad.show();
  }

  // ------------------------------------------------------------ privacy

  @override
  Future<void> showPrivacyOptions() {
    final done = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((_) {
      if (!done.isCompleted) done.complete();
    });
    return done.future;
  }
}

class _AdaptiveBanner extends StatefulWidget {
  const _AdaptiveBanner({required this.unitId, required this.onLoaded});

  final String unitId;
  final VoidCallback onLoaded;

  @override
  State<_AdaptiveBanner> createState() => _AdaptiveBannerState();
}

class _AdaptiveBannerState extends State<_AdaptiveBanner> {
  BannerAd? _ad;
  bool _loaded = false;
  int? _width;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = MediaQuery.sizeOf(context).width.truncate();
    if (width != _width) {
      _width = width;
      _load(width);
    }
  }

  Future<void> _load(int width) async {
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (!mounted || size == null) return;
    await _ad?.dispose();
    _loaded = false;
    final ad = BannerAd(
      adUnitId: widget.unitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (!mounted) return;
          setState(() => _loaded = true);
          widget.onLoaded();
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (mounted) setState(() => _ad = null);
        },
      ),
    );
    setState(() => _ad = ad);
    await ad.load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      child: ad == null || !_loaded
          ? const SizedBox(width: double.infinity)
          : SizedBox(
              width: ad.size.width.toDouble(),
              height: ad.size.height.toDouble(),
              child: AdWidget(ad: ad),
            ),
    );
  }
}
