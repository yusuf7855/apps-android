import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../l10n/gen/core_localizations.dart';
import '../providers.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../utils/haptics.dart';
import '../widgets/aurora_background.dart';
import '../widgets/buttons.dart';
import 'language_picker.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    ref.track('onboarding_start');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _next(int count) async {
    if (_index < count - 1) {
      await _controller.nextPage(duration: Motion.slow, curve: Motion.standard);
      return;
    }
    await _finish(skipped: false);
  }

  Future<void> _finish({required bool skipped}) async {
    if (_finishing) return;
    setState(() => _finishing = true);
    final config = ref.read(appConfigProvider);
    if (config.askNotificationsInOnboarding && !skipped) {
      final granted = await ref
          .read(notificationServiceProvider)
          .requestPermission();
      ref.track('notification_permission', {'granted': granted});
    }
    await ref.read(settingsProvider.notifier).completeOnboarding();
    ref.track('onboarding_complete', {'skipped': skipped, 'page': _index});
    if (!mounted) return;
    final purchases = ref.read(purchaseServiceProvider);
    final showPaywall =
        config.showPaywallAfterOnboarding &&
        ref.read(premiumAvailableProvider) &&
        purchases.isAvailable &&
        !ref.read(premiumProvider);
    context.go(showPaywall ? '/paywall?source=onboarding' : '/');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = CoreLocalizations.of(context);
    final pages = ref.watch(appConfigProvider).onboarding(context);
    final isLast = _index == pages.length - 1;
    // The language first: an app that opens in a language you don't read
    // must show at once where to change it.
    final languages = offeredLocales(context, ref).length > 1;
    return Scaffold(
      body: AuroraBackground(
        intensity: 1.5,
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 52,
                child: Padding(
                  padding: const EdgeInsets.only(left: Space.md),
                  child: Row(
                    children: [
                      // All the room the skip button leaves: half of it cut
                      // "Deutsch" to "De…" at large text.
                      if (languages)
                        const Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: LanguagePill(),
                          ),
                        )
                      else
                        const Spacer(),
                      AnimatedOpacity(
                        opacity: isLast ? 0 : 1,
                        duration: Motion.normal,
                        child: TextButton(
                          onPressed: isLast
                              ? null
                              : () => _finish(skipped: true),
                          child: Text(l10n.commonSkip),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: pages.length,
                  onPageChanged: (i) {
                    Haptics.selection();
                    setState(() => _index = i);
                  },
                  itemBuilder: (context, i) =>
                      _Slide(page: pages[i], active: i == _index),
                ),
              ),
              _Dots(count: pages.length, index: _index),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.xl,
                  Space.xl,
                  Space.xl,
                  Space.lg,
                ),
                child: GradientButton(
                  label: isLast ? l10n.commonGetStarted : l10n.commonContinue,
                  icon: isLast ? Icons.arrow_forward_rounded : null,
                  loading: _finishing,
                  onPressed: () => _next(pages.length),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.page, required this.active});

  final OnboardingPageData page;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
                width: 188,
                height: 188,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: brand.linearGradient,
                  boxShadow: [
                    BoxShadow(
                      color: brand.glow,
                      blurRadius: 60,
                      spreadRadius: 4,
                      offset: const Offset(0, 18),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: page.emoji != null
                    ? Text(page.emoji!, style: const TextStyle(fontSize: 84))
                    : Icon(page.icon, size: 84, color: Colors.white),
              )
              .animate(target: active ? 1 : 0)
              .scaleXY(
                begin: 0.7,
                end: 1,
                duration: Motion.slower,
                curve: Curves.elasticOut,
              )
              .fade(begin: 0.3, end: 1)
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(
                begin: -6,
                end: 6,
                duration: 2200.ms,
                curve: Curves.easeInOut,
              ),
          const Gap(Space.xxxl),
          Text(
                page.title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium,
              )
              .animate(target: active ? 1 : 0)
              .fadeIn(delay: 80.ms, duration: Motion.slow)
              .slideY(begin: 0.25, end: 0, curve: Motion.emphasized),
          const Gap(Space.md),
          Text(
                page.body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
              .animate(target: active ? 1 : 0)
              .fadeIn(delay: 160.ms, duration: Motion.slow)
              .slideY(begin: 0.25, end: 0, curve: Motion.emphasized),
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: Motion.normal,
            curve: Motion.standard,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == index ? 28 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == index
                  ? scheme.primary
                  : scheme.onSurface.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
          ),
      ],
    );
  }
}
