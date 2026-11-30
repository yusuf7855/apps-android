import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/backup_page.dart';
import '../features/force_update_page.dart';
import '../features/onboarding_page.dart';
import '../features/paywall_page.dart';
import '../providers.dart';
import '../theme/tokens.dart';

/// Fade + slight scale, used for top-level screen changes.
CustomTransitionPage<void> fadeThroughPage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: Motion.normal,
      reverseTransitionDuration: Motion.normal,
      transitionsBuilder: (context, animation, secondary, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Motion.standard,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween(begin: 0.97, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );

/// Slides up like a modal (paywall, editors).
CustomTransitionPage<void> slideUpPage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      fullscreenDialog: true,
      transitionDuration: Motion.slow,
      reverseTransitionDuration: Motion.normal,
      transitionsBuilder: (context, animation, secondary, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Motion.emphasized,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
    );

class _RouterRefresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

/// Builds the app router: the app's own routes + the shared core screens.
final routerProvider = Provider<GoRouter>((ref) {
  final appRoutes = ref.watch(appRoutesProvider);
  final info = ref.watch(platformInfoProvider);
  final analytics = ref.watch(analyticsProvider);
  final refresh = _RouterRefresh();
  ref.listen(remoteConfigProvider, (_, _) => refresh.ping());

  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (ref.read(remoteConfigProvider).requiresUpdate(info)) {
        return loc == '/force-update' ? null : '/force-update';
      }
      if (loc == '/force-update') return '/';
      final kids = ref.read(appConfigProvider).kidsMode;
      if (!kids &&
          !ref.read(settingsProvider).onboardingDone &&
          loc != '/onboarding') {
        return '/onboarding';
      }
      return null;
    },
    routes: [
      ...appRoutes,
      GoRoute(
        path: '/onboarding',
        pageBuilder: (c, s) => fadeThroughPage(s, const OnboardingPage()),
      ),
      GoRoute(
        path: '/paywall',
        pageBuilder: (c, s) => slideUpPage(
          s,
          PaywallPage(source: s.uri.queryParameters['source'] ?? 'unknown'),
        ),
      ),
      GoRoute(path: '/backup', builder: (c, s) => const BackupPage()),
      GoRoute(
        path: '/force-update',
        pageBuilder: (c, s) => fadeThroughPage(s, const ForceUpdatePage()),
      ),
    ],
  );

  var lastPath = '';
  void onRoute() {
    final path = router.routerDelegate.currentConfiguration.uri.path;
    if (path.isEmpty || path == lastPath) return;
    lastPath = path;
    analytics.log('screen_view', {'screen': path});
  }

  router.routerDelegate.addListener(onRoute);
  ref.onDispose(() {
    router.routerDelegate.removeListener(onRoute);
    router.dispose();
    refresh.dispose();
  });
  return router;
});
