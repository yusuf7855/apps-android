import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../services/notification_sync.dart';
import '../state/providers.dart';

/// Tabs, the notification sync and what a tapped notification opens. No
/// banner here: ads only sit at the bottom of secondary pages, never under
/// the countdown.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  StreamSubscription<String>? _taps;

  @override
  void initState() {
    super.initState();
    final notifications = ref.read(notificationServiceProvider);
    _taps = notifications.taps.listen(_open);
    unawaited(notifications.takeLaunchPayload().then((p) => _open(p)));
  }

  @override
  void dispose() {
    unawaited(_taps?.cancel());
    super.dispose();
  }

  void _open(String? payload) {
    if (payload == null || !mounted) return;
    ref.track('notification_open', {'kind': payload.split(':').first});
    if (payload.startsWith('verse:')) {
      unawaited(context.push('/verse/${payload.substring(6)}'));
    } else if (payload.startsWith('holy:')) {
      unawaited(context.push('/holy-days'));
    } else {
      widget.shell.goBranch(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(notificationSyncProvider);
    final l10n = AppLocalizations.of(context);
    final shell = widget.shell;
    final hasPlace = ref.watch(calculatorProvider) != null;
    return Scaffold(
      body: shell,
      bottomNavigationBar: !hasPlace
          ? null
          : NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: (i) {
                Haptics.selection();
                shell.goBranch(i, initialLocation: i == shell.currentIndex);
              },
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.wb_twilight_outlined),
                  selectedIcon: const Icon(Icons.wb_twilight_rounded),
                  label: l10n.navToday,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.calendar_month_outlined),
                  selectedIcon: const Icon(Icons.calendar_month_rounded),
                  label: l10n.navTimes,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.auto_stories_outlined),
                  selectedIcon: const Icon(Icons.auto_stories_rounded),
                  label: l10n.navVerses,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings_rounded),
                  label: l10n.navSettings,
                ),
              ],
            ),
    );
  }
}
