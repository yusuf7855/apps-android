import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../data/verses.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';

/// Font for the Quran text (Amiri Quran, OFL; bundled so the Uthmani
/// marks render the same on every phone and on the web).
const kQuranFont = 'AmiriQuran';

/// The warm gold of the brand (icon, Ramadan accents).
const kGold = Color(0xFFE9B949);
const kGoldDeep = Color(0xFFB7791F);

/// A countdown that ticks every second on its own (the rest of the screen
/// rebuilds once a minute).
class CountdownText extends ConsumerStatefulWidget {
  const CountdownText({
    super.key,
    required this.target,
    this.style,
    this.onDone,
  });

  final DateTime target;
  final TextStyle? style;

  /// Called once when the countdown reaches zero.
  final VoidCallback? onDone;

  @override
  ConsumerState<CountdownText> createState() => _CountdownTextState();
}

class _CountdownTextState extends ConsumerState<CountdownText> {
  Timer? _timer;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void didUpdateWidget(CountdownText old) {
    super.didUpdateWidget(old);
    if (old.target != widget.target) _done = false;
  }

  void _tick() {
    if (!mounted) return;
    setState(() {});
    final left = widget.target.difference(ref.read(clockProvider)());
    if (!_done && left <= Duration.zero) {
      _done = true;
      widget.onDone?.call();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.target.difference(ref.watch(clockProvider)());
    final text = formatCountdown(left);
    return Semantics(
      liveRegion: false,
      label: text,
      child: Text(
        text,
        style: (widget.style ?? const TextStyle()).copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        maxLines: 1,
      ),
    );
  }
}

/// Uthmani Arabic, right to left, verse by verse with an ayah marker.
class ArabicVerse extends StatelessWidget {
  const ArabicVerse({
    super.key,
    required this.verse,
    this.size = 26,
    this.color,
    this.textAlign = TextAlign.right,
  });

  final Verse verse;
  final double size;
  final Color? color;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = color ?? scheme.onSurface;
    final style = TextStyle(
      fontFamily: kQuranFont,
      fontSize: size,
      height: 2.05,
      color: c,
    );
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Text.rich(
        TextSpan(
          style: style,
          children: [
            for (var i = 0; i < verse.arabic.length; i++) ...[
              TextSpan(text: verse.arabic[i]),
              const TextSpan(text: ' '),
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: _AyahMarker(
                  number: verse.from + i,
                  size: size,
                  color: c,
                ),
              ),
              if (i < verse.arabic.length - 1) const TextSpan(text: ' '),
            ],
          ],
        ),
        textAlign: textAlign,
        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
        semanticsLabel: verse.arabic.join(' '),
      ),
    );
  }
}

class _AyahMarker extends StatelessWidget {
  const _AyahMarker({
    required this.number,
    required this.size,
    required this.color,
  });

  final int number;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final d = size * 1.05;
    return ExcludeSemantics(
      child: Container(
        width: d,
        height: d,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: kGold.withValues(alpha: 0.85), width: 1.4),
        ),
        child: Text(
          arabicDigits(number),
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontFamily: kQuranFont,
            fontSize: size * (number > 99 ? 0.4 : 0.5),
            height: 1.1,
            color: color,
          ),
        ),
      ),
    );
  }
}

/// The text a verse is copied or shared as, with its sources.
String verseShareText(
  AppLocalizations l10n,
  Verse verse,
  VerseBook book,
  MealLanguage meal,
  String languageCode,
) {
  final translator = switch (meal) {
    MealLanguage.tr => l10n.translatorYazir,
    MealLanguage.en => l10n.translatorPickthall,
    MealLanguage.id => l10n.translatorKemenag,
  };
  return '${verse.arabic.join(' ')}\n\n'
      '${verse.meal(meal)}\n\n'
      '— ${book.reference(verse, languageCode)}\n'
      '${l10n.shareSources(translator)}';
}

/// A verse with its reference, Arabic, translation and actions
/// (favourite, copy, share).
class VerseCard extends ConsumerWidget {
  const VerseCard({
    super.key,
    required this.verse,
    required this.title,
    this.onTap,
    this.arabicSize = 26,
  });

