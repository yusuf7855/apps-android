import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../game/catalog.dart';
import '../game/progress.dart';
import '../l10n/gen/app_localizations.dart';
import 'game/friend.dart';
import 'kit.dart';

/// Opens the parents area behind the parental gate.
Future<void> openParents(BuildContext context) async {
  final ok = await showParentalGate(context);
  if (ok && context.mounted) await context.push('/parents');
}

String numberWord(AppLocalizations l10n, int n) => switch (n) {
  0 => l10n.num0,
  1 => l10n.num1,
  2 => l10n.num2,
  3 => l10n.num3,
  4 => l10n.num4,
  5 => l10n.num5,
  6 => l10n.num6,
  7 => l10n.num7,
  8 => l10n.num8,
  _ => l10n.num9,
};

/// Parental gate required by the App Store Kids category and Google Play
/// Families: the numbers are written as words, so pre-readers can't pass.
Future<bool> showParentalGate(
  BuildContext context, {
  math.Random? random,
}) async {
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: const Color(0xFF2A1B5C).withValues(alpha: 0.5),
    transitionDuration: const Duration(milliseconds: 300),
    transitionBuilder: (context, anim, _, child) => ScaleTransition(
      scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
      child: child,
    ),
    pageBuilder: (context, _, _) =>
        _ParentalGate(random: random ?? math.Random()),
  );
  return result ?? false;
}

class _ParentalGate extends StatefulWidget {
  const _ParentalGate({required this.random});

  final math.Random random;

  @override
  State<_ParentalGate> createState() => _ParentalGateState();
}

class _ParentalGateState extends State<_ParentalGate> {
  late List<int> _code = _newCode();
  final List<int> _entered = [];
  int _shake = 0;

  List<int> _newCode() => List.generate(3, (_) => widget.random.nextInt(10));

