import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../services/reminder_scheduler.dart';
import '../state/providers.dart';
import 'habit_actions.dart';
import 'today_page.dart';

/// Bottom-navigation shell. Hosts the single banner slot (above the nav bar),
/// the add button of the Today tab and keeps the reminder sync alive.
///
/// The add button lives here, in the scaffold that shows the app's toasts
/// (check-in reset, deleted or archived habit with Undo), so a toast lifts
/// it instead of covering it, even one shown by a page that has closed.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(reminderSyncProvider);
    final l10n = AppLocalizations.of(context);
    final canAdd =
        shell.currentIndex == 0 && ref.watch(activeHabitsProvider).isNotEmpty;
    return Scaffold(
      body: shell,
      floatingActionButton: canAdd
          ? AddHabitButton(onPressed: () => startAddHabit(context, ref))
          : null,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BannerAdSlot(placement: 'home'),
          // Tab labels grow with the text size only so far ("Einstellungen"
          // would break over two lines).
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.1,
            child: NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: (i) {
                Haptics.selection();
                if (i == 0 && shell.currentIndex == 0) {
                  ref
                      .read(selectedDayProvider.notifier)
                      .select(ref.read(todayProvider));
                }
                shell.goBranch(i, initialLocation: i == shell.currentIndex);
              },
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  selectedIcon: const Icon(Icons.check_circle_rounded),
                  label: l10n.navToday,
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
        ],
      ),
    );
  }
}
