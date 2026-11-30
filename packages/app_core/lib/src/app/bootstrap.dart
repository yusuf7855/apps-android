import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../core_services.dart';
import '../providers.dart';
import '../services/ads/ads_service.dart';
import 'factory_app.dart';

/// Entry point for every portfolio app:
///
/// ```dart
/// void main() => runFactoryApp(
///   config: habitConfig,
///   routes: habitRoutes,
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
/// );
/// ```
Future<void> runFactoryApp({
  required AppConfig config,
  required List<RouteBase> routes,
  List<LocalizationsDelegate<Object?>> localizationsDelegates = const [],
  List<Override> overrides = const [],
  Future<void> Function(CoreServices services)? onServicesReady,
  AdsBuilder? adsBuilder,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  // Draw behind the system bars (required look on Android 15+); FactoryApp
  // keeps the bar icons readable for the current theme.
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  // Phones: portrait only (layouts are designed for it). Tablets: free.
  final view = PlatformDispatcher.instance.views.firstOrNull;
  if (view != null &&
      view.physicalSize.shortestSide / view.devicePixelRatio < 600) {
    unawaited(
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
    );
  }
  final services = await CoreServices.create(config, adsBuilder: adsBuilder);
  await onServicesReady?.call(services);

  void report(Object error, StackTrace? stack, {required bool fatal}) {
    final text = error.toString();
    unawaited(
      services.analytics.log('app_error', {
        'type': error.runtimeType.toString(),
        'message': text.length > 100 ? text.substring(0, 100) : text,
        'fatal': fatal,
      }),
    );
  }

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    report(details.exception, details.stack, fatal: false);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) debugPrint('Uncaught: $error\n$stack');
    report(error, stack, fatal: true);
    return true;
  };

  runApp(
    ProviderScope(
      overrides: [
        ...services.overrides,
        appRoutesProvider.overrideWithValue(routes),
        ...overrides,
      ],
      child: FactoryApp(localizationsDelegates: localizationsDelegates),
    ),
  );
}
