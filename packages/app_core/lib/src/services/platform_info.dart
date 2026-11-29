import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Static facts about the running app/device, resolved once at startup.
@immutable
class PlatformInfo {
  const PlatformInfo({
    required this.platform,
    required this.version,
    required this.buildNumber,
    required this.osVersion,
    required this.deviceModel,
  });

  /// `ios`, `android` or `web`.
  final String platform;
  final String version;
  final int buildNumber;
  final String osVersion;
  final String deviceModel;

  bool get isIos => platform == 'ios';
  bool get isAndroid => platform == 'android';
  bool get isWeb => platform == 'web';
  bool get isMobile => isIos || isAndroid;

  String get fullVersion => '$version ($buildNumber)';

  static String currentPlatform() {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => 'ios',
      TargetPlatform.android => 'android',
      _ => 'other',
    };
  }

  static Future<PlatformInfo> load() async {
    final platform = currentPlatform();
    var version = '0.0.0';
    var build = 0;
    var os = '';
    var model = '';
    try {
      final pkg = await PackageInfo.fromPlatform();
      version = pkg.version;
      build = int.tryParse(pkg.buildNumber) ?? 0;
    } catch (_) {}
    try {
      final device = DeviceInfoPlugin();
      if (platform == 'ios') {
        final i = await device.iosInfo;
        os = 'iOS ${i.systemVersion}';
        model = i.utsname.machine;
      } else if (platform == 'android') {
        final a = await device.androidInfo;
        os = 'Android ${a.version.release} (SDK ${a.version.sdkInt})';
        model = '${a.manufacturer} ${a.model}';
      } else if (platform == 'web') {
        final w = await device.webBrowserInfo;
        os = w.platform ?? 'web';
        model = w.browserName.name;
      }
    } catch (_) {}
    return PlatformInfo(
      platform: platform,
      version: version,
      buildNumber: build,
      osVersion: os,
      deviceModel: model,
    );
  }
}
