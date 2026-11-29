import 'package:app_core/app_core.dart';
import 'package:go_router/go_router.dart';

import 'ui/habit_detail_page.dart';
import 'ui/habit_editor_page.dart';
import 'ui/habit_settings_section.dart';
import 'ui/home_shell.dart';
import 'ui/stats_page.dart';
import 'ui/today_page.dart';

final habitRoutes = <RouteBase>[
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
              const SettingsPage(extraSections: [HabitSettingsSection()]),
            ),
          ),
        ],
      ),
    ],
  ),
  // `/habit/new` must come before `/habit/:id`.
  GoRoute(
    path: '/habit/new',
    pageBuilder: (c, s) => slideUpPage(s, const HabitEditorPage()),
  ),
  GoRoute(
    path: '/habit/:id',
    builder: (c, s) => HabitDetailPage(habitId: s.pathParameters['id']!),
  ),
  GoRoute(
    path: '/habit/:id/edit',
    pageBuilder: (c, s) =>
        slideUpPage(s, HabitEditorPage(habitId: s.pathParameters['id'])),
  ),
];