  void _press(int digit) {
    Haptics.selection();
    setState(() => _entered.add(digit));
    if (_entered.length < _code.length) return;
    if (_entered.join() == _code.join()) {
      Navigator.of(context).pop(true);
      return;
    }
    Haptics.heavy();
    setState(() {
      _shake++;
      _entered.clear();
      _code = _newCode();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final words = _code.map((d) => numberWord(l10n, d)).join(', ');
    return Center(
      child: Material(
        type: MaterialType.transparency,
        child: SingleChildScrollView(
          child: Container(
            width: 340,
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Art('lock', size: 36),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.gateTitle,
                        style: const TextStyle(
                          fontFamily: kKidsFont,
                          fontWeight: FontWeight.w800,
                          fontSize: 24,
                          color: kInk,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: MaterialLocalizations.of(context)
                          .closeButtonTooltip,
                      onPressed: () => Navigator.of(context).pop(false),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                Text(
                  l10n.gateBody(words),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: kInk,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _code.length; i++)
                          Container(
                            width: 22,
                            height: 22,
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i < _entered.length
                                  ? kInk
                                  : Colors.transparent,
                              border: Border.all(color: kInk, width: 2.5),
                            ),
                          ),
                      ],
                    )
                    .animate(key: ValueKey(_shake))
                    .shake(hz: 6, duration: _shake == 0 ? 1.ms : 450.ms),
                const SizedBox(height: 14),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.5,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final d in [1, 2, 3, 4, 5, 6, 7, 8, 9, -1, 0, -2])
                      if (d == -1)
                        const SizedBox.shrink()
                      else if (d == -2)
                        IconButton(
                          tooltip: MaterialLocalizations.of(context)
                              .deleteButtonTooltip,
                          onPressed: _entered.isEmpty
                              ? null
                              : () => setState(_entered.removeLast),
                          icon: const Icon(Icons.backspace_outlined),
                        )
                      else
                        FilledButton.tonal(
                          onPressed: () => _press(d),
                          style: FilledButton.styleFrom(
                            minimumSize: Size.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: Text(
                            '$d',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Grown-up area: one-time unlock, restore, sound, language, backup,
/// privacy, terms and credits. Reached only through the parental gate.
class ParentsPage extends ConsumerStatefulWidget {
  const ParentsPage({super.key});

  @override
  ConsumerState<ParentsPage> createState() => _ParentsPageState();
}

class _ParentsPageState extends ConsumerState<ParentsPage> {
  StoreProductInfo? _product;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!ref.read(purchasesAvailableProvider)) return;
    try {
      final products = await ref.read(purchaseServiceProvider).loadProducts();
      _product =
          products
              .where((p) => p.period == ProductPeriod.lifetime)
              .firstOrNull ??
          products.firstOrNull;
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _buy() async {
    final product = _product;
    if (product == null) return;
    final core = CoreLocalizations.of(context);
    setState(() => _busy = true);
    final outcome = await ref.read(purchaseServiceProvider).purchase(product);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (outcome) {
      case PurchaseOutcome.success:
        showToast(context, AppLocalizations.of(context).unlocked);
      case PurchaseOutcome.pending:
        showToast(context, core.paywallPending);
      case PurchaseOutcome.failed:
        showToast(context, core.paywallFailed);
      case PurchaseOutcome.unavailable:
        showToast(context, core.paywallUnavailable);
      case PurchaseOutcome.cancelled:
        break;
    }
  }

  Future<void> _restore() async {
    final core = CoreLocalizations.of(context);
    setState(() => _busy = true);
    final ok = await ref.read(purchaseServiceProvider).restore();
    if (!mounted) return;
    setState(() => _busy = false);
    showToast(
      context,
      ok ? core.paywallRestored : core.paywallNothingToRestore,
    );
  }

  void _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    // The one purchase entry point: only when payments are configured.
    final canBuy = ref.watch(purchasesAvailableProvider);
    final unlocked = ref.watch(premiumProvider);
    final soundOn = ref.watch(soundOnProvider);
    final settings = ref.watch(settingsProvider);
    final purchases = ref.watch(purchaseServiceProvider);
    final backupAvailable = ref.watch(backupServiceProvider).isAvailable;
    final config = ref.watch(appConfigProvider);
    const title = TextStyle(
      fontFamily: kKidsFont,
      fontWeight: FontWeight.w800,
      fontSize: 22,
      color: kInk,
    );
    const bg = Color(0xFFEFF8FF);

    // White cards on Material, so list tiles keep their ink.
    Widget card(Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text(l10n.parentsTitle, style: title),
        backgroundColor: bg,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // The three friends say hello.
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FriendView(species: Species.hamster, size: 72),
                SizedBox(width: 10),
                FriendView(species: Species.lamb, size: 72),
                SizedBox(width: 10),
                FriendView(species: Species.seal, size: 72),
              ],
            ),
          ),
          if (canBuy)
            card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Art(unlocked ? 'crown' : 'gift', size: 48),
                      const SizedBox(width: 10),
                      Expanded(child: Text(l10n.unlockTitle, style: title)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(unlocked ? l10n.unlocked : l10n.unlockBody),
                  const SizedBox(height: 14),
                  if (!unlocked) ...[
                    if (_loading)
                      const Center(child: CircularProgressIndicator())
                    else if (!purchases.isAvailable || _product == null)
                      Text(core.paywallUnavailable)
                    else
                      SizedBox(
                        width: double.infinity,
                        child: BubblyButton(
                          color: const Color(0xFF2FA866),
                          semanticLabel: l10n.unlockCta(_product!.priceString),
                          onTap: _busy ? null : _buy,
                          child: Center(
                            child: _busy
                                ? const SizedBox.square(
                                    dimension: 26,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                    ),
                                  )
                                : KidText(
                                    l10n.unlockCta(_product!.priceString),
                                    size: 22,
                                    maxLines: 1,
                                  ),
                          ),
                        ),
                      ),
                    TextButton(
                      onPressed: _busy ? null : _restore,
                      child: Text(l10n.restore),
                    ),
                  ],
                ],
              ),
            ),
          card(
            Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: Art(soundOn ? 'speaker' : 'muted', size: 34),
                  title: Text(l10n.sound),
                  value: soundOn,
                  onChanged: (v) => ref.read(soundOnProvider.notifier).set(v),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.translate_rounded, size: 30),
                  title: Text(l10n.language),
                  // Below the title: long language names and large text fit.
                  subtitle: DropdownButton<String>(
                    value: settings.localeCode ?? '',
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    borderRadius: BorderRadius.circular(16),
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text(
                          l10n.systemLanguage,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      for (final (code, name) in _languages)
                        DropdownMenuItem(value: code, child: Text(name)),
                    ],
                    onChanged: (v) => ref
                        .read(settingsProvider.notifier)
                        .setLocale(v == null || v.isEmpty ? null : v),
                  ),
                ),
                if (backupAvailable)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.cloud_sync_rounded, size: 30),
                    title: Text(l10n.backup),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/backup'),
                  ),
              ],
            ),
          ),
          card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.aboutGame),
                const SizedBox(height: 10),
                Text(l10n.noAdsNote),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 4,
                  children: [
                    TextButton(
                      onPressed: () => _open(config.links.privacyPolicyUrl),
                      child: Text(l10n.privacy),
                    ),
                    TextButton(
                      onPressed: () => _open(config.links.termsUrl),
                      child: Text(l10n.terms),
                    ),
                  ],
                ),
              ],
            ),
          ),
          card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.credits, style: title),
                const SizedBox(height: 6),
                Text(l10n.creditsBody),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Languages the game is available in, by their own names.
const _languages = [
  ('tr', 'Türkçe'),
  ('en', 'English'),
  ('de', 'Deutsch'),
  ('es', 'Español'),
  ('fr', 'Français'),
  ('pt', 'Português'),
  ('id', 'Bahasa Indonesia'),
];
