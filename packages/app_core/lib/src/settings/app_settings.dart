import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers.dart';
import '../storage/kv_store.dart';
import '../utils/haptics.dart';

@immutable
class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.localeCode,
    required this.onboardingDone,
    required this.analyticsEnabled,
    required this.hapticsEnabled,
  });

  factory AppSettings.fromKv(KvStore kv) => AppSettings(
    themeMode: ThemeMode.values.firstWhere(
      (m) => m.name == kv.getString(_kTheme),
      orElse: () => ThemeMode.system,
    ),
    localeCode: kv.getString(_kLocale),
    onboardingDone: kv.getBool(_kOnboarding),
    analyticsEnabled: kv.getBool(_kAnalytics, fallback: true),
    hapticsEnabled: kv.getBool(_kHaptics, fallback: true),
  );

  final ThemeMode themeMode;

  /// `null` follows the device language.
  final String? localeCode;
  final bool onboardingDone;
  final bool analyticsEnabled;
  final bool hapticsEnabled;

  Locale? get locale => localeCode == null ? null : Locale(localeCode!);

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? Function()? localeCode,
    bool? onboardingDone,
    bool? analyticsEnabled,
    bool? hapticsEnabled,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    localeCode: localeCode != null ? localeCode() : this.localeCode,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
    hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
  );
}

const _kTheme = 'settings_theme';
const _kLocale = 'settings_locale';
const _kOnboarding = 'settings_onboarding_done';
const _kAnalytics = 'settings_analytics';
const _kHaptics = 'settings_haptics';

/// Reads the analytics opt-in without going through Riverpod (used by the
/// analytics service itself).
bool analyticsEnabledIn(KvStore kv) => kv.getBool(_kAnalytics, fallback: true);

class SettingsNotifier extends Notifier<AppSettings> {
  KvStore get _kv => ref.read(kvStoreProvider);

  @override
  AppSettings build() {
    final s = AppSettings.fromKv(ref.watch(kvStoreProvider));
    Haptics.enabled = s.hapticsEnabled;
    return s;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _kv.set(_kTheme, mode.name);
  }

  Future<void> setLocale(String? code) async {
    state = state.copyWith(localeCode: () => code);
    await _kv.set(_kLocale, code);
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingDone: true);
    await _kv.set(_kOnboarding, true);
  }

  Future<void> setAnalyticsEnabled(bool value) async {
    state = state.copyWith(analyticsEnabled: value);
    await _kv.set(_kAnalytics, value);
  }

  Future<void> setHapticsEnabled(bool value) async {
    Haptics.enabled = value;
    state = state.copyWith(hapticsEnabled: value);
    await _kv.set(_kHaptics, value);
  }
}
