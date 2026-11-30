import 'package:app_core/app_core.dart';
import 'package:go_router/go_router.dart';

import 'ui/calendar_page.dart';
import 'ui/home_shell.dart';
import 'ui/insights_page.dart';
import 'ui/mood_settings_section.dart';
import 'ui/today_page.dart';

final moodRoutes = <RouteBase>[
  StatefulShellRoute.indexedStack(
    builder: (context, state, shell) => HomeShell(shell: shell),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (c, s) => fadeThroughPage(s, const TodayPage()),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/calendar',
            pageBuilder: (c, s) => fadeThroughPage(s, const CalendarPage()),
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
              const SettingsPage(extraSections: [MoodSettingsSection()]),
            ),
          ),
        ],
      ),
    ],
  ),
];
