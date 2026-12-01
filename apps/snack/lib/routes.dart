import 'package:app_core/app_core.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'game/progress.dart';
import 'ui/home_page.dart';
import 'ui/map_page.dart';
import 'ui/parents.dart';
import 'ui/play_page.dart';

final snackRoutes = <RouteBase>[
  GoRoute(
    path: '/',
    pageBuilder: (c, s) => fadeThroughPage(s, const HomePage()),
  ),
  GoRoute(
    path: '/map',
    pageBuilder: (c, s) {
      final w = int.tryParse(s.uri.queryParameters['world'] ?? '');
      return fadeThroughPage(
        s,
        MapPage(world: w == null ? null : (w - 1).clamp(0, 2)),
      );
    },
  ),
  GoRoute(
    path: '/play/:id',
    pageBuilder: (c, s) {
      final level = parseLevelId(s.pathParameters['id'] ?? '');
      if (level == null) return fadeThroughPage(s, const MapPage());
      return fadeThroughPage(
        s,
        PlayPage(
          key: ValueKey(s.pathParameters['id']),
          world: level.world,
          index: level.index,
          // Demo/screenshot builds can replay a level's own solution,
          // starting some seconds in (?demo=1&t=3.5).
          autoplay: Env.isDemo && s.uri.queryParameters['demo'] == '1',
          skipTo: Env.isDemo
              ? double.tryParse(s.uri.queryParameters['t'] ?? '') ?? 0
              : 0,
        ),
      );
    },
  ),
  GoRoute(path: '/parents', builder: (c, s) => const ParentsPage()),
];
