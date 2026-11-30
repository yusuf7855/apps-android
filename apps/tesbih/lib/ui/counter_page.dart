import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/counter.dart';
import '../data/dhikr.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';
import 'sheets.dart';
import 'widgets.dart';

/// How long a banner (target or daily goal reached) stays.
const kBannerDuration = Duration(milliseconds: 2600);

/// The counter: today against the daily goal, the dhikr being counted,
/// undo / target / reset, and below them one big tap target. Nothing that
/// could catch a tap (toasts, ads) ever shows over it.
class CounterPage extends ConsumerStatefulWidget {
  const CounterPage({super.key});

  @override
  ConsumerState<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends ConsumerState<CounterPage> {
  final _feedback = CountFeedback();
  String? _banner;
  Timer? _bannerTimer;

  @override
  void dispose() {
    _bannerTimer?.cancel();
    super.dispose();
  }

  void _showBanner(String text) {
    _bannerTimer?.cancel();
    setState(() => _banner = text);
    _bannerTimer = Timer(kBannerDuration, () {
      if (mounted) setState(() => _banner = null);
    });
  }

  void _count() {
    final outcome = ref.read(counterProvider.notifier).tap();
    final sound = ref.read(profileProvider).sound;
    switch (outcome) {
      case TapOutcome.counted:
        _feedback.count(sound: sound);
      case TapOutcome.round:
        _feedback.round(sound: sound);
      case TapOutcome.target:
        _feedback.target(sound: sound);
        _showBanner(AppLocalizations.of(context).targetReached);
    }
  }

  void _undo() {
    if (ref.read(counterProvider.notifier).undo()) Haptics.selection();
  }

  Future<void> _reset() async {
    final l10n = AppLocalizations.of(context);
    final name = dhikrName(l10n, ref.read(activeDhikrProvider));
    final ok = await showConfirmDialog(
      context,
      title: l10n.resetTitle(name),
      message: l10n.resetBody,
      confirmLabel: l10n.reset,
      destructive: true,
    );
    if (!ok) return;
    ref.read(counterProvider.notifier).reset();
    Haptics.medium();
  }

  /// Keys from a keyboard or a Bluetooth page-turner count too (only while
  /// this tab is the one on screen).
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || !TickerMode.valuesOf(context).enabled) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (_countKeys.contains(key)) {
      _count();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.backspace) {
      _undo();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  static final _countKeys = {
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowRight,
    LogicalKeyboardKey.pageDown,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    ref.listen(
      goalEventsProvider,
      (_, _) => _showBanner(l10n.goalReachedToast),
    );
    final dhikr = ref.watch(activeDhikrProvider);
    final progress = ref.watch(progressProvider);

    final caption = progress.count == 0
        ? Text(
            l10n.tapHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        : Text(
            l10n.roundLabel(progress.round),
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          );

    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: Scaffold(
        body: AuroraBackground(
          child: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, c) {
                final wide = c.maxWidth >= 640 && c.maxWidth > c.maxHeight;
                final compact = c.maxHeight < 640;
                final top = Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.page,
                    Space.sm,
                    Space.page,
                    0,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _TopBar(),
                      Gap(compact ? Space.xs : Space.md),
                      _DhikrCard(dhikr: dhikr, compact: compact && !wide),
                      const Gap(Space.sm),
                      _Controls(
                        dhikr: dhikr,
                        canUndo: progress.count > 0,
                        onUndo: _undo,
                        onReset: _reset,
                      ),
                    ],
                  ),
                );
                final pad = CountPad(
                  key: const ValueKey('count-pad'),
                  onCount: _count,
                  position: progress.position,
                  roundSize: progress.roundSize,
                  round: progress.round,
                  endless: progress.endless,
                  semanticLabel:
                      '${l10n.tapAreaLabel}: ${dhikrName(l10n, dhikr)}',
                  caption: caption,
                  banner: _banner,
                );
                if (wide) {
                  return Row(
                    children: [
                      SizedBox(
                        width: c.maxWidth * 0.44,
                        child: SingleChildScrollView(child: top),
                      ),
                      Expanded(child: pad),
                    ],
                  );
                }
                return Column(
                  children: [
                    top,
                    Expanded(child: pad),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Today against the daily goal, the streak, Ramadan and the way into the
/// after-prayer tesbihat.
class _TopBar extends ConsumerWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = ref.watch(todayTotalProvider) ?? 0;
    final goal = ref.watch(profileProvider.select((p) => p.dailyGoal));
    final streak = ref.watch(streakProvider);
    final ramadan = ref.watch(ramadanDayProvider);
    final chips = [
      if (streak > 0)
        SmallChip(
          icon: Icons.local_fire_department_rounded,
          label: l10n.streakChip(streak),
          color: BrandTheme.of(context).warning,
          onTap: () => context.go('/stats'),
        ),
      if (ramadan != null)
        SmallChip(
          key: const ValueKey('ramadan-chip'),
          emoji: '🌙',
          label: l10n.ramadanDay(ramadan),
          onTap: () {
            ref.read(counterProvider.notifier).select(kAfw);
            ref.track('ramadan_dhikr');
          },
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Pressable(
                onTap: () => context.go('/stats'),
                semanticLabel:
                    '${l10n.today} ${l10n.todayOfGoal(formatCount(context, today), formatCount(context, goal))}',
                child: Row(
                  children: [
                    ProgressRing(
                      progress: today / goal,
                      size: 44,
                      stroke: 5,
                      child: today >= goal
                          ? Icon(
                              Icons.check_rounded,
                              size: 20,
                              color: theme.colorScheme.primary,
                            )
                          : null,
                    ),
                    const Gap(Space.sm),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.today,
                            maxLines: 1,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              l10n.todayOfGoal(
                                formatCount(context, today),
                                formatCount(context, goal),
                              ),
                              key: const ValueKey('today-total'),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Gap(Space.xs),
            Flexible(
              child: SmallChip(
                key: const ValueKey('guided-button'),
                icon: Icons.mosque_rounded,
                label: l10n.guidedShort,
                onTap: () => context.push('/tesbihat'),
              ),
            ),
          ],
        ),
        if (chips.isNotEmpty) ...[
          const Gap(Space.xs),
          Wrap(spacing: Space.xs, runSpacing: Space.xs, children: chips),
        ],
      ],
    );
  }
}

/// The dhikr being counted; tap to pick another.
class _DhikrCard extends ConsumerWidget {
  const _DhikrCard({required this.dhikr, required this.compact});

  final Dhikr dhikr;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AppCard(
      semanticLabel: l10n.changeDhikr,
      padding: EdgeInsets.fromLTRB(
        Space.md,
        compact ? Space.xs : Space.sm,
        Space.md,
        compact ? Space.sm : Space.md,
      ),
      onTap: () =>
          showAppSheet<void>(context, builder: (_) => const DhikrPicker()),
      child: Stack(
        children: [
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : Motion.normal,
            child: SizedBox(
              key: ValueKey(dhikr.id),
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                child: DhikrHeader(
                  arabic: dhikr.arabic,
                  name: dhikrName(l10n, dhikr),
                  meaning: dhikrMeaning(l10n, dhikr),
                  compact: compact,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 0,
            end: -Space.xs,
            child: Icon(
              Icons.unfold_more_rounded,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Undo (−1), the target and reset.
class _Controls extends ConsumerWidget {
  const _Controls({
    required this.dhikr,
    required this.canUndo,
    required this.onUndo,
    required this.onReset,
  });

  final Dhikr dhikr;
  final bool canUndo;
  final VoidCallback onUndo;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final target = ref.watch(targetProvider(dhikr.id));
    return Row(
      children: [
        _Dimmed(
          enabled: canUndo,
          child: CircleIconButton(
            icon: Icons.undo_rounded,
            tooltip: l10n.undoTooltip,
            onPressed: canUndo ? onUndo : null,
          ),
        ),
        Expanded(
          child: Center(
            child: ActionChip(
              key: const ValueKey('target-chip'),
              avatar: const Icon(Icons.flag_rounded, size: 18),
              label: Text(l10n.targetChip(targetLabel(context, target))),
              onPressed: () => editTarget(context, ref, dhikr),
            ),
          ),
        ),
        _Dimmed(
          enabled: canUndo,
          child: CircleIconButton(
            icon: Icons.restart_alt_rounded,
            tooltip: l10n.reset,
            onPressed: canUndo ? onReset : null,
          ),
        ),
      ],
    );
  }
}

class _Dimmed extends StatelessWidget {
  const _Dimmed({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: enabled ? 1 : 0.4,
    duration: Motion.fast,
    child: child,
  );
}
