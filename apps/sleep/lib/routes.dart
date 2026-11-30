import 'package:app_core/app_core.dart';
import 'package:go_router/go_router.dart';

import 'ui/history_page.dart';
import 'ui/home_shell.dart';
import 'ui/insights_page.dart';
import 'ui/sleep_settings_section.dart';
import 'ui/tonight_page.dart';

final sleepRoutes = <RouteBase>[
  StatefulShellRoute.indexedStack(
    builder: (context, state, shell) => HomeShell(shell: shell),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (c, s) => fadeThroughPage(s, const TonightPage()),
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
            path: '/insights',
            pageBuilder: (c, s) => fadeThroughPage(s, const InsightsPage()),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/settings',
            pageBuilder: (c, s) => fadeThroughPage(
              s,
              const SettingsPage(extraSections: [SleepSettingsSection()]),
            ),
          ),
        ],
      ),
    ],
  ),
];
