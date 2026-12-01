import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/places.dart';
import '../data/suggest.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/locate.dart';
import '../state/providers.dart';
import 'province_picker.dart';

/// Search field, "use my location", recent places and results. Calls
/// [onPicked] after the place is saved.
class CityPickerBody extends ConsumerStatefulWidget {
  const CityPickerBody({
    super.key,
    required this.onPicked,
    this.autofocus = false,
    this.shrinkWrap = false,
  });

  final ValueChanged<Place> onPicked;
  final bool autofocus;

  /// Inside another scroll view (the first-run setup).
  final bool shrinkWrap;

  @override
  ConsumerState<CityPickerBody> createState() => _CityPickerBodyState();
}

class _CityPickerBodyState extends ConsumerState<CityPickerBody> {
  final _query = TextEditingController();
  final _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _pick(Place place, String source) async {
    FocusScope.of(context).unfocus();
    await ref.read(prayerActionsProvider).setPlace(place, source: source);
    if (mounted) widget.onPicked(place);
  }

  /// Dialogs for the outcomes that need more than the card's own message.
  Future<void> _onLocate(LocateState? before, LocateState now) async {
    if (before?.status == now.status && before?.attempt == now.attempt) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(locateProvider.notifier);
    switch (now.status) {
      case LocateStatus.picked:
        widget.onPicked(now.place!);
      case LocateStatus.deniedForever:
      case LocateStatus.disabled:
        // Back from the settings with nothing changed: the card says it.
        if (now.quiet) return;
        final open = await _ask(
          title: now.status == LocateStatus.disabled
              ? l10n.locationOffTitle
              : l10n.locationBlockedTitle,
          body: now.status == LocateStatus.disabled
              ? l10n.locationDisabledBody
              : l10n.locationDeniedForeverBody,
          confirm: l10n.openSettings,
        );
        if (open) {
          await notifier.openSettings();
        } else {
          _searchFocus.requestFocus();
        }
      case LocateStatus.notFound:
        await _ask(
          title: l10n.locationNotFoundTitle,
          body: l10n.locationFailed,
          confirm: l10n.pickFromList,
          cancel: false,
        );
        if (mounted) _searchFocus.requestFocus();
      case LocateStatus.idle:
      case LocateStatus.locating:
      case LocateStatus.found:
      case LocateStatus.denied:
        break;
    }
  }

  Future<bool> _ask({
    required String title,
    required String body,
    required String confirm,
    bool cancel = true,
  }) async {
    if (!mounted) return false;
    final l10n = AppLocalizations.of(context);
    final picked = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.location_off_rounded),
        title: Text(title),
        content: Text(body),
        actions: [
          if (cancel)
            TextButton(
              onPressed: () => Navigator.of(c).pop(false),
              child: Text(l10n.pickFromList),
            ),
          FilledButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(confirm),
          ),
        ],
      ),
    );
    return picked ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final db = ref.watch(cityDatabaseProvider);
    final lang = ref.watch(languageProvider);
    final recents = ref.watch(recentPlacesProvider).value ?? const [];
    final query = _query.text.trim();
    ref.listen(
      locateProvider,
      (before, now) => unawaited(_onLocate(before, now)),
    );
    final locationSupported = ref.watch(locationServiceProvider).isSupported;
    final suggestions = ref.watch(citySuggestionsProvider);
    final List<Place> results;
    if (db.value == null) {
      results = const [];
    } else if (query.isEmpty) {
      results = suggestions?.popular ?? const [];
    } else {
      results = db.value!.search(query);
    }
    final nearby = query.isEmpty ? suggestions?.nearby ?? const [] : const [];
    final children = <Widget>[
      TextField(
        key: const ValueKey('city-search'),
        controller: _query,
        focusNode: _searchFocus,
        autofocus: widget.autofocus,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: l10n.citySearchHint,
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: query.isEmpty
              ? null
              : IconButton(
                  tooltip: MaterialLocalizations.of(context)
                      .deleteButtonTooltip,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: _query.clear,
                ),
        ),
      ),
      if (locationSupported) ...[const Gap(Space.sm), const LocationCard()],
      if (query.isEmpty && (suggestions?.turkey ?? false)) ...[
        const Gap(Space.sm),
        _BrowseCard(
          districts: _districtCount(db.value),
          onTap: () async {
            final place = await pickTurkishDistrict(context);
            if (place != null && mounted) await _pick(place, 'browse');
          },
        ),
      ],
      if (query.isEmpty && recents.isNotEmpty) ...[
        _Header(l10n.recentCities),
        for (final r in recents)
          _PlaceTile(
            place: r.place,
            lang: lang,
            icon: Icons.history_rounded,
            onTap: () => _pick(r.place, 'recent'),
          ),
      ],
      _Header(
        query.isEmpty
            ? '${flagOf(suggestions?.country ?? '')}  ${l10n.popularCities}'
                  .trim()
            : l10n.searchResults,
      ),
      if (db.isLoading)
        const Padding(
          padding: EdgeInsets.all(Space.xl),
          child: Center(child: CircularProgressIndicator()),
        )
      else if (query.isNotEmpty && results.isEmpty)
        Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Text(
            l10n.noCityFound(query),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ),
      for (final p in results)
        _PlaceTile(
          place: p,
          lang: lang,
          showCountry: query.isNotEmpty,
          onTap: () => _pick(p, query.isEmpty ? 'suggested' : 'search'),
        ),
      if (nearby.isNotEmpty) ...[
        _Header('${flagOf(suggestions!.nearbyCountry!)}  ${l10n.nearbyCities}'),
        for (final p in nearby)
          _PlaceTile(
            place: p,
            lang: lang,
            showCountry: false,
            onTap: () => _pick(p, 'nearby'),
          ),
      ],
    ];
    if (widget.shrinkWrap) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        Space.page,
        Space.xs,
        Space.page,
        Space.xxl,
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: children,
    );
  }
}

