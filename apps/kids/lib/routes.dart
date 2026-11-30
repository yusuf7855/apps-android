import 'package:app_core/app_core.dart';
import 'package:go_router/go_router.dart';

import 'ui/balloon_page.dart';
import 'ui/count_page.dart';
import 'ui/feed_page.dart';
import 'ui/hub_page.dart';
import 'ui/memory_page.dart';
import 'ui/parents.dart';

final kidsRoutes = <RouteBase>[
  GoRoute(
    path: '/',
    pageBuilder: (c, s) => fadeThroughPage(s, const HubPage()),
  ),
  GoRoute(
    path: '/memory',
    pageBuilder: (c, s) => fadeThroughPage(s, const MemoryPage()),
  ),
  GoRoute(
    path: '/balloons',
    pageBuilder: (c, s) => fadeThroughPage(s, const BalloonPage()),
  ),
  GoRoute(
    path: '/count',
    pageBuilder: (c, s) => fadeThroughPage(s, const CountPage()),
  ),
  GoRoute(
    path: '/feed',
    pageBuilder: (c, s) => fadeThroughPage(s, const FeedPage()),
  ),
  GoRoute(path: '/parents', builder: (c, s) => const ParentsPage()),
];