  final Verse verse;
  final String title;
  final VoidCallback? onTap;
  final double arabicSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final book = ref.watch(verseBookProvider).value;
    final meal = ref.watch(mealLanguageProvider);
    final lang = ref.watch(languageProvider);
    final favorite = ref.watch(favoriteRefsProvider).contains(verse.ref);
    if (book == null) return const SizedBox.shrink();
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(
        Space.lg,
        Space.md,
        Space.sm,
        Space.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_stories_rounded,
                color: kGoldDeep,
                size: 20,
              ),
              const Gap(Space.xs),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: Space.xs),
                child: Text(
                  book.reference(verse, lang),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const Gap(Space.sm),
          Padding(
            padding: const EdgeInsets.only(right: Space.xs),
            child: ArabicVerse(verse: verse, size: arabicSize),
          ),
          const Gap(Space.sm),
          Padding(
            padding: const EdgeInsets.only(right: Space.xs),
            child: Text(
              verse.meal(meal),
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
            ),
          ),
          const Gap(Space.xxs),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                tooltip: favorite ? l10n.verseUnfavorite : l10n.verseFavorite,
                onPressed: () => toggleFavorite(context, ref, verse),
                icon: AnimatedSwitcher(
                  duration: Motion.fast,
                  transitionBuilder: (c, a) =>
                      ScaleTransition(scale: a, child: c),
                  child: Icon(
                    favorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    key: ValueKey(favorite),
                    color: favorite ? const Color(0xFFE11D48) : null,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.verseCopy,
                icon: const Icon(Icons.copy_rounded),
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(
                      text: verseShareText(l10n, verse, book, meal, lang),
                    ),
                  );
                  ref.track('verse_copied');
                  if (context.mounted) {
                    showToast(
                      context,
                      l10n.verseCopied,
                      icon: Icons.check_rounded,
                    );
                  }
                },
              ),
              IconButton(
                tooltip: l10n.verseShare,
                icon: const Icon(Icons.ios_share_rounded),
                onPressed: () {
                  ref.track('verse_shared');
                  unawaited(
                    SharePlus.instance.share(
                      ShareParams(
                        text: verseShareText(l10n, verse, book, meal, lang),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Saves or removes a favourite; at the free limit, offers premium.
Future<void> toggleFavorite(
  BuildContext context,
  WidgetRef ref,
  Verse verse,
) async {
  final l10n = AppLocalizations.of(context);
  final result = await ref
      .read(prayerActionsProvider)
      .toggleFavorite(verse.ref);
  if (!context.mounted) return;
  switch (result) {
    case FavoriteResult.added:
      Haptics.success();
      ref.track('verse_favorited', {'favorite': true});
      showToast(context, l10n.verseSaved, icon: Icons.favorite_rounded);
    case FavoriteResult.removed:
      ref.track('verse_favorited', {'favorite': false});
    case FavoriteResult.limit:
      ref.track('favorites_limit');
      showToast(context, l10n.favoritesLimit(ref.read(freeFavoritesProvider)));
      unawaited(context.push('/paywall?source=favorites'));
  }
}

/// A rounded "pill" label.
class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.onDark = false,
  });

  final String label;
  final IconData? icon;
  final Color? color;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = color ?? (onDark ? Colors.white : theme.colorScheme.primary);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.withValues(alpha: onDark ? 0.16 : 0.12),
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 14, color: c), const Gap(4)],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(color: c),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A secondary page: title, content, and at most one banner at the bottom
/// (it disappears for premium users).
class SecondaryPage extends StatelessWidget {
  const SecondaryPage({
    super.key,
    required this.title,
    required this.slivers,
    this.placement,
    this.actions = const [],
    this.overline,
  });

  final String title;
  final String? overline;
  final List<Widget> slivers;
  final List<Widget> actions;

  /// Banner placement name; null = no banner.
  final String? placement;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: title,
      overline: overline,
      leading: Navigator.of(context).canPop()
          ? CircleIconButton(
              icon: Icons.arrow_back_rounded,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => Navigator.of(context).maybePop(),
            )
          : null,
      actions: actions,
      bottom: placement == null ? null : BannerAdSlot(placement: placement!),
      slivers: slivers,
    );
  }
}

/// A page that starts with a full-bleed dark header (the sky) under the
/// status bar: light status-bar icons over the header, and once the
/// header has scrolled away, the status bar gets the page's background
/// (core [StatusBarScrim]) so cards never slide under the clock.
class HeaderScrollView extends StatefulWidget {
  const HeaderScrollView({
    super.key,
    required this.header,
    required this.slivers,
  });

  final Widget header;
  final List<Widget> slivers;

  @override
  State<HeaderScrollView> createState() => _HeaderScrollViewState();
}

class _HeaderScrollViewState extends State<HeaderScrollView> {
  final _scroll = ScrollController();
  final _header = GlobalKey();
  final _covered = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_update);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _covered.dispose();
    super.dispose();
  }

  void _update() {
    final header = _header.currentContext?.size?.height ?? 0;
    final top = MediaQuery.paddingOf(context).top;
    _covered.value = _scroll.hasClients && _scroll.offset > header - top;
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      // Platform physics (no forced bounce: on Android it let the page be
      // dragged far off screen).
      CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverToBoxAdapter(
            child: KeyedSubtree(key: _header, child: widget.header),
          ),
          ...widget.slivers,
        ],
      ),
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: ValueListenableBuilder<bool>(
          valueListenable: _covered,
          builder: (context, covered, _) => StatusBarScrim(
            covered: covered,
            idleStyle: statusBarStyleFor(Brightness.dark),
          ),
        ),
      ),
    ],
  );
}
