import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../services/reminders.dart';
import '../state/providers.dart';

/// Tabs. No banner here: ads live only on the dhikr list and the stats,
/// never next to the counter, and there are no full-screen ads at all.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(flushOnPauseProvider);
    ref.watch(reminderSyncProvider);
    ref.watch(reminderAfterOnboardingProvider);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      // Tab labels grow with the text size only so far ("İstatistik"
      // would break over two lines).
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.1,
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) {
            Haptics.selection();
            shell.goBranch(i, initialLocation: i == shell.currentIndex);
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.radio_button_unchecked_rounded),
              selectedIcon: const Icon(Icons.adjust_rounded),
              label: l10n.navCounter,
            ),
            NavigationDestination(
              icon: const Icon(Icons.format_list_bulleted_rounded),
              selectedIcon: const Icon(Icons.view_list_rounded),
              label: l10n.navDhikr,
            ),
            NavigationDestination(
              icon: const Icon(Icons.insights_outlined),
              selectedIcon: const Icon(Icons.insights_rounded),
              label: l10n.navStats,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings_rounded),
              label: l10n.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
