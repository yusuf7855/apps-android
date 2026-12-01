import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../services/budget_reminders.dart';

/// Branch index of the stats tab.
const kStatsTab = 1;

/// Tabs and the banner. Leaving the stats is the app's natural break: an
/// interstitial may show there (if the ad policy allows; never for
/// premium, never after saving an expense).
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _select(WidgetRef ref, int index) {
    Haptics.selection();
    final from = shell.currentIndex;
    if (index == kStatsTab && from != kStatsTab) ref.track('stats_open');
    if (from == kStatsTab && index != kStatsTab) {
      unawaited(ref.read(adsServiceProvider).onAction('stats_leave'));
    }
    shell.goBranch(index, initialLocation: index == from);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(budgetReminderSyncProvider);
    ref.watch(reminderAfterOnboardingProvider);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BannerAdSlot(placement: 'home'),
          // Tab labels grow with the text size only so far: past that
          // "Kategoriler" broke over two lines and out of the bar.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.1,
            child: NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: (i) => _select(ref, i),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.account_balance_wallet_outlined),
                  selectedIcon: const Icon(
                    Icons.account_balance_wallet_rounded,
                  ),
                  label: l10n.navHome,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.insights_outlined),
                  selectedIcon: const Icon(Icons.insights_rounded),
                  label: l10n.navStats,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.category_outlined),
                  selectedIcon: const Icon(Icons.category_rounded),
                  label: l10n.navCategories,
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
