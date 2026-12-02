// Applies an app's `factory.json` to its native Android/iOS projects.
//
//   dart run tools/configure_app.dart apps/habit
//
// Idempotent: run it again after changing factory.json. No dependencies.
//
// What it does (every item is something that silently breaks an app or
// gets it rejected when forgotten):
// Android
//   * applicationId, minSdk 24, compileSdk 37+, core library desugaring (required by
//     flutter_local_notifications), release signing from key.properties
//   * INTERNET in the main manifest (Flutter only adds it for debug!)
//   * POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED, VIBRATE
//   * `"exactAlarms": true` → SCHEDULE_EXACT_ALARM, for notifications that
//     must come on the minute (prayer times). The user grants it in the
//     system settings; without it the app falls back to inexact timing.
//     Never USE_EXACT_ALARM: Play only allows it for alarm/calendar apps.
//   * `"location": {"usageDescription": "…"}` → ACCESS_COARSE_LOCATION
//     (approximate, one-shot: enough to find the city); with
//     `"precise": true` also ACCESS_FINE_LOCATION, so an offline phone
//     (no Wi-Fi/SIM: no network location) can still get a GPS fix; the location
//     plugin's service keeps its declaration (the plugin binds to it) but
//     loses its location foreground-service type
//   * `"notificationSounds": ["chime"]` → keeps res/raw/chime.* through
//     resource shrinking (it is only referenced by name from Dart)
//   * scheduled-notification + boot receivers (reminders survive reboots)
//   * AdMob APPLICATION_ID meta-data (the app crashes on start without it);
//     removed again for `"ads": false` (apps for children)
//   * localized app name, monochrome notification icon, predictive back
//   * cleartext HTTP allowed in debug builds only (local backend)
// iOS
//   * bundle identifier, display name, supported localizations
//   * GADApplicationIdentifier, SKAdNetworkItems, ATT usage description
//     (all removed for `"ads": false`)
//   * `"location"` → NSLocationWhenInUseUsageDescription, plus the "always"
//     key with the same text: the location plugin's binary references that
//     API and App Store processing flags a build without the key (the app
//     never asks for "always")
//   * `"motion": {"usageDescription": "…"}` → NSMotionUsageDescription
//     (sensors_plus: the compass reads the magnetometer and accelerometer;
//     the plugin crashes on iOS without the key)
//   * ITSAppUsesNonExemptEncryption=false (skips the export prompt)
//   * portrait-only on iPhone
//   * notification center delegate in AppDelegate (foreground banners)
import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('usage: dart run tools/configure_app.dart <appDir>');
    exit(64);
  }
  final appDir = Directory(args.first);
  final cfg = AppFactoryConfig.load(File('${appDir.path}/factory.json'));
  final android = AndroidPatcher(appDir.path, cfg)..run();
  final ios = IosPatcher(appDir.path, cfg)..run();
  stdout.writeln(
    'configured ${cfg.appId}: ${android.changes + ios.changes} change(s)',
  );
}

class AppFactoryConfig {
  AppFactoryConfig(this.json);

  factory AppFactoryConfig.load(File file) {
    if (!file.existsSync()) {
      stderr.writeln('missing ${file.path}');
      exit(66);
    }
    return AppFactoryConfig(
      jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
    );
  }

  final Map<String, dynamic> json;

  String get appId => json['appId'] as String;
  String get bundleId => json['bundleId'] as String;
  String get defaultLocale => json['defaultLocale'] as String? ?? 'en';
  Map<String, String> get displayName =>
      Map<String, String>.from(json['displayName'] as Map);
  String get defaultName =>
      displayName[defaultLocale] ?? displayName.values.first;
  String get admobAndroid =>
      (json['admob'] as Map?)?['androidAppId'] as String? ??
      'ca-app-pub-3940256099942544~3347511713';
  String get admobIos =>
      (json['admob'] as Map?)?['iosAppId'] as String? ??
      'ca-app-pub-3940256099942544~1458002511';

  /// `"ads": false` in factory.json (apps for children): no AdMob app id,
  /// no ATT prompt text, no SKAdNetwork ids.
  bool get usesAds => json['ads'] != false;

