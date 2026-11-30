import 'package:app_core/app_core.dart';
import 'package:go_router/go_router.dart';

import 'data/models.dart';
import 'ui/budget_settings_section.dart';
import 'ui/categories.dart';
import 'ui/entry_page.dart';
import 'ui/home_page.dart';
import 'ui/home_shell.dart';
import 'ui/stats_page.dart';

final budgetRoutes = <RouteBase>[
  StatefulShellRoute.indexedStack(
    builder: (context, state, shell) => HomeShell(shell: shell),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (c, s) => fadeThroughPage(s, const HomePage()),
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
            path: '/categories',
            pageBuilder: (c, s) => fadeThroughPage(s, const CategoriesPage()),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/settings',
            pageBuilder: (c, s) => fadeThroughPage(
              s,
              const SettingsPage(extraSections: [BudgetSettingsSection()]),
            ),
          ),
        ],
      ),
    ],
  ),
  // `/entry/new` must come before `/entry/:id`.
  GoRoute(
    path: '/entry/new',
    pageBuilder: (c, s) => slideUpPage(
      s,
      EntryPage(
        kind: s.uri.queryParameters['kind'] == EntryKind.income.name
            ? EntryKind.income
            : EntryKind.expense,
      ),
    ),
  ),
  GoRoute(
    path: '/entry/:id',
    pageBuilder: (c, s) =>
        slideUpPage(s, EntryPage(entryId: s.pathParameters['id'])),
  ),
];
