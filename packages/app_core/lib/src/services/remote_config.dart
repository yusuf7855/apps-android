import 'package:flutter/foundation.dart';

import '../storage/kv_store.dart';
import '../utils/log.dart';
import 'api_client.dart';
import 'platform_info.dart';

/// Defaults that apply to every app. The backend can override any of them
/// per app without shipping an update (ad frequency, paywall timing, ...).
const Map<String, Object?> kCoreRemoteDefaults = {
  'ads': {
    'enabled': true,
    'banner': true,
    'interstitial': true,
    'interstitialEveryN': 4,
    'interstitialMinSeconds': 120,
    // No full-screen ads during the first sessions: first impressions decide
    // retention, and retention decides lifetime revenue.
    'graceSessions': 2,
    'rewarded': true,
    // App-open ads hurt retention of small utility apps; enable remotely
    // only after A/B testing.
    'appOpen': false,
  },
  'paywall': {'launchEveryNSessions': 5},
  'review': {
    'minSessions': 4,
    'minDays': 2,
    'cooldownDays': 90,
    'maxPrompts': 3,
  },
  'minBuild': {'ios': 0, 'android': 0},
  'portfolio': <Object?>[],
};

@immutable
class PortfolioApp {
  const PortfolioApp({
    required this.id,
    required this.names,
    required this.taglines,
    this.iconUrl,
    this.iosAppId,
    this.androidPackage,
    this.color,
  });

  final String id;
  final Map<String, String> names;
  final Map<String, String> taglines;
  final String? iconUrl;
  final String? iosAppId;
  final String? androidPackage;
  final int? color;

  String name(String lang) => names[lang] ?? names['en'] ?? id;
  String tagline(String lang) => taglines[lang] ?? taglines['en'] ?? '';

  String? storeUrl(String platform) => switch (platform) {
    'ios' when iosAppId != null => 'https://apps.apple.com/app/id$iosAppId',
    'android' when androidPackage != null =>
      'https://play.google.com/store/apps/details?id=$androidPackage',
    _ => null,
  };

  static PortfolioApp? tryParse(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    if (id is! String) return null;
    Map<String, String> strMap(Object? v) => v is Map
        ? {
            for (final e in v.entries)
              if (e.value is String) '${e.key}': e.value as String,
          }
        : const {};
    final colorHex = json['color'];
    return PortfolioApp(
      id: id,
      names: strMap(json['name']),
      taglines: strMap(json['tagline']),
      iconUrl: json['iconUrl'] as String?,
      iosAppId: json['iosAppId']?.toString(),
      androidPackage: json['androidPackage'] as String?,
      color: colorHex is String
          ? int.tryParse(colorHex.replaceFirst('#', 'FF'), radix: 16)
          : null,
    );
  }
}

@immutable
class AdsRemoteSettings {
  const AdsRemoteSettings(this._m);
  final Map<String, Object?> _m;

  bool get enabled => _m['enabled'] != false;
  bool get banner => enabled && _m['banner'] != false;
  bool get interstitial => enabled && _m['interstitial'] != false;
  bool get rewarded => enabled && _m['rewarded'] != false;
  bool get appOpen => enabled && _m['appOpen'] == true;
  int get interstitialEveryN => _int(_m['interstitialEveryN'], 4);
  Duration get interstitialMinInterval =>
      Duration(seconds: _int(_m['interstitialMinSeconds'], 120));
  int get graceSessions => _int(_m['graceSessions'], 2);
}

@immutable
class ReviewRemoteSettings {
  const ReviewRemoteSettings(this._m);
  final Map<String, Object?> _m;

  int get minSessions => _int(_m['minSessions'], 4);
  int get minDays => _int(_m['minDays'], 2);
  int get cooldownDays => _int(_m['cooldownDays'], 90);
  int get maxPrompts => _int(_m['maxPrompts'], 3);
}

int _int(Object? v, int fallback) => v is num ? v.toInt() : fallback;

@immutable
class RemoteConfig {
  const RemoteConfig(this.raw);