  /// `"exactAlarms": true`: SCHEDULE_EXACT_ALARM on Android.
  bool get exactAlarms => json['exactAlarms'] == true;

  /// `"location": {"usageDescription": "…"}`: coarse location (Android) and
  /// the purpose string (iOS). `null` = the app doesn't use location.
  String? get locationUsage {
    final location = json['location'];
    if (location is! Map) return null;
    return location['usageDescription'] as String? ??
        'Your location is used to find your city.';
  }

  /// `"location": {"precise": true}`: also ACCESS_FINE_LOCATION (GPS).
  bool get locationPrecise {
    final location = json['location'];
    return location is Map && location['precise'] == true;
  }

  /// `"motion": {"usageDescription": "…"}`: the iOS purpose string for
  /// motion sensors (a compass). `null` = the app reads no motion sensors.
  String? get motionUsage {
    final motion = json['motion'];
    if (motion is! Map) return null;
    return motion['usageDescription'] as String? ??
        'Motion sensors are used for the compass.';
  }

  /// Raw resources played as notification sounds (`res/raw/<name>.*`).
  List<String> get notificationSounds => [
    for (final s in json['notificationSounds'] as List? ?? const []) '$s',
  ];

  String get trackingDescription =>
      json['trackingDescription'] as String? ??
      'This identifier will be used to deliver more relevant ads to you.';
}

abstract class Patcher {
  Patcher(this.root, this.cfg);

  final String root;
  final AppFactoryConfig cfg;
  int changes = 0;

  String read(String path) => File('$root/$path').readAsStringSync();

  void write(String path, String content) {
    final file = File('$root/$path');
    if (file.existsSync() && file.readAsStringSync() == content) return;
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
    changes++;
    stdout.writeln('  updated $path');
  }

  String xmlEscape(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll("'", r"\'")
      .replaceAll('"', '&quot;');
}

class AndroidPatcher extends Patcher {
  AndroidPatcher(super.root, super.cfg);

  static const _gradle = 'android/app/build.gradle.kts';
  static const _manifest = 'android/app/src/main/AndroidManifest.xml';
  static const _debugManifest = 'android/app/src/debug/AndroidManifest.xml';

  void run() {
    _gradleFile();
    _manifestFile();
    _debug();
    _strings();
    _notificationIcon();
    _proguardRules();
  }

  void _gradleFile() {
    var s = read(_gradle);
    s = s.replaceFirst(
      RegExp(r'applicationId = "[^"]*"'),
      'applicationId = "${cfg.bundleId}"',
    );
    s = s.replaceFirst(RegExp(r'minSdk = [^\n]+'), 'minSdk = 24');
    // Current AndroidX / notification plugins need compileSdk 37+.
    s = s.replaceFirst(
      RegExp(r'compileSdk = [^\n]+'),
      'compileSdk = maxOf(flutter.compileSdkVersion, 37)',
    );
    if (!s.contains('isCoreLibraryDesugaringEnabled')) {
      s = s.replaceFirst(
        'compileOptions {',
        'compileOptions {\n        // Required by flutter_local_notifications.\n'
            '        isCoreLibraryDesugaringEnabled = true',
      );
    }
    if (!s.contains('keystoreProperties')) {
      s = s.replaceFirst('plugins {', '''
import java.io.FileInputStream
import java.util.Properties

// Release signing: create android/key.properties (never commit it):
//   storePassword=...  keyPassword=...  keyAlias=upload  storeFile=upload-keystore.jks
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) load(FileInputStream(file))
}

plugins {''');
      s = s.replaceFirst('    buildTypes {', '''
    signingConfigs {
        create("release") {
            if (keystoreProperties.isNotEmpty()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {''');
      s = s.replaceFirst(
        RegExp(r'signingConfig = signingConfigs\.getByName\("debug"\)'),
        'signingConfig = if (keystoreProperties.isNotEmpty()) '
        'signingConfigs.getByName("release") '
        'else signingConfigs.getByName("debug")',
      );
    }
    if (!s.contains('desugar_jdk_libs')) {
      s =
          '${s.trimRight()}\n\ndependencies {\n'
          '    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")\n'
          '}\n';
    }
    write(_gradle, s);
  }