int _districtCount(CityDatabase? db) => db == null
    ? 973
    : db.turkishProvinces.fold(0, (n, p) => n + p.districtCount);

/// Turkey the way Diyanet lists it: province, then district.
class _BrowseCard extends StatelessWidget {
  const _BrowseCard({required this.districts, required this.onTap});

  final int districts;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AppCard(
      key: const ValueKey('browse-turkey'),
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.sm,
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 38,
            child: Center(
              child: Text(flagOf('TR'), style: const TextStyle(fontSize: 24)),
            ),
          ),
          const Gap(Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.browseTurkeyTitle, style: theme.textTheme.titleSmall),
                Text(
                  l10n.browseTurkeyBody(districts),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.xxs, Space.lg, 0, Space.xs),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}

/// "Use my location", with every outcome shown right in the card: the
/// search, the city found, or why not and what to do next.
class LocationCard extends ConsumerWidget {
  const LocationCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final scheme = theme.colorScheme;
    final state = ref.watch(locateProvider);
    final notifier = ref.read(locateProvider.notifier);
    final lang = ref.watch(languageProvider);
    final name = state.place?.nameIn(lang) ?? '';
    final region = state.place?.regionIn(lang);
    final placeName = region == null || region == name
        ? name
        : '$name, $region';

    final (
      IconData icon,
      Color color,
      String title,
      String subtitle,
      String? action,
      VoidCallback? onAction,
    ) = switch (state.status) {
      LocateStatus.idle => (
        Icons.my_location_rounded,
        scheme.primary,
        l10n.useMyLocation,
        l10n.useMyLocationHint,
        null,
        notifier.locate,
      ),
      LocateStatus.locating => (
        Icons.my_location_rounded,
        scheme.primary,
        l10n.locating,
        l10n.locatingHint,
        null,
        null,
      ),
      LocateStatus.found || LocateStatus.picked => (
        Icons.check_circle_rounded,
        brand.success,
        l10n.locationFound(placeName),
        l10n.locationFoundHint,
        null,
        null,
      ),
      LocateStatus.denied => (
        Icons.location_disabled_rounded,
        brand.warning,
        l10n.locationDeniedTitle,
        l10n.locationDenied,
        core.commonRetry,
        notifier.locate,
      ),
      LocateStatus.deniedForever => (
        Icons.location_disabled_rounded,
        brand.warning,
        l10n.locationBlockedTitle,
        l10n.locationDeniedForeverBody,
        l10n.openSettings,
        notifier.openSettings,
      ),
      LocateStatus.disabled => (
        Icons.location_off_rounded,
        brand.warning,
        l10n.locationOffTitle,
        l10n.locationDisabledBody,
        l10n.openSettings,
        notifier.openSettings,
      ),
      LocateStatus.notFound => (
        Icons.wrong_location_rounded,
        brand.warning,
        l10n.locationNotFoundTitle,
        l10n.locationFailed,
        core.commonRetry,
        notifier.locate,
      ),
    };
    final busy = state.busy;
    return AppCard(
      key: const ValueKey('location-card'),
      onTap: state.status == LocateStatus.idle ? onAction : null,
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.sm,
      ),
      child: Semantics(
        liveRegion: true,
        child: AnimatedSize(
          duration: Motion.normal,
          curve: Motion.standard,
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SizedBox.square(
                    dimension: 38,
                    child: state.status == LocateStatus.locating
                        ? Padding(
                            padding: const EdgeInsets.all(8),
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: color,
                            ),
                          )
                        : IconBubble(icon: icon, color: color, size: 38),
                  ),
                  const Gap(Space.md),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: Motion.fast,
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.centerLeft,
                        children: [...previous, ?current],
                      ),
                      child: Column(
                        key: ValueKey(state.status),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: theme.textTheme.titleSmall),
                          Text(subtitle, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (action != null && !busy)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: onAction,
                    icon: Icon(
                      onAction == notifier.locate
                          ? Icons.refresh_rounded
                          : Icons.settings_rounded,
                      size: 18,
                    ),
                    label: Text(action),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaceTile extends StatelessWidget {
  const _PlaceTile({
    required this.place,
    required this.lang,
    required this.onTap,
    this.icon = Icons.location_city_rounded,
    this.showCountry = true,
  });

  final Place place;
  final String lang;
  final VoidCallback onTap;
  final IconData icon;

  /// Off in a list of one country's cities (its flag is in the header).
  final bool showCountry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final region = place.regionIn(lang);
    final name = place.nameIn(lang);
    final detail = [
      if (region != null && region != name) region,
      if (showCountry) place.country,
    ].join(', ');
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      semanticLabel: detail.isEmpty ? name : '$name, $detail',
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.xs,
          vertical: Space.sm,
        ),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.onSurfaceVariant),
            const Gap(Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (detail.isNotEmpty)
                    Text(detail, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            if (showCountry)
              Text(flagOf(place.country), style: const TextStyle(fontSize: 20))
            else
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }
}

/// The full-screen picker (from home or settings).
class CityPickerPage extends StatelessWidget {
  const CityPickerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cityPickerTitle),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: CityPickerBody(
          autofocus: false,
          onPicked: (place) {
            if (Navigator.of(context).canPop()) Navigator.of(context).pop();
          },
        ),
      ),
    );
  }
}
