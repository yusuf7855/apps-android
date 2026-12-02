import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/fold.dart';
import '../data/places.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';

/// Turkey the way Diyanet lists it: one of the 81 provinces (by name or
/// licence-plate code), then one of its districts. Pops with the [Place].
Future<Place?> pickTurkishDistrict(BuildContext context) => Navigator.of(
  context,
  rootNavigator: true,
).push<Place>(MaterialPageRoute(builder: (_) => const ProvincesPage()));

class ProvincesPage extends ConsumerStatefulWidget {
  const ProvincesPage({super.key});

  @override
  ConsumerState<ProvincesPage> createState() => _ProvincesPageState();
}

class _ProvincesPageState extends ConsumerState<ProvincesPage> {
  final _query = TextEditingController();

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

  Future<void> _open(Province province) async {
    final place = await Navigator.of(context).push<Place>(
      MaterialPageRoute(builder: (_) => DistrictsPage(province: province)),
    );
    if (place != null && mounted) Navigator.of(context).pop(place);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final db = ref.watch(cityDatabaseProvider).value;
    final q = fold(_query.text.trim());
    final all = db?.turkishProvinces ?? const <Province>[];
    final plate = int.tryParse(q);
    final shown = q.isEmpty
        ? all
        : [
            for (final p in all)
              if (plate != null ? p.plate == plate : fold(p.name).startsWith(q))
                p,
          ];
    return _ListPage(
      title: l10n.provincesTitle,
      hint: l10n.provinceSearchHint,
      query: _query,
      empty: q.isNotEmpty && shown.isEmpty
          ? l10n.noDistrictFound(_query.text.trim())
          : null,
      loading: db == null,
      itemCount: shown.length,
      itemBuilder: (context, i) {
        final p = shown[i];
        return _Row(
          key: ValueKey('province-${p.plate}'),
          leading: _PlateBadge(plate: p.plate),
          title: p.name,
          subtitle: l10n.districtCount(p.districtCount),
          onTap: () => _open(p),
        );
      },
    );
  }
}

class DistrictsPage extends ConsumerStatefulWidget {
  const DistrictsPage({super.key, required this.province});

  final Province province;

  @override
  ConsumerState<DistrictsPage> createState() => _DistrictsPageState();
}

class _DistrictsPageState extends ConsumerState<DistrictsPage> {
  final _query = TextEditingController();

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final db = ref.watch(cityDatabaseProvider).value;
    final all = db?.districtsOf(widget.province) ?? const <Place>[];
    final q = fold(_query.text.trim());
    final shown = q.isEmpty
        ? all
        : [
            for (final p in all)
              if (fold(p.name).split(' ').any((w) => w.startsWith(q)) ||
                  fold(p.name).startsWith(q))
                p,
          ];
    return _ListPage(
      title: widget.province.name,
      hint: l10n.districtSearchHint,
      query: _query,
      empty: q.isNotEmpty && shown.isEmpty
          ? l10n.noDistrictFound(_query.text.trim())
          : null,
      loading: db == null,
      itemCount: shown.length,
      itemBuilder: (context, i) {
        final p = shown[i];
        // The centre comes first; one lookup, not one per row.
        final kind = identical(p, all.first)
            ? db!.kindOf(p)
            : PlaceKind.district;
        return _Row(
          key: ValueKey('district-${p.name}'),
          leading: Icon(
            kind.isCentre ? Icons.location_city_rounded : Icons.place_outlined,
            color: kind.isCentre
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
          ),
          title: p.name,
          subtitle: switch (kind) {
            PlaceKind.provinceCentre => l10n.provinceCentre,
            PlaceKind.metroCentre => l10n.cityCentre,
            _ => null,
          },
          onTap: () => Navigator.of(context).pop(p),
        );
      },
    );
  }
}

/// A searchable list under an app bar.
class _ListPage extends StatelessWidget {
  const _ListPage({
    required this.title,
    required this.hint,
    required this.query,
    required this.itemCount,
    required this.itemBuilder,
    required this.loading,
    this.empty,
  });

  final String title;
  final String hint;
  final TextEditingController query;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final bool loading;
  final String? empty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.page,
                Space.xs,
                Space.page,
                Space.xs,
              ),
              child: TextField(
                key: const ValueKey('browse-search'),
                controller: query,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: hint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: query.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: MaterialLocalizations.of(context)
                              .deleteButtonTooltip,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: query.clear,
                        ),
                ),
              ),
            ),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : empty != null
                  ? Padding(
                      padding: const EdgeInsets.all(Space.xl),
                      child: Text(
                        empty!,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                    )
                  : ListView.builder(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(
                        Space.sm,
                        0,
                        Space.sm,
                        Space.xxl,
                      ),
                      itemCount: itemCount,
                      itemBuilder: itemBuilder,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.leading,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final Widget leading;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: SizedBox(width: 40, child: Center(child: leading)),
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      shape: const RoundedRectangleBorder(borderRadius: Radii.mdAll),
      onTap: onTap,
    );
  }
}

/// "34" in a small rounded box, like the code on a Turkish number plate.
class _PlateBadge extends StatelessWidget {
  const _PlateBadge({required this.plate});

  final int plate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: 38,
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.25)),
      ),
      alignment: Alignment.center,
      child: Text(
        plate.toString().padLeft(2, '0'),
        style: theme.textTheme.labelLarge?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w800,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
