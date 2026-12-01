import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/verses.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'widgets.dart';

/// Themes the verse list can be filtered by (asset theme ids).
const kVerseThemes = [
  'mercy',
  'hope',
  'patience',
  'gratitude',
  'dua',
  'remembrance',
  'prayer',
  'trust',
  'forgiveness',
  'character',
  'family',
  'quran',
];

String themeName(AppLocalizations l10n, String theme) => switch (theme) {
  'mercy' => l10n.themeMercy,
  'hope' => l10n.themeHope,
  'patience' => l10n.themePatience,
  'gratitude' => l10n.themeGratitude,
  'dua' => l10n.themeDua,
  'remembrance' => l10n.themeRemembrance,
  'prayer' => l10n.themePrayer,
  'trust' => l10n.themeTrust,
  'forgiveness' => l10n.themeForgiveness,
  'character' => l10n.themeCharacter,
  'family' => l10n.themeFamily,
  'quran' => l10n.themeQuran,
  _ => theme,
};

/// Saved verses and the whole collection, by theme.
class VersesPage extends ConsumerStatefulWidget {
  const VersesPage({super.key});

  @override
  ConsumerState<VersesPage> createState() => _VersesPageState();
}

class _VersesPageState extends ConsumerState<VersesPage> {
  bool _favorites = true;
  String? _theme;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final book = ref.watch(verseBookProvider).value;
    final favorites = ref.watch(favoritesProvider);
    final premium = ref.watch(premiumUnlockedProvider);
    final free = ref.watch(freeFavoritesProvider);
    final List<Verse> verses;
    if (book == null) {
      verses = const [];
    } else if (_favorites) {
      verses = [for (final f in favorites) ?book.byRef(f.ref)];
    } else {
      verses = [
        for (final v in book.daily)
          if (_theme == null || v.themes.contains(_theme)) v,
      ];
    }
    return AppPage(
      title: l10n.versesTitle,
      bottom: const BannerAdSlot(placement: 'verses'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            Space.page,
            Space.xs,
            Space.page,
            Space.sm,
          ),
          sliver: SliverToBoxAdapter(
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: true,
                  icon: const Icon(Icons.favorite_rounded),
                  label: Text(l10n.favoritesTab),
                ),
                ButtonSegment(
                  value: false,
                  icon: const Icon(Icons.auto_stories_rounded),
                  label: Text(l10n.allVersesTab),
                ),
              ],
              selected: {_favorites},
              onSelectionChanged: (s) => setState(() => _favorites = s.first),
            ),
          ),
        ),
        if (_favorites && !premium)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.favoritesCount(favorites.length, free),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => context.push('/paywall?source=favorites'),
                    icon: const PremiumBadge(),
                    label: Text(l10n.favoritesUnlimited),
                  ),
                ],
              ),
            ),
          ),
        if (!_favorites)
          SliverToBoxAdapter(
            child: SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: Space.page),
                children: [
                  for (final t in [null, ...kVerseThemes])
                    Padding(
                      padding: const EdgeInsets.only(right: Space.xs),
                      child: ChoiceChip(
                        label: Text(
                          t == null ? l10n.themeAll : themeName(l10n, t),
                        ),
                        selected: _theme == t,
                        onSelected: (_) => setState(() => _theme = t),
                      ),
                    ),
                ],
              ),
            ),
          ),
        if (book != null && verses.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              emoji: '🤍',
              title: l10n.favoritesEmptyTitle,
              message: l10n.favoritesEmptyBody,
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            Space.page,
            Space.sm,
            Space.page,
            0,
          ),
          sliver: SliverList.separated(
            itemCount: verses.length,
            separatorBuilder: (_, _) => const Gap(Space.sm),
            itemBuilder: (context, i) =>
                _VerseTile(verse: verses[i], book: book!),
          ),
        ),
      ],
    );
  }
}

class _VerseTile extends ConsumerWidget {
  const _VerseTile({required this.verse, required this.book});

  final Verse verse;
  final VerseBook book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final meal = ref.watch(mealLanguageProvider);
    final lang = ref.watch(languageProvider);
    final favorite = ref.watch(favoriteRefsProvider).contains(verse.ref);
    return AppCard(
      onTap: () => context.push('/verse/${verse.ref}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  book.reference(verse, lang),
                  style: theme.textTheme.labelLarge?.copyWith(color: kGoldDeep),
                ),
              ),
              if (favorite)
                const Icon(
                  Icons.favorite_rounded,
                  size: 16,
                  color: Color(0xFFE11D48),
                ),
            ],
          ),
          const Gap(Space.xxs),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              verse.arabic.join(' '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: kQuranFont,
                fontSize: 20,
                height: 1.8,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          Text(
            verse.meal(meal),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

/// One verse, large (a notification tap opens it).
class VersePage extends ConsumerWidget {
  const VersePage({super.key, required this.verseRef});

  final String verseRef;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final book = ref.watch(verseBookProvider).value;
    final verse = book?.byRef(verseRef);
    final lang = ref.watch(languageProvider);
    return SecondaryPage(
      title: verse == null
          ? l10n.versesTitle
          : book!.surahName(verse.surah, lang),
      overline: verse?.ref,
      placement: 'verse',
      slivers: [
        if (verse != null)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            sliver: SliverList.list(
              children: [
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    book!.surahArabic(verse.surah),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: kQuranFont,
                      fontSize: 26,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const Gap(Space.sm),
                VerseCard(verse: verse, title: l10n.verseTitle, arabicSize: 30),
                if (verse.themes.isNotEmpty) ...[
                  SectionHeader(
                    l10n.relatedVerses(
                      themeName(l10n, verse.themes.first),
                    ),
                  ),
                  for (final other in _related(book, verse))
                    Padding(
                      padding: const EdgeInsets.only(bottom: Space.sm),
                      child: _VerseTile(verse: other, book: book),
                    ),
                ],
                const Gap(Space.md),
                Text(l10n.verseSourceNote, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
      ],
    );
  }

  /// A few other verses on the same theme, the same ones every time.
  static List<Verse> _related(VerseBook book, Verse verse) {
    final theme = verse.themes.first;
    final same = [
      for (final v in book.daily)
        if (v.ref != verse.ref && v.themes.contains(theme)) v,
    ];
    if (same.isEmpty) return const [];
    final start = verse.surah % same.length;
    return [
      for (var i = 0; i < 3 && i < same.length; i++)
        same[(start + i) % same.length],
    ];
  }
}
