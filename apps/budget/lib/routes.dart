import 'package:app_core/app_core.dart';
import 'package:go_router/go_router.dart';

import 'ui/home_page.dart';
import 'ui/home_shell.dart';

final appRoutes = <RouteBase>[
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
            path: '/settings',
            pageBuilder: (c, s) => fadeThroughPage(s, const SettingsPage()),
          ),
        ],
      ),
    ],
  ),
];
