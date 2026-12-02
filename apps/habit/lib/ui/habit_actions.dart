import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/habit.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';

String formatPercent(BuildContext context, double ratio) =>
    NumberFormat.percentPattern(Localizations.localeOf(context).toLanguageTag())
        .format(ratio);

/// A count with the language's grouping (`1.234` in Turkish).
String formatCount(BuildContext context, num value) =>
    NumberFormat.decimalPattern(Localizations.localeOf(context).toLanguageTag())
        .format(value.round());

/// Opens the editor, or the limit sheet when the free plan is full.
Future<void> startAddHabit(BuildContext context, WidgetRef ref) async {
  final limit = ref.read(habitLimitProvider);
  final active = ref.read(activeHabitsProvider).length;
  if (limit != null && active >= limit) {
    ref.track('habit_limit_reached', {'limit': limit});
    final unlocked = await showAppSheet<bool>(
      context,
      builder: (_) => _LimitSheet(limit: limit),
    );
    if (unlocked != true || !context.mounted) return;
  }
  await context.push('/habit/new');
}

class _LimitSheet extends ConsumerStatefulWidget {
  const _LimitSheet({required this.limit});

  final int limit;

  @override
  ConsumerState<_LimitSheet> createState() => _LimitSheetState();
}

class _LimitSheetState extends ConsumerState<_LimitSheet> {
  bool _loadingAd = false;

  Future<void> _watchAd() async {
    final core = CoreLocalizations.of(context);
    final l10n = AppLocalizations.of(context);
    setState(() => _loadingAd = true);
    final earned = await ref
        .read(adsServiceProvider)
        .showRewarded('habit_slot');
    if (!mounted) return;
    setState(() => _loadingAd = false);
    if (!earned) {
      showToast(context, core.adsNotReady);
      return;
    }
    await ref.read(bonusSlotsProvider.notifier).add();
    ref.track('rewarded_slot_earned');
    if (!mounted) return;
    showToast(context, l10n.slotUnlocked, icon: Icons.lock_open_rounded);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final canEarn = ref.watch(bonusSlotsProvider) < BonusSlotsNotifier.max;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🚀', style: TextStyle(fontSize: 56)),
            const Gap(Space.md),
            Text(
              l10n.limitTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const Gap(Space.xs),
            Text(
              l10n.limitBody(widget.limit),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Gap(Space.xl),
            GradientButton(
              label: l10n.limitPremium,
              icon: Icons.workspace_premium_rounded,
              onPressed: () {
                Navigator.of(context).pop(false);
                context.push('/paywall?source=habit_limit');
              },
            ),
            if (canEarn) ...[
              const Gap(Space.sm),
              OutlinedButton.icon(
                onPressed: _loadingAd ? null : _watchAd,
                icon: _loadingAd
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.play_circle_rounded),
                label: Text(l10n.limitWatchAd),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Long-press menu on a habit.
Future<void> showHabitActions(
  BuildContext context,
  WidgetRef ref,
  Habit habit,
) async {
  final l10n = AppLocalizations.of(context);
  final core = CoreLocalizations.of(context);
  final action = await showAppSheet<String>(
    context,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: IconBubble(
                emoji: habit.emoji,
                color: Color(habit.color),
                size: 40,
              ),
              title: Text(habit.name, style: Theme.of(c).textTheme.titleMedium),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.insights_rounded),
              title: Text(l10n.details),
              onTap: () => Navigator.of(c).pop('details'),
            ),
            ListTile(
              leading: const Icon(Icons.edit_rounded),
              title: Text(core.commonEdit),
              onTap: () => Navigator.of(c).pop('edit'),
            ),
            ListTile(
              leading: const Icon(Icons.archive_rounded),
              title: Text(l10n.archive),
              onTap: () => Navigator.of(c).pop('archive'),
            ),
            ListTile(
              leading: Icon(
                Icons.delete_rounded,
                color: Theme.of(c).colorScheme.error,
              ),
              title: Text(
                l10n.deleteHabit,
                style: TextStyle(color: Theme.of(c).colorScheme.error),
              ),
              onTap: () => Navigator.of(c).pop('delete'),
            ),
          ],
        ),
      ),
    ),
  );
  if (!context.mounted || action == null) return;
  switch (action) {
    case 'details':
      await context.push('/habit/${habit.id}');
    case 'edit':
      await context.push('/habit/${habit.id}/edit');
    case 'archive':
      await archiveHabit(context, ref, habit);
    case 'delete':
      await confirmDeleteHabit(context, ref, habit);
  }
}

/// A toast with Undo. It goes to the app-wide messenger, so it stays on
/// screen when the page that showed it closes (the shell lifts the add
/// button above it).
void showUndoToast(
  ScaffoldMessengerState messenger, {
  required String message,
  required String undoLabel,
  required VoidCallback onUndo,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(label: undoLabel, onPressed: onUndo),
      ),
    );
}

/// Archives [habit] (it leaves Today and Stats, its history stays) and
/// offers Undo.
Future<void> archiveHabit(
  BuildContext context,
  WidgetRef ref,
  Habit habit,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final repo = ref.read(habitRepositoryProvider);
  await repo.save(habit.copyWith(archived: true));
  ref.track('habit_archived');
  showUndoToast(
    messenger,
    message: l10n.habitArchived,
    undoLabel: l10n.undo,
    onUndo: () => unawaited(repo.save(habit.copyWith(archived: false))),
  );
}

Future<bool> confirmDeleteHabit(
  BuildContext context,
  WidgetRef ref,
  Habit habit,
) async {
  final l10n = AppLocalizations.of(context);
  final core = CoreLocalizations.of(context);
  final ok = await showConfirmDialog(
    context,
    title: l10n.deleteHabit,
    message: l10n.deleteConfirm,
    confirmLabel: core.commonDelete,
    destructive: true,
  );
  if (!ok || !context.mounted) return false;
  final messenger = ScaffoldMessenger.of(context);
  final repo = ref.read(habitRepositoryProvider);
  // Kept for Undo: the habit and every check-in it had.
  final counts = {...?ref.read(habitLogsProvider).value?[habit.id]};
  // Read now: the page (and its ref) may be gone when Undo is tapped.
  final analytics = ref.read(analyticsProvider);
  await repo.delete(habit.id);
  ref.track('habit_deleted');
  showUndoToast(
    messenger,
    message: l10n.habitDeleted,
    undoLabel: l10n.undo,
    onUndo: () {
      unawaited(analytics.log('habit_delete_undone', const {}));
      unawaited(repo.restore(habit, counts));
    },
  );
  return true;
}
