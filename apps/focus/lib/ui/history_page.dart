import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';
import 'session_sheet.dart';
import 'widgets.dart';

/// Every session (never locked), newest first and grouped by day: tap one
/// to edit or delete it, or add one you did away from the phone.
class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sessions = ref.watch(allSessionsProvider);
    final days = ref.watch(daysProvider);
    final labels = ref.watch(labelsByIdProvider);
    final goal = ref.watch(profileProvider).dailyGoal;
    final today = ref.watch(todayProvider);

    // Day headers and sessions in one lazy list.
    final items = <Object>[];
    String? day;
    for (final s in sessions) {
      if (s.dayKey != day) {
        day = s.dayKey;
        items.add(days[day]!);
      }
      items.add(s);
    }

    return AppPage(
      title: l10n.historyTitle,
      actions: [
        IconButton.filledTonal(
          tooltip: l10n.addSession,
          onPressed: () => addSession(context, ref),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
      slivers: [
        if (sessions.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              emoji: '⏱️',
              title: l10n.emptyHistoryTitle,
              message: l10n.emptyHistoryBody,
              actionLabel: l10n.addSession,
              onAction: () => addSession(context, ref),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            sliver: SliverList.builder(
              itemCount: items.length,
              itemBuilder: (context, i) {
                final item = items[i];
                if (item is FocusDay) {
                  return _DayHeader(
                    key: ValueKey(item.key),
                    day: item,
                    today: today,
                    goal: goal,
                  );
                }
                final s = item as FocusSession;
                return Padding(
                  padding: const EdgeInsets.only(bottom: Space.xs),
                  child: SessionTile(
                    key: ValueKey(s.id),
                    session: s,
                    label: labels[s.labelId],
                    onTap: () => editSession(context, ref, s),
                  ),
                ).animate().fadeIn(delay: Motion.stagger * i.clamp(0, 8));
              },
            ),
          ),
      ],
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({
    super.key,
    required this.day,
    required this.today,
    required this.goal,
  });

  final FocusDay day;
  final DateTime today;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final back = Dates.daysBetween(day.day, today);
    final name = switch (back) {
      0 => l10n.today,
      1 => l10n.yesterday,
      _ => DateFormat.MMMEd(localeTag(context)).format(day.day),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.xxs,
        Space.lg,
        Space.xxs,
        Space.xs,
      ),
      // Name left, summary right; the summary drops below on narrow
      // screens or with large text.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: Space.sm,
        runSpacing: 2,
        children: [
          Text(name, style: theme.textTheme.titleMedium),
          Text.rich(
            TextSpan(
              children: [
                if (day.metGoal(goal)) ...[
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: brand.success,
                    ),
                  ),
                  const TextSpan(text: ' '),
                ],
                TextSpan(
                  text:
                      '${l10n.sessions(day.completed)} · '
                      '${formatDuration(l10n, day.focused)}',
                ),
              ],
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
