import 'package:app_core/app_core.dart';
import 'package:go_router/go_router.dart';

import 'ui/adjustments_page.dart';
import 'ui/city_picker.dart';
import 'ui/home_page.dart';
import 'ui/holy_days_page.dart';
import 'ui/home_shell.dart';
import 'ui/notifications_page.dart';
import 'ui/qibla_page.dart';
import 'ui/settings_section.dart';
import 'ui/sources_page.dart';
import 'ui/times_page.dart';
import 'ui/verses_page.dart';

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
            path: '/times',
            pageBuilder: (c, s) => fadeThroughPage(s, const TimesPage()),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/verses',
            pageBuilder: (c, s) => fadeThroughPage(s, const VersesPage()),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/settings',
            pageBuilder: (c, s) => fadeThroughPage(
              s,
              const SettingsPage(extraSections: [PrayerSettingsSection()]),
            ),
          ),
        ],
      ),
    ],
  ),
  GoRoute(
    path: '/imsakiye',
    builder: (c, s) => const TimesPage(imsakiye: true),
  ),
  GoRoute(
    path: '/city',
    pageBuilder: (c, s) => slideUpPage(s, const CityPickerPage()),
  ),
  GoRoute(
    path: '/verse/:ref',
    builder: (c, s) => VersePage(verseRef: s.pathParameters['ref']!),
  ),
  GoRoute(
    path: '/settings/notifications',
    builder: (c, s) => const NotificationsPage(),
  ),
  GoRoute(
    path: '/settings/adjustments',
    builder: (c, s) => const AdjustmentsPage(),
  ),
  GoRoute(path: '/qibla', builder: (c, s) => const QiblaPage()),
  GoRoute(path: '/holy-days', builder: (c, s) => const HolyDaysPage()),
  GoRoute(path: '/sources', builder: (c, s) => const SourcesPage()),
];