  void _manifestFile() {
    var s = read(_manifest);
    s = s.replaceFirst(
      RegExp(r'android:label="[^"]*"'),
      'android:label="@string/app_name"',
    );
    if (!s.contains('android:enableOnBackInvokedCallback')) {
      s = s.replaceFirst(
        'android:icon="@mipmap/ic_launcher"',
        'android:icon="@mipmap/ic_launcher"\n'
            '        android:enableOnBackInvokedCallback="true"',
      );
    }
    final permissions = [
      'android.permission.INTERNET',
      'android.permission.POST_NOTIFICATIONS',
      'android.permission.RECEIVE_BOOT_COMPLETED',
      'android.permission.VIBRATE',
      if (cfg.exactAlarms) 'android.permission.SCHEDULE_EXACT_ALARM',
      if (cfg.locationUsage != null)
        'android.permission.ACCESS_COARSE_LOCATION',
      if (cfg.locationUsage != null && cfg.locationPrecise)
        'android.permission.ACCESS_FINE_LOCATION',
    ];
    for (final p in permissions) {
      if (!s.contains('"$p"')) {
        s = s.replaceFirst(
          '    <application',
          '    <uses-permission android:name="$p"/>\n    <application',
        );
      }
    }
    if (cfg.locationUsage != null) {
      // The location plugin declares a location foreground service. We never
      // start it in the foreground (and Play asks apps declaring one for a
      // justification and a video), but the plugin binds to the service when
      // the engine attaches and unbinds when it detaches: with the service
      // removed from the manifest that unbind throws "Service not
      // registered" at exit. So the service stays, minus its
      // foregroundServiceType (and no FOREGROUND_SERVICE_* permission).
      // Older versions of this tool removed the whole service: replaced.
      s = s.replaceFirst(
        RegExp(
          r'\n *<!-- One-shot location only[\s\S]*?'
          r'GeolocatorLocationService"[\s\S]*?/>',
        ),
        '',
      );
      if (!s.contains('xmlns:tools=')) {
        s = s.replaceFirst(
          'xmlns:android="http://schemas.android.com/apk/res/android"',
          'xmlns:android="http://schemas.android.com/apk/res/android"\n'
              '    xmlns:tools="http://schemas.android.com/tools"',
        );
      }
      s = s.replaceFirst('    </application>', '''
        <!-- One-shot location only: the plugin's service stays (the plugin
             binds to it), without its location foreground-service type. -->
        <service
            android:name="com.baseflow.geolocator.GeolocatorLocationService"
            tools:remove="android:foregroundServiceType"/>
    </application>''');
    }
    if (!cfg.usesAds) {
      // An app scaffolded with ads that turned into a kids app: drop the id.
      s = s.replaceFirst(
        RegExp(
          r'\n\s*<!-- AdMob app id[^\n]*-->\s*<meta-data\s*'
          r'android:name="com\.google\.android\.gms\.ads\.APPLICATION_ID"'
          r'\s*android:value="[^"]*"/>',
        ),
        '',
      );
    }
    if (cfg.usesAds) {
      if (!s.contains('com.google.android.gms.ads.APPLICATION_ID')) {
        s = s.replaceFirst('    </application>', '''
        <!-- AdMob app id (from factory.json). The app crashes without it. -->
        <meta-data
            android:name="com.google.android.gms.ads.APPLICATION_ID"
            android:value="${cfg.admobAndroid}"/>
    </application>''');
      } else {
        s = s.replaceFirstMapped(
          RegExp(
            r'(android:name="com\.google\.android\.gms\.ads\.APPLICATION_ID"\s*android:value=")[^"]*"',
          ),
          (m) => '${m[1]}${cfg.admobAndroid}"',
        );
      }
    }
    if (!s.contains('ScheduledNotificationReceiver')) {
      s = s.replaceFirst('    </application>', '''
        <!-- Scheduled reminders (flutter_local_notifications). -->
        <receiver
            android:exported="false"
            android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
        <receiver
            android:exported="false"
            android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>
    </application>''');
    }
    write(_manifest, s);
  }

