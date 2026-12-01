import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../l10n/gen/core_localizations.dart';
import '../providers.dart';
import '../theme/app_theme.dart';
import 'router.dart';

/// Root widget shared by every app: theme, localization, routing and app
/// lifecycle (sessions, analytics flush, ads, remote config refresh).
class FactoryApp extends ConsumerStatefulWidget {
  const FactoryApp({super.key, this.localizationsDelegates = const []});

  /// The app's own generated localization delegates.
  final List<LocalizationsDelegate<Object?>> localizationsDelegates;

  /// [AppConfig.supportedLocales] that all of the app's delegates support.
  ///
  /// The core default lists every language core is translated into; an app
  /// with fewer ARB files would otherwise resolve to a locale its
  /// `AppLocalizations` cannot load.
  List<Locale> effectiveLocales(AppConfig config) {
    final locales = [
      for (final locale in config.supportedLocales)
        if (localizationsDelegates.every((d) => d.isSupported(locale))) locale,
    ];
    return locales.isEmpty ? config.supportedLocales : locales;
  }

  @override
  ConsumerState<FactoryApp> createState() => _FactoryAppState();
}

class _FactoryAppState extends ConsumerState<FactoryApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _afterFirstFrame());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _afterFirstFrame() {
    unawaited(ref.read(remoteConfigServiceProvider).refresh());
    unawaited(ref.read(notificationServiceProvider).initialize());
    // Consent + ads start after onboarding so the first impression is the
    // product, not a consent dialog.
    if (ref.read(settingsProvider).onboardingDone) {
      unawaited(ref.read(adsServiceProvider).initialize());
      _maybeShowLaunchPaywall();
    }
    ref.listenManual(settingsProvider.select((s) => s.onboardingDone), (
      previous,
      done,
    ) {
      if (done && previous == false) {
        unawaited(ref.read(adsServiceProvider).initialize());
      }
    });
  }

  void _maybeShowLaunchPaywall() {
    if (ref.read(appConfigProvider).kidsMode) return;
    final every = ref.read(remoteConfigProvider).paywallLaunchEveryNSessions;
    final sessions = ref.read(sessionTrackerProvider).sessionCount;
    if (every <= 0 || sessions <= 1 || sessions % every != 0) return;
    if (ref.read(premiumProvider)) return;
    if (!ref.read(premiumAvailableProvider)) return;
    if (!ref.read(purchaseServiceProvider).isAvailable) return;
    ref.read(routerProvider).push('/paywall?source=launch');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final session = ref.read(sessionTrackerProvider);
    switch (state) {
      case AppLifecycleState.paused:
        session.onBackground();
        unawaited(ref.read(analyticsProvider).flush());
      case AppLifecycleState.resumed:
        unawaited(_onResume());
      default:
        break;
    }
  }

  Future<void> _onResume() async {
    final result = await ref.read(sessionTrackerProvider).onForeground();
    if (result.newSession) {
      ref.track('session_start', {
        'session': ref.read(sessionTrackerProvider).sessionCount,
      });
    }
    // Short trips (share sheet, store purchase sheet, notification shade)
    // must not trigger an app-open ad.
    if (result.away >= const Duration(seconds: 30)) {
      unawaited(ref.read(adsServiceProvider).onAppForeground());
    }
    unawaited(ref.read(remoteConfigServiceProvider).refresh());
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(appConfigProvider);
    final settings = ref.watch(settingsProvider);
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: config.appName,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(
        seed: config.seedColor,
        gradient: config.gradient,
        brightness: Brightness.light,
        fontFamily: config.fontFamily ?? kFontFamily,
      ),
      darkTheme: buildAppTheme(
        seed: config.seedColor,
        gradient: config.gradient,
        brightness: Brightness.dark,
        fontFamily: config.fontFamily ?? kFontFamily,
      ),
      themeMode: settings.themeMode,
      themeAnimationDuration: const Duration(milliseconds: 350),
      locale: ref.watch(preferredLocaleProvider),
      supportedLocales: widget.effectiveLocales(config),
      localizationsDelegates: [
        ...widget.localizationsDelegates,
        CoreLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: router,
      builder: (context, child) {
        final l10n = CoreLocalizations.of(context);
        ref
            .read(notificationServiceProvider)
            .setChannelLabels(
              name: l10n.notificationsChannelName,
              description: l10n.notificationsChannelDescription,
            );
        // Respect large accessibility text, but cap it so layouts hold.
        final media = MediaQuery.of(context);
        final dark = Theme.of(context).brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
              .copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: Colors.transparent,
                systemNavigationBarContrastEnforced: false,
              ),
          child: MediaQuery(
            data: media.copyWith(
              textScaler: media.textScaler.clamp(maxScaleFactor: 1.35),
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
