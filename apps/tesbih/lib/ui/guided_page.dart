import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/counter.dart';
import '../data/dhikr.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'counter_page.dart' show kBannerDuration;
import 'format.dart';
import 'widgets.dart';

/// The after-prayer tesbihat: 33 Subhanallah, 33 Alhamdulillah and 33
/// Allahu Akbar, moving on by itself with a gentle transition, then the
/// closing words that complete the hundred (shown, not counted).
class GuidedPage extends ConsumerStatefulWidget {
  const GuidedPage({super.key});

  @override
  ConsumerState<GuidedPage> createState() => _GuidedPageState();
}

class _GuidedPageState extends ConsumerState<GuidedPage> {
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
    final outcome = ref.read(guidedProvider.notifier).tap();
    final sound = ref.read(profileProvider).sound;
    switch (outcome) {
      case GuidedOutcome.counted:
        _feedback.count(sound: sound);
      case GuidedOutcome.stepDone:
        _feedback.round(sound: sound);
      case GuidedOutcome.finished:
        _feedback.target(sound: sound);
      case GuidedOutcome.ignored:
        break;
    }
  }

  void _undo() {
    if (ref.read(guidedProvider.notifier).undo()) Haptics.selection();
  }

  void _close() {
    // The happy, quiet moment after finishing: the only place that may
    // ask for a store rating (never in the middle of counting).
    if (ref.read(guidedProvider).done) {
      unawaited(
        ref.read(reviewServiceProvider).maybeRequestReview(trigger: 'tesbihat'),
      );
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    ref.watch(flushOnPauseProvider);
    ref.listen(
      goalEventsProvider,
      (_, _) => _showBanner(l10n.goalReachedToast),
    );
    final state = ref.watch(guidedProvider);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final transition = reduce ? Duration.zero : Motion.slow;
    final id = state.dhikrId;
    final dhikr = id == null ? null : kPresetsById[id];

    Widget switcher(Widget child) => AnimatedSwitcher(
      duration: transition,
      switchInCurve: Motion.standard,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: child,
    );

    return Scaffold(
      body: AuroraBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              final compact = c.maxHeight < 640;
              final wide = c.maxWidth >= 640 && c.maxWidth > c.maxHeight;
              final header = Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.md,
                  Space.xs,
                  Space.md,
                  0,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        CircleIconButton(
                          icon: Icons.close_rounded,
                          tooltip: core.commonClose,
                          onPressed: _close,
                        ),
                        Expanded(
                          child: Text(
                            l10n.guidedTitle,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        Opacity(
                          opacity: state.isFresh ? 0.35 : 1,
                          child: CircleIconButton(
                            icon: Icons.undo_rounded,
                            tooltip: l10n.undoTooltip,
                            onPressed: state.isFresh ? null : _undo,
                          ),
                        ),
                      ],
                    ),
                    Gap(compact ? Space.xs : Space.md),
                    _Steps(state: state),
                    Gap(compact ? Space.xs : Space.md),
                    switcher(
                      dhikr == null
                          ? const SizedBox(key: ValueKey('none'))
                          : AppCard(
                              key: ValueKey(dhikr.id),
                              child: SizedBox(
                                width: double.infinity,
                                child: DhikrHeader(
                                  arabic: dhikr.arabic,
                                  name: dhikrName(l10n, dhikr),
                                  meaning: dhikrMeaning(l10n, dhikr),
                                  compact: compact,
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              );
              final body = switcher(
                state.done
                    ? _Closing(
                        key: const ValueKey('closing'),
                        onAgain: () =>
                            ref.read(guidedProvider.notifier).restart(),
                        onDone: _close,
                      )
                    : CountPad(
                        key: const ValueKey('guided-pad'),
                        onCount: _count,
                        position: state.count,
                        roundSize: kGuidedPerStep,
                        round: state.step,
                        semanticLabel:
                            '${l10n.tapAreaLabel}: ${dhikr == null ? '' : dhikrName(l10n, dhikr)}',
                        caption: Text(
                          state.isFresh
                              ? l10n.tapHint
                              : l10n.guidedStep(
                                  state.step + 1,
                                  kGuidedSteps.length,
                                ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        banner: _banner,
                      ),
              );
              if (wide) {
                return Row(
                  children: [
                    SizedBox(
                      width: c.maxWidth * 0.44,
                      child: SingleChildScrollView(child: header),
                    ),
                    Expanded(child: body),
                  ],
                );
              }
              return Column(
                children: [
                  header,
                  Expanded(child: body),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Three segments: where each 33 stands.
class _Steps extends StatelessWidget {
  const _Steps({required this.state});

  final GuidedState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    return Row(
      children: [
        for (final (i, id) in kGuidedSteps.indexed) ...[
          if (i > 0) const Gap(Space.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ThinBar(
                  value: i < state.step
                      ? 1
                      : i == state.step
                      ? state.count / kGuidedPerStep
                      : 0,
                  color: brand.gradient.first,
                ),
                const Gap(Space.xxs),
                Text(
                  presetName(l10n, id)!,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: i == state.step
                        ? theme.colorScheme.onSurface
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: i == state.step ? FontWeight.w800 : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The words that complete the hundred, and what next.
class _Closing extends StatelessWidget {
  const _Closing({super.key, required this.onAgain, required this.onDone});

  final VoidCallback onAgain;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        Space.page,
        Space.md,
        Space.page,
        Space.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.guidedClosing,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const Gap(Space.sm),
          AppCard(
            padding: const EdgeInsets.all(Space.lg),
            child: Column(
              children: [
                const ArabicText(kClosingTehlil, size: 24),
                const Gap(Space.sm),
                Text(
                  l10n.closingTehlil,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall,
                ),
                const Gap(Space.xs),
                Text(
                  l10n.closingTehlilMeaning,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Gap(Space.lg),
          Text(
            l10n.guidedAccept,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const Gap(Space.lg),
          GradientButton(
            label: core.commonDone,
            icon: Icons.check_rounded,
            onPressed: onDone,
          ),
          const Gap(Space.xs),
          SoftButton(
            label: l10n.guidedAgain,
            icon: Icons.replay_rounded,
            onPressed: onAgain,
          ),
        ],
      ),
    );
  }
}