  void _debug() {
    var s = read(_debugManifest);
    if (!s.contains('usesCleartextTraffic')) {
      s = s.replaceFirst(
        '</manifest>',
        '    <!-- Debug builds only: allow http:// to a local backend\n'
            '         (emulator: http://10.0.2.2:8080). -->\n'
            '    <application android:usesCleartextTraffic="true"/>\n'
            '</manifest>',
      );
    }
    write(_debugManifest, s);
  }

  /// Android resolves some languages by their legacy ISO 639 codes (AOSP's
  /// own resources use `values-in` for Indonesian), so both are written.
  static const _legacyLanguageCodes = {'id': 'in', 'he': 'iw', 'yi': 'ji'};

  void _strings() {
    for (final e in cfg.displayName.entries) {
      final dirs = e.key == cfg.defaultLocale
          ? ['values']
          : [
              'values-${e.key}',
              if (_legacyLanguageCodes[e.key] case final legacy?)
                'values-$legacy',
            ];
      for (final dir in dirs) {
        write(
          'android/app/src/main/res/$dir/strings.xml',
          '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
              '    <string name="app_name">${xmlEscape(e.value)}</string>\n'
              '</resources>\n',
        );
      }
    }
  }

  void _proguardRules() {
    // Picked up by the Flutter Gradle plugin for release builds. Without the
    // Room rule R8 strips the generated constructor of WorkManager's
    // database (WorkManager comes in through Google Play services), and the
    // release app crashes at launch: "Failed to create an instance of
    // androidx.work.impl.WorkDatabase".
    write('android/app/proguard-rules.pro', '''
# Managed by tools/configure_app.dart — edit there, not here.

# Room creates databases by reflection (WorkManager uses Room).
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { <init>(); }
''');
  }

  void _notificationIcon() {
    // Release builds shrink resources and would strip this icon (and the
    // notification sounds), because they are only referenced by name from
    // Dart → reminders would never show (or play the system sound).
    final keep = [
      '@drawable/ic_stat_notify',
      for (final sound in cfg.notificationSounds) '@raw/$sound',
    ];
    write(
      'android/app/src/main/res/raw/keep.xml',
      '''
<?xml version="1.0" encoding="utf-8"?>
<resources xmlns:tools="http://schemas.android.com/tools"
    tools:keep="${keep.join(',')}" />
'''
          .trimLeft(),
    );
    // White-on-transparent status bar icon (Android tints it). Using the
    // launcher icon here shows a white square on most devices.
    write('android/app/src/main/res/drawable/ic_stat_notify.xml', '''
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFFFF"
        android:pathData="M12,22c1.1,0 2,-0.9 2,-2h-4c0,1.1 0.89,2 2,2zM18,16v-5c0,-3.07 -1.64,-5.64 -4.5,-6.32V4c0,-0.83 -0.67,-1.5 -1.5,-1.5s-1.5,0.67 -1.5,1.5v0.68C7.63,5.36 6,7.92 6,11v5l-2,2v1h16v-1l-2,-2z"/>
</vector>
''');
  }
}

class IosPatcher extends Patcher {
  IosPatcher(super.root, super.cfg);

  static const _pbx = 'ios/Runner.xcodeproj/project.pbxproj';
  static const _plist = 'ios/Runner/Info.plist';
  static const _delegate = 'ios/Runner/AppDelegate.swift';

  void run() {
    _project();
    _infoPlist();
    _appDelegate();
  }

  void _project() {
    var s = read(_pbx);
    s = s.replaceAllMapped(
      RegExp(r'PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);'),
      (m) => m[1]!.endsWith('.RunnerTests')
          ? 'PRODUCT_BUNDLE_IDENTIFIER = ${cfg.bundleId}.RunnerTests;'
          : 'PRODUCT_BUNDLE_IDENTIFIER = ${cfg.bundleId};',
    );
    write(_pbx, s);
  }

