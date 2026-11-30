import 'package:app_core/app_core.dart';
import 'package:go_router/go_router.dart';

import 'ui/counter_page.dart';
import 'ui/dhikr_page.dart';
import 'ui/guided_page.dart';
import 'ui/home_shell.dart';
import 'ui/palette_theme.dart';
import 'ui/settings_section.dart';
import 'ui/stats_page.dart';
import 'ui/themes_page.dart';

final tesbihRoutes = <RouteBase>[
  StatefulShellRoute.indexedStack(
    builder: (context, state, shell) =>
        PaletteTheme(child: HomeShell(shell: shell)),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (c, s) => fadeThroughPage(s, const CounterPage()),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/dhikr',
            pageBuilder: (c, s) => fadeThroughPage(s, const DhikrPage()),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/stats',
            pageBuilder: (c, s) => fadeThroughPage(s, const StatsPage()),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/settings',
            pageBuilder: (c, s) => fadeThroughPage(
              s,
              const SettingsPage(extraSections: [TesbihSettingsSection()]),
            ),
          ),
        ],
      ),
    ],
  ),
  GoRoute(
    path: '/tesbihat',
    pageBuilder: (c, s) =>
        slideUpPage(s, const PaletteTheme(child: GuidedPage())),
  ),
  GoRoute(
    path: '/themes',
    pageBuilder: (c, s) =>
        fadeThroughPage(s, const PaletteTheme(child: ThemesPage())),
  ),
];
