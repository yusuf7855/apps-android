import 'package:app_core/app_core.dart';
import 'package:go_router/go_router.dart';

import 'ui/focus_settings_section.dart';
import 'ui/history_page.dart';
import 'ui/home_shell.dart';
import 'ui/stats_page.dart';
import 'ui/timer_page.dart';

final focusRoutes = <RouteBase>[
  StatefulShellRoute.indexedStack(
    builder: (context, state, shell) => HomeShell(shell: shell),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (c, s) => fadeThroughPage(s, const TimerPage()),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/history',
            pageBuilder: (c, s) => fadeThroughPage(s, const HistoryPage()),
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
              const SettingsPage(extraSections: [FocusSettingsSection()]),
            ),
          ),
        ],
      ),
    ],
  ),
];