  String _setString(String plist, String key, String value) {
    final escaped = const HtmlEscape(HtmlEscapeMode.element).convert(value);
    final pattern = RegExp('<key>$key</key>\\s*<string>[^<]*</string>');
    final entry = '<key>$key</key>\n\t<string>$escaped</string>';
    if (pattern.hasMatch(plist)) return plist.replaceFirst(pattern, entry);
    return _insert(plist, entry);
  }

  String _insert(String plist, String entry) {
    final idx = plist.lastIndexOf('</dict>');
    return '${plist.substring(0, idx)}\t$entry\n${plist.substring(idx)}';
  }

  String _setBlock(String plist, String key, String valueXml) {
    final pattern = RegExp(
      '<key>$key</key>\\s*(<array>.*?</array>|<true/>|<false/>)',
      dotAll: true,
    );
    final entry = '<key>$key</key>\n\t$valueXml';
    if (pattern.hasMatch(plist)) return plist.replaceFirst(pattern, entry);
    return _insert(plist, entry);
  }

  void _infoPlist() {
    var s = read(_plist);
    s = _setString(s, 'CFBundleDisplayName', cfg.defaultName);
    if (!cfg.usesAds) {
      // No ads: no AdMob id, no tracking prompt text, no SKAdNetwork ids.
      for (final key in [
        'GADApplicationIdentifier',
        'NSUserTrackingUsageDescription',
      ]) {
        s = s.replaceFirst(
          RegExp('\\s*<key>$key</key>\\s*<string>[^<]*</string>'),
          '',
        );
      }
      s = s.replaceFirst(
        RegExp(
          r'\s*<key>SKAdNetworkItems</key>\s*<array>.*?</array>',
          dotAll: true,
        ),
        '',
      );
    }
    if (cfg.usesAds) {
      s = _setString(s, 'GADApplicationIdentifier', cfg.admobIos);
      s = _setString(
        s,
        'NSUserTrackingUsageDescription',
        cfg.trackingDescription,
      );
    }
    if (cfg.locationUsage case final usage?) {
      s = _setString(s, 'NSLocationWhenInUseUsageDescription', usage);
      s = _setString(s, 'NSLocationAlwaysAndWhenInUseUsageDescription', usage);
    }
    if (cfg.motionUsage case final usage?) {
      s = _setString(s, 'NSMotionUsageDescription', usage);
    }
    s = _setBlock(s, 'ITSAppUsesNonExemptEncryption', '<false/>');
    final locales = cfg.displayName.keys
        .map((l) => '\t\t<string>$l</string>')
        .join('\n');
    s = _setBlock(s, 'CFBundleLocalizations', '<array>\n$locales\n\t</array>');
    s = _setBlock(
      s,
      'UISupportedInterfaceOrientations',
      '<array>\n\t\t<string>UIInterfaceOrientationPortrait</string>\n\t</array>',
    );
    if (cfg.usesAds) {
      // Google's network id; add the rest of Google's published SKAdNetwork
      // list (developers.google.com/admob/ios/ios14) before launch.
      s = _setBlock(
        s,
        'SKAdNetworkItems',
        '<array>\n\t\t<dict>\n\t\t\t<key>SKAdNetworkIdentifier</key>\n'
            '\t\t\t<string>cstr6suwn9.skadnetwork</string>\n\t\t</dict>\n\t</array>',
      );
    }
    write(_plist, s);
  }

  void _appDelegate() {
    var s = read(_delegate);
    if (!s.contains('UNUserNotificationCenter')) {
      s = s.replaceFirst(
        '    return super.application(application, didFinishLaunchingWithOptions: launchOptions)',
        '    // Show reminders as banners even while the app is open.\n'
            '    UNUserNotificationCenter.current().delegate = self\n'
            '    return super.application(application, didFinishLaunchingWithOptions: launchOptions)',
      );
      if (!s.contains('import UserNotifications')) {
        s = s.replaceFirst(
          'import UIKit',
          'import UIKit\nimport UserNotifications',
        );
      }
    }
    write(_delegate, s);
  }
}
