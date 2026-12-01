import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/dhikr.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';
import 'sheets.dart';
import 'widgets.dart';

/// Every dhikr: the after-prayer tesbihat, the Ramadan suggestion (in
/// Ramadan), the presets and the user's own. Tapping one counts it.
class DhikrPage extends StatelessWidget {
  const DhikrPage({super.key});

  // Toasts from this page show in its own Scaffold (above the banner),
  // never over the counter.
  @override
  Widget build(BuildContext context) =>
      const ScaffoldMessenger(child: _DhikrBody());
}

class _DhikrBody extends ConsumerWidget {
  const _DhikrBody();

  void _count(BuildContext context, WidgetRef ref, Dhikr d) {
    ref.read(counterProvider.notifier).select(d.id);
    context.go('/');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final custom = ref.watch(customDhikrProvider);
    final ramadan = ref.watch(ramadanDayProvider);
    final premium = ref.watch(premiumUnlockedProvider);
    final free = ref.watch(freeCustomDhikrProvider);
    final left = (free - custom.length).clamp(0, free);

    Widget tile(Dhikr d, int i) => Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: _DhikrTile(
        key: ValueKey(d.id),
        dhikr: d,
        onTap: () => _count(context, ref, d),
        onEdit: d.isCustom
            ? () => openDhikrEditor(context, ref, dhikr: d)
            : null,
      ).animate().fadeIn(delay: Motion.stagger * i.clamp(0, 8)),
    );

    return AppPage(
      title: l10n.dhikrTitle,
      bottom: const BannerAdSlot(placement: 'dhikr'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          // One box: a few cards of changing heights (lazy slivers would
          // keep correcting the scroll position).
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Gap(Space.xs),
                if (ramadan != null) ...[
                  _RamadanCard(
                    onCount: () {
                      ref.track('ramadan_dhikr');
                      _count(context, ref, kPresetsById[kAfw]!);
                    },
                  ),
                  const Gap(Space.sm),
                ],
                const _GuidedCard(),
                SectionHeader(l10n.presetsSection),
                for (final (i, d) in kPresets.indexed) tile(d, i),
                SectionHeader(l10n.customSection),
                if (custom.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.sm),
                    child: Text(
                      l10n.customEmptyBody,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                for (final (i, d) in custom.indexed) tile(d, i),
                const Gap(Space.xs),
                SoftButton(
                  key: const ValueKey('add-custom'),
                  label: l10n.addCustom,
                  icon: Icons.add_rounded,
                  onPressed: () => openDhikrEditor(context, ref),
                ),
                if (!premium) ...[
                  const Gap(Space.xs),
                  Text(
                    l10n.customFreeLeft(left),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A dhikr: its name and meaning, its Arabic, its target and today's
/// count; marked while it is the one being counted.
class _DhikrTile extends ConsumerWidget {
  const _DhikrTile({
    super.key,
    required this.dhikr,
    required this.onTap,
    this.onEdit,
  });

  final Dhikr dhikr;
  final VoidCallback onTap;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final active =
        ref.watch(counterProvider.select((s) => s.activeId)) == dhikr.id;
    final target = ref.watch(targetProvider(dhikr.id));
    final todayKey = Dates.dayKey(ref.watch(todayProvider));
    final today = ref.watch(
      daysProvider.select((d) => d[todayKey]?.counts[dhikr.id] ?? 0),
    );
    final meaning = dhikrMeaning(l10n, dhikr);
    final scheme = theme.colorScheme;
    return AppCard(
      onTap: onTap,
      onLongPress: onEdit,
      semanticLabel: dhikrName(l10n, dhikr),
      color: active ? scheme.primary.withValues(alpha: 0.08) : null,
      padding: const EdgeInsets.fromLTRB(
        Space.md,
        Space.sm,
        Space.sm,
        Space.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (dhikr.hasArabic)
                  SizedBox(
                    width: double.infinity,
                    child: ArabicText(
                      dhikr.arabic!,
                      size: 22,
                      maxLines: 2,
                      align: TextAlign.right,
                    ),
                  ),
                Text(
                  dhikrName(l10n, dhikr),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                if (meaning != null)
                  Text(
                    meaning,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                const Gap(Space.xs),
                Wrap(
                  spacing: Space.xs,
                  runSpacing: Space.xxs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _Tag(
                      icon: Icons.flag_rounded,
                      text: targetLabel(context, target),
                    ),
                    if (today > 0)
                      _Tag(
                        icon: Icons.today_rounded,
                        text: l10n.countToday(formatCount(context, today)),
                      ),
                    if (active)
                      _Tag(
                        icon: Icons.radio_button_checked_rounded,
                        text: l10n.counting,
                        strong: true,
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (onEdit != null)
            IconButton(
              tooltip: l10n.editDhikr,
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit,
            ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.text, this.strong = false});

  final IconData icon;
  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = strong
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const Gap(Space.xxs),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: strong ? FontWeight.w800 : null,
            ),
          ),
        ),
      ],
    );
  }
}

/// The way into the after-prayer tesbihat.
class _GuidedCard extends StatelessWidget {
  const _GuidedCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    return AppCard(
      key: const ValueKey('guided-card'),
      gradient: brand.linearGradient,
      semanticLabel: l10n.guidedTitle,
      onTap: () => context.push('/tesbihat'),
      padding: const EdgeInsets.all(Space.lg),
      child: Row(
        children: [
          const Text(
            '🤲',
            style: TextStyle(fontSize: 30),
            textScaler: TextScaler.noScaling,
          ),
          const Gap(Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.guidedTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const Gap(2),
                Text(
                  l10n.guidedSubtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
              ],
            ),
          ),
          const Gap(Space.xs),
          const Icon(Icons.arrow_forward_rounded, color: Colors.white),
        ],
      ),
    );
  }
}

/// In Ramadan: the prayer of Laylat al-Qadr, one tap from counting.
class _RamadanCard extends ConsumerWidget {
  const _RamadanCard({required this.onCount});

  final VoidCallback onCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final day = ref.watch(ramadanDayProvider)!;
    final afw = kPresetsById[kAfw]!;
    return AppCard(
      key: const ValueKey('ramadan-card'),
      padding: const EdgeInsets.all(Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text('🌙', style: TextStyle(fontSize: 22)),
              const Gap(Space.xs),
              Expanded(
                child: Text(
                  l10n.ramadanTitle,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              SmallChip(label: l10n.ramadanDay(day)),
            ],
          ),
          const Gap(Space.sm),
          ArabicText(afw.arabic!, size: 24),
          Text(
            dhikrName(l10n, afw),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall,
          ),
          Text(
            dhikrMeaning(l10n, afw)!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          const Gap(Space.xs),
          Text(
            l10n.ramadanBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
            ),
          ),
          const Gap(Space.md),
          GradientButton(
            label: l10n.countThis,
            icon: Icons.touch_app_rounded,
            height: 48,
            onPressed: onCount,
          ),
        ],
      ),
    );
  }
}
