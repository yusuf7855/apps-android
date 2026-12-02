import 'package:flutter/foundation.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../l10n/gen/core_localizations.dart';
import '../providers.dart';
import '../services/purchases/purchase_service.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../utils/haptics.dart';
import '../widgets/aurora_background.dart';
import '../widgets/buttons.dart';
import '../widgets/confetti.dart';
import '../widgets/feedback.dart';
import '../widgets/pressable.dart';

class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, required this.source});

  /// Where the paywall was opened from (analytics: which entry converts).
  final String source;

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  final _confetti = ConfettiController();
  List<StoreProductInfo>? _products;
  StoreProductInfo? _selected;
  bool _loadFailed = false;
  bool _busy = false;

  static const _order = {
    ProductPeriod.annual: 0,
    ProductPeriod.weekly: 1,
    ProductPeriod.monthly: 2,
    ProductPeriod.lifetime: 3,
    ProductPeriod.other: 4,
  };

  /// Premium isn't sold in this build (no store keys): every entry point
  /// is hidden, but a stray link must not show a store that can't sell.
  late final bool _notSold =
      !ref.read(premiumAvailableProvider) && !ref.read(premiumProvider);

  @override
  void initState() {
    super.initState();
    if (_notSold) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _close();
      });
      return;
    }
    ref.track('paywall_view', {'source': widget.source});
    _load();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loadFailed = false);
    try {
      final products = [
        ...await ref.read(purchaseServiceProvider).loadProducts(),
      ]..sort((a, b) => _order[a.period]!.compareTo(_order[b.period]!));
      if (!mounted) return;
      setState(() {
        _products = products;
        _selected = products.isEmpty ? null : products.first;
      });
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _close() {
    ref.track('paywall_close', {'source': widget.source});
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  Future<void> _buy(CoreLocalizations l10n) async {
    final product = _selected;
    if (product == null || _busy) return;
    setState(() => _busy = true);
    final props = {
      'product': product.id,
      'source': widget.source,
      'price': product.price,
      'currency': product.currencyCode,
    };
    ref.track('purchase_start', props);
    final outcome = await ref.read(purchaseServiceProvider).purchase(product);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (outcome) {
      case PurchaseOutcome.success:
        ref.track('purchase_success', props);
        Haptics.success();
        _confetti.burst();
        showToast(context, l10n.paywallThanks, icon: Icons.favorite_rounded);
        await Future<void>.delayed(const Duration(milliseconds: 1400));
        if (mounted) _close();
      case PurchaseOutcome.cancelled:
        ref.track('purchase_cancel', props);
      case PurchaseOutcome.pending:
        showToast(context, l10n.paywallPending);
      case PurchaseOutcome.failed:
        ref.track('purchase_fail', props);
        showToast(context, l10n.paywallFailed);
      case PurchaseOutcome.unavailable:
        showToast(context, l10n.paywallUnavailable);
    }
  }

  Future<void> _restore(CoreLocalizations l10n) async {
    setState(() => _busy = true);
    final ok = await ref.read(purchaseServiceProvider).restore();
    if (!mounted) return;
    setState(() => _busy = false);
    ref.track('purchase_restore', {'success': ok});
    showToast(
      context,
      ok ? l10n.paywallRestored : l10n.paywallNothingToRestore,
    );
    if (ok) _close();
  }

  @override
  Widget build(BuildContext context) {
    if (_notSold) return const Scaffold(body: SizedBox.expand());
    final l10n = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    final config = ref.watch(appConfigProvider);
    final isPremium = ref.watch(premiumProvider);
    final features = config.paywallFeatures(context);
    final purchases = ref.watch(purchaseServiceProvider);

    return Scaffold(
      body: ConfettiOverlay(
        controller: _confetti,
        child: AuroraBackground(
          intensity: 1.8,
          child: SafeArea(
            child: Stack(
              children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(
                    Space.xl,
                    Space.xl,
                    Space.xl,
                    Space.lg,
                  ),
                  children: [
                    const _Hero(),
                    const Gap(Space.md),
                    Text(
                      isPremium ? l10n.paywallPremiumActive : l10n.paywallTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2),
                    const Gap(Space.xs),
                    Text(
                      l10n.paywallSubtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ).animate().fadeIn(delay: 160.ms),
                    const Gap(Space.md),
                    for (var i = 0; i < features.length; i++)
                      _FeatureRow(feature: features[i])
                          .animate()
                          .fadeIn(
                            delay: (220 + i * 70).ms,
                            duration: Motion.slow,
                          )
                          .slideX(begin: 0.08, curve: Motion.emphasized),
                    const Gap(Space.md),
                    if (!isPremium) ...[
                      if (!purchases.isAvailable)
                        _Notice(text: l10n.paywallUnavailable)
                      else if (_loadFailed)
                        _Notice(
                          text: l10n.commonNoConnection,
                          action: l10n.commonRetry,
                          onAction: _load,
                        )
                      else if (_products == null)
                        Padding(
                          padding: const EdgeInsets.all(Space.xl),
                          child: Column(
                            children: [
                              const CircularProgressIndicator(),
                              const Gap(Space.sm),
                              Text(l10n.paywallLoading),
                            ],
                          ),
                        )
                      else
                        ..._productCards(l10n, _products!),
                      if (kDebugMode && purchases.isAvailable)
                        Padding(
                          padding: const EdgeInsets.only(top: Space.sm),
                          child: Text(
                            l10n.paywallDebugNote,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                    ],
                    // Restore, terms, privacy and the auto-renew note
                    // scroll with the plans: pinned under the button they
                    // took half of a small phone's screen at large text.
                    const Gap(Space.sm),
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        if (!isPremium)
                          TextButton(
                            onPressed: _busy ? null : () => _restore(l10n),
                            child: Text(l10n.paywallRestore),
                          ),
                        TextButton(
                          onPressed: () =>
                              launchUrl(Uri.parse(config.links.termsUrl)),
                          child: Text(l10n.paywallTerms),
                        ),
                        TextButton(
                          onPressed: () => launchUrl(
                            Uri.parse(config.links.privacyPolicyUrl),
                          ),
                          child: Text(l10n.paywallPrivacy),
                        ),
                      ],
                    ),
                    if (!isPremium)
                      Text(
                        l10n.paywallDisclaimer,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 10.5,
                        ),
                      ),
                  ],
                ),
                Positioned(
                  left: Space.sm,
                  top: Space.xs,
                  child: CircleIconButton(
                    icon: Icons.close_rounded,
                    tooltip: l10n.commonClose,
                    onPressed: _close,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.xl,
            Space.xs,
            Space.xl,
            Space.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isPremium)
                GradientButton(label: l10n.commonDone, onPressed: _close)
              else
                GradientButton(
                  label: _selected?.period == ProductPeriod.lifetime
                      ? l10n.paywallCtaLifetime
                      : l10n.paywallCta,
                  loading: _busy,
                  onPressed: _selected == null ? null : () => _buy(l10n),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _productCards(
    CoreLocalizations l10n,
    List<StoreProductInfo> products,
  ) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final weekly = products
        .where((p) => p.period == ProductPeriod.weekly)
        .firstOrNull;
    return [
      for (var i = 0; i < products.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: Space.xs),
          child: _ProductCard(
            product: products[i],
            selected: products[i] == _selected,
            title: switch (products[i].period) {
              ProductPeriod.weekly => l10n.paywallWeekly,
              ProductPeriod.monthly => l10n.paywallMonthly,
              ProductPeriod.annual => l10n.paywallAnnual,
              ProductPeriod.lifetime => l10n.paywallLifetime,
              ProductPeriod.other => products[i].id,
            },
            subtitle: _subtitle(l10n, products[i], locale),
            badge: _badge(l10n, products[i], weekly),
            onTap: () => setState(() => _selected = products[i]),
          ).animate().fadeIn(delay: (300 + i * 80).ms).slideY(begin: 0.15),
        ),
    ];
  }

  String? _subtitle(CoreLocalizations l10n, StoreProductInfo p, String locale) {
    if (p.period == ProductPeriod.lifetime) return l10n.paywallOneTime;
    if (p.period == ProductPeriod.weekly) return null;
    final perWeek = p.weeklyPrice;
    if (perWeek == null) return null;
    try {
      final f = NumberFormat.simpleCurrency(
        locale: locale,
        name: p.currencyCode,
      );
      return l10n.paywallPerWeek(f.format(perWeek));
    } catch (_) {
      return null;
    }
  }

  String? _badge(
    CoreLocalizations l10n,
    StoreProductInfo p,
    StoreProductInfo? weekly,
  ) {
    if (p.period == ProductPeriod.annual) {
      final w = p.weeklyPrice;
      if (weekly != null && w != null && weekly.price > 0) {
        final pct = ((1 - w / weekly.price) * 100).round();
        if (pct >= 10) return l10n.paywallSavePercent(pct);
      }
      return l10n.paywallMostPopular;
    }
    if (p.period == ProductPeriod.lifetime) return l10n.paywallBestValue;
    return null;
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final brand = BrandTheme.of(context);
    return Center(
      child:
          Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  gradient: brand.linearGradient,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: brand.glow,
                      blurRadius: 50,
                      offset: const Offset(0, 16),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: Colors.white,
                  size: 46,
                ),
              )
              .animate()
              .scaleXY(begin: 0.6, duration: 700.ms, curve: Curves.elasticOut)
              .then()
              .shimmer(duration: 1600.ms, color: Colors.white54),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.feature});

  final PaywallFeature feature;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.14),
              borderRadius: Radii.smAll,
            ),
            child: Icon(
              feature.icon,
              color: theme.colorScheme.primary,
              size: 20,
            ),
          ),
          const Gap(Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(feature.title, style: theme.textTheme.titleSmall),
                if (feature.subtitle != null)
                  Text(feature.subtitle!, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.selected,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.badge,
  });

  final StoreProductInfo product;
  final bool selected;
  final String title;
  final String? subtitle;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = BrandTheme.of(context);
    return Pressable(
      onTap: onTap,
      semanticLabel: '$title ${product.priceString}',
      child: AnimatedContainer(
        duration: Motion.normal,
        curve: Motion.standard,
        padding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.md,
        ),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primary.withValues(alpha: 0.10)
              : scheme.surfaceContainerLow,
          borderRadius: Radii.lgAll,
          border: Border.all(
            color: selected ? scheme.primary : brand.cardBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: Motion.normal,
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: selected ? brand.linearGradient : null,
                border: selected
                    ? null
                    : Border.all(color: scheme.outlineVariant, width: 2),
              ),
              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
            const Gap(Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The badge wraps under the title when the row is short
                  // (large text, long languages) instead of breaking the
                  // title mid-word.
                  Wrap(
                    spacing: Space.xs,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      if (badge != null) ...[
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: brand.linearGradient,
                            borderRadius: BorderRadius.circular(Radii.pill),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            child: Text(
                              badge!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (subtitle != null)
                    Text(subtitle!, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Text(product.priceString, style: theme.textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Space.lg),
      child: Column(
        children: [
          Text(text, textAlign: TextAlign.center),
          if (action != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}