  final Map<String, Object?> raw;

  Map<String, Object?> _section(String key) {
    final v = raw[key];
    return v is Map ? Map<String, Object?>.from(v) : const {};
  }

  AdsRemoteSettings get ads => AdsRemoteSettings(_section('ads'));
  ReviewRemoteSettings get review => ReviewRemoteSettings(_section('review'));

  /// 0 disables the launch paywall.
  int get paywallLaunchEveryNSessions =>
      _int(_section('paywall')['launchEveryNSessions'], 0);

  int minBuild(String platform) => _int(_section('minBuild')[platform], 0);

  bool requiresUpdate(PlatformInfo info) =>
      info.isMobile && info.buildNumber < minBuild(info.platform);

  List<PortfolioApp> get portfolio {
    final list = raw['portfolio'];
    if (list is! List) return const [];
    return [for (final item in list) ?PortfolioApp.tryParse(item)];
  }

  /// Reads a value by dot path, e.g. `value('habit.freeLimit', 5)`.
  T value<T>(String path, T fallback) {
    Object? cur = raw;
    for (final part in path.split('.')) {
      if (cur is Map && cur.containsKey(part)) {
        cur = cur[part];
      } else {
        return fallback;
      }
    }
    if (cur is T) return cur;
    if (fallback is int && cur is num) return cur.toInt() as T;
    if (fallback is double && cur is num) return cur.toDouble() as T;
    return fallback;
  }

  bool flag(String path, {bool fallback = false}) => value(path, fallback);
}

/// Deep-merges [override] onto [base] (maps merge, everything else replaces).
Map<String, Object?> deepMerge(
  Map<String, Object?> base,
  Map<String, Object?> override,
) {
  final out = Map<String, Object?>.from(base);
  override.forEach((key, value) {
    final existing = out[key];
    if (existing is Map && value is Map) {
      out[key] = deepMerge(
        Map<String, Object?>.from(existing),
        Map<String, Object?>.from(value),
      );
    } else {
      out[key] = value;
    }
  });
  return out;
}

/// Fetches per-app config from the backend, caches it locally and falls
/// back to bundled defaults. Never blocks app startup.
class RemoteConfigService extends ChangeNotifier {
  RemoteConfigService({
    required KvStore kv,
    required ApiClient api,
    required PlatformInfo info,
    required Map<String, Object?> appDefaults,
    this.maxAge = const Duration(hours: 6),
  }) : _kv = kv,
       _api = api,
       _info = info,
       _defaults = deepMerge(kCoreRemoteDefaults, appDefaults) {
    final cached = _kv.getMap(_cacheKey);
    _current = RemoteConfig(
      cached == null ? _defaults : deepMerge(_defaults, cached),
    );
  }

  static const _cacheKey = 'remote_config';
  static const _fetchedAtKey = 'remote_config_at';

  final KvStore _kv;
  final ApiClient _api;
  final PlatformInfo _info;
  final Map<String, Object?> _defaults;
  final Duration maxAge;
  late RemoteConfig _current;

  RemoteConfig get current => _current;

  Future<void> refresh({bool force = false}) async {
    if (!_api.isEnabled) return;
    final last = _kv.getDate(_fetchedAtKey);
    if (!force && last != null && DateTime.now().difference(last) < maxAge) {
      return;
    }
    try {
      final res = await _api.getJson(
        '/v1/apps/${_api.appId}/config',
        query: {'platform': _info.platform, 'build': '${_info.buildNumber}'},
      );
      if (res is! Map) return;
      final remote = <String, Object?>{
        ...?(res['config'] is Map
            ? Map<String, Object?>.from(res['config'] as Map)
            : null),
        if (res['portfolio'] is List) 'portfolio': res['portfolio'],
      };
      await _kv.set(_cacheKey, remote);
      await _kv.set(_fetchedAtKey, DateTime.now());
      _current = RemoteConfig(deepMerge(_defaults, remote));
      notifyListeners();
    } catch (e) {
      Log.d('remote_config', 'refresh failed: $e');
    }
  }
}
