import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast.dart';
import 'package:uuid/uuid.dart';

import '../l10n/gen/app_localizations.dart';

/// Starter feature: a simple list stored in the local document database.
/// Replace it with the app's real feature.
class Item {
  const Item(this.id, this.text, this.createdAt);
  final String id;
  final String text;
  final DateTime createdAt;

  Map<String, Object?> toMap() => {
    'text': text,
    'createdAt': createdAt.millisecondsSinceEpoch,
  };

  static Item fromMap(String id, Map<String, Object?> m) => Item(
    id,
    m['text'] as String? ?? '',
    DateTime.fromMillisecondsSinceEpoch((m['createdAt'] as num?)?.toInt() ?? 0),
  );
}

final itemStoreProvider = Provider<DocStore<Item>>(
  (ref) => DocStore<Item>(
    ref.watch(localDbProvider),
    'items',
    fromMap: Item.fromMap,
    toMap: (i) => i.toMap(),
  ),
);

final itemsProvider = StreamProvider<List<Item>>(
  (ref) => ref
      .watch(itemStoreProvider)
      .watchAll(finder: Finder(sortOrders: [SortOrder('createdAt', false)])),
);

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final text = await showAppSheet<String>(
      context,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(hintText: l10n.itemHint),
              onSubmitted: (v) => Navigator.of(c).pop(v),
            ),
            const Gap(Space.md),
            GradientButton(
              label: l10n.addItem,
              icon: Icons.add_rounded,
              onPressed: () => Navigator.of(c).pop(controller.text),
            ),
          ],
        ),
      ),
    );
    if (text == null || text.trim().isEmpty) return;
    final id = const Uuid().v4();
    await ref
        .read(itemStoreProvider)
        .put(id, Item(id, text.trim(), DateTime.now()));
    ref.track('item_added');
    Haptics.success();
    await ref.read(adsServiceProvider).onAction('item_added');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(itemsProvider).value ?? const <Item>[];
    final locale = Localizations.localeOf(context).toLanguageTag();
    return AppPage(
      title: l10n.homeTitle,
      overline: l10n.itemCount(items.length),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _add(context, ref),
        tooltip: l10n.addItem,
        child: const Icon(Icons.add_rounded),
      ),
      slivers: [
        if (items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              emoji: '✨',
              title: l10n.emptyTitle,
              message: l10n.emptyBody,
              actionLabel: l10n.addItem,
              onAction: () => _add(context, ref),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.all(Space.page),
            sliver: SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) => const Gap(Space.sm),
              itemBuilder: (context, i) => Dismissible(
                key: ValueKey(items[i].id),
                onDismissed: (_) =>
                    ref.read(itemStoreProvider).delete(items[i].id),
                child: AppCard(
                  child: Row(
                    children: [
                      IconBubble(
                        icon: Icons.bookmark_rounded,
                        color: Theme.of(context).colorScheme.primary,
                        size: 40,
                      ),
                      const Gap(Space.md),
                      Expanded(child: Text(items[i].text)),
                      Text(
                        DateFormat.MMMd(locale).format(items[i].createdAt),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: Motion.stagger * i).slideY(begin: 0.1),
            ),
          ),
      ],
    );
  }
}
