import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/habit.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';

Future<void> showReorderHabitsSheet(BuildContext context) =>
    showAppSheet<void>(context, builder: (_) => const ReorderHabitsSheet());

/// Drag-to-reorder list of the active habits. Every drop is saved right
/// away, so closing the sheet never loses the new order.
class ReorderHabitsSheet extends ConsumerStatefulWidget {
  const ReorderHabitsSheet({super.key});

  @override
  ConsumerState<ReorderHabitsSheet> createState() => _ReorderHabitsSheetState();
}

class _ReorderHabitsSheetState extends ConsumerState<ReorderHabitsSheet> {
  late final List<Habit> _habits = [...ref.read(activeHabitsProvider)];

  void _onReorder(int oldIndex, int newIndex) {
    if (oldIndex == newIndex) return;
    setState(() => _habits.insert(newIndex, _habits.removeAt(oldIndex)));
    Haptics.selection();
    ref.track('habits_reordered', {'count': _habits.length});
    // Archived habits go last so every habit keeps a unique position.
    unawaited(
      ref.read(habitRepositoryProvider).reorder([
        ..._habits,
        ...ref.read(archivedHabitsProvider),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.reorderHabits, style: theme.textTheme.titleLarge),
                  const Gap(Space.xxs),
                  Text(
                    l10n.reorderHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Gap(Space.md),
            Flexible(
              child: ReorderableListView.builder(
                shrinkWrap: true,
                buildDefaultDragHandles: false,
                itemCount: _habits.length,
                onReorderStart: (_) => Haptics.medium(),
                onReorderItem: _onReorder,
                proxyDecorator: (child, _, animation) => AnimatedBuilder(
                  animation: animation,
                  builder: (context, child) => Transform.scale(
                    scale:
                        1 + 0.03 * Motion.standard.transform(animation.value),
                    child: child,
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: child,
                  ),
                ),
                itemBuilder: (context, i) => _ReorderTile(
                  key: ValueKey(_habits[i].id),
                  habit: _habits[i],
                  index: i,
                ),
              ),
            ),
            const Gap(Space.lg),
            GradientButton(
              label: core.commonDone,
              icon: Icons.check_rounded,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReorderTile extends StatelessWidget {
  const _ReorderTile({super.key, required this.habit, required this.index});

  final Habit habit;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xxs),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(
          Space.sm,
          Space.xs,
          Space.xxs,
          Space.xs,
        ),
        child: Row(
          children: [
            IconBubble(emoji: habit.emoji, color: Color(habit.color), size: 40),
            const Gap(Space.sm),
            Expanded(
              child: Text(
                habit.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
            ),
            ReorderableDragStartListener(
              index: index,
              child: Padding(
                padding: const EdgeInsets.all(Space.sm),
                child: Icon(
                  Icons.drag_handle_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
