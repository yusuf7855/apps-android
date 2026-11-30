import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/places.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/location_service.dart';
import '../state/providers.dart';

/// Popular places per app language, offered before anything is typed.
const _suggestions = <String, List<String>>{
  'tr': ['İstanbul', 'Ankara', 'İzmir', 'Bursa', 'Konya', 'Antalya'],
  'de': ['Berlin', 'Hamburg', 'München', 'Köln', 'Frankfurt am Main'],
  'en': ['London', 'Birmingham', 'Manchester', 'New York City', 'Toronto'],
  'fr': ['Paris', 'Marseille', 'Lyon', 'Bruxelles', 'Strasbourg'],
  'es': ['Madrid', 'Barcelona', 'Valencia', 'Sevilla'],
  'pt': ['Lisboa', 'Porto', 'São Paulo', 'Rio de Janeiro'],
  'id': ['Jakarta', 'Surabaya', 'Bandung', 'Medan', 'Makassar'],
};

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
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _pick(Place place, String source) async {
    FocusScope.of(context).unfocus();
    await ref.read(prayerActionsProvider).setPlace(place, source: source);
    if (mounted) widget.onPicked(place);
  }

  Future<void> _useLocation() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _locating = true);
    final service = ref.read(locationServiceProvider);
    final result = await service.current();
    final db = await ref.read(cityDatabaseProvider.future);
    if (!mounted) return;
    setState(() => _locating = false);
    switch (result.outcome) {
      case LocationOutcome.found:
        final near = db.nearest(result.lat!, result.lng!);
        if (near == null) {
          showToast(context, l10n.locationFailed);
          return;
        }
        // The device's own position (rounded to ~1 km), named after the
        // nearest city and in its time zone.
        double round(double v) => (v * 100).roundToDouble() / 100;
        await _pick(
          near.copyWith(
            lat: round(result.lat!),
            lng: round(result.lng!),
            fromGps: true,
          ),
          'gps',
        );
      case LocationOutcome.denied:
        showToast(context, l10n.locationDenied);
      case LocationOutcome.deniedForever:
      case LocationOutcome.disabled:
        final open = await showConfirmDialog(
          context,
          title: l10n.locationOffTitle,
          message: result.outcome == LocationOutcome.disabled
              ? l10n.locationDisabledBody
              : l10n.locationDeniedForeverBody,
          confirmLabel: l10n.openSettings,
        );
        if (open) await service.openSettings();
      case LocationOutcome.unavailable:
        showToast(context, l10n.locationFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final db = ref.watch(cityDatabaseProvider);
    final lang = ref.watch(languageProvider);
    final recents = ref.watch(recentPlacesProvider).value ?? const [];
    final query = _query.text.trim();
    final List<Place> results;
    if (db.value == null) {
      results = const [];
    } else if (query.isEmpty) {
      results = [
        for (final name in _suggestions[lang] ?? _suggestions['en']!)
          ...db.value!.search(name, limit: 1),
      ];
    } else {
      results = db.value!.search(query);
    }
    final children = <Widget>[
      TextField(
        key: const ValueKey('city-search'),
        controller: _query,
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
      const Gap(Space.sm),
      _Tile(
        icon: Icons.my_location_rounded,
        title: l10n.useMyLocation,
        subtitle: l10n.useMyLocationHint,
        trailing: _locating
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              )
            : null,
        onTap: _locating ? null : _useLocation,
      ),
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
      _Header(query.isEmpty ? l10n.popularCities : l10n.searchResults),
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
          onTap: () => _pick(p, query.isEmpty ? 'suggested' : 'search'),
        ),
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

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.xxs, Space.lg, 0, Space.xs),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.sm,
      ),
      child: Row(
        children: [
          IconBubble(icon: icon, color: theme.colorScheme.primary, size: 38),
          const Gap(Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                if (subtitle != null)
                  Text(subtitle!, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          ?trailing,
        ],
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
  });

  final Place place;
  final String lang;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final region = place.regionIn(lang);
    final name = place.nameIn(lang);
    final detail = [
      if (region != null && region != name) region,
      place.country,
    ].join(', ');
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      semanticLabel: '$name, $detail',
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
                  Text(detail, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Text(_flag(place.country), style: const TextStyle(fontSize: 20)),
          ],
        ),
      ),
    );
  }
}

/// Regional-indicator flag for an ISO country code.
String _flag(String cc) => cc.length != 2
    ? ''
    : String.fromCharCodes(cc.toUpperCase().codeUnits.map((c) => c + 127397));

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
