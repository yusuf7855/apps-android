import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/money.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';
import 'keypad.dart';
import 'widgets.dart';

/// Opens the "new category" sheet, or the paywall once the free custom
/// categories are used up. Returns the new category's id.
Future<String?> createCustomCategory(
  BuildContext context,
  WidgetRef ref,
) async {
  if (!ref.read(canAddCustomCategoryProvider)) {
    await context.push('/paywall?source=categories');
    return null;
  }
  final result = await openSheet<Category>(
    context,
    builder: (_) => const CategorySheet(),
  );
  if (result == null || !context.mounted) return null;
  final category = await ref
      .read(budgetRepositoryProvider)
      .addCategory(
        emoji: result.emoji,
        name: result.name ?? '',
        color: result.color,
      );
  // Only that a category was made: never its name.
  ref.track('category_created');
  Haptics.success();
  if (context.mounted) {
    // At the top: on the add screen a toast would sit on the Save button.
    showConfirmation(
      context,
      AppLocalizations.of(context).categoryCreated(category.name!),
    );
  }
  return category.id;
}

/// Edits [category]: name, emoji and colour of a custom one, the monthly
/// limit of any (premium), or deletes a custom one with undo.
Future<void> editCategory(
  BuildContext context,
  WidgetRef ref,
  Category category,
) async {
  final result = await openSheet<Object>(
    context,
    builder: (_) => CategorySheet(category: category),
  );
  if (!context.mounted) return;
  final repo = ref.read(budgetRepositoryProvider);
  if (result is Category && result != category) {
    await repo.saveCategory(result);
    ref.track('category_edited');
  } else if (result == _deleted) {
    final l10n = AppLocalizations.of(context);
    await repo.removeCategory(category.id);
    ref.track('category_deleted');
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.categoryDeleted),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => repo.saveCategory(category),
          ),
        ),
      );
  }
}

const _deleted = #deleted;

/// New category (emoji, name, colour) or an existing one: its look when
/// custom, its monthly limit always.
class CategorySheet extends ConsumerStatefulWidget {
  const CategorySheet({super.key, this.category});

  final Category? category;

  @override
  ConsumerState<CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends ConsumerState<CategorySheet> {
  late final _name = TextEditingController(text: widget.category?.name);
  late String _emoji = widget.category?.emoji ?? kCategoryEmojis.first;
  late int _color = widget.category?.color ?? _nextColor();

  bool get _isNew => widget.category == null;

  bool get _editable => _isNew || widget.category!.isCustom;

  /// A colour the user's categories don't use yet.
  int _nextColor() {
    final used = {for (final c in ref.read(customCategoriesProvider)) c.color};
    return kCategoryColors.firstWhere(
      (c) => !used.contains(c),
      orElse: () => kCategoryColors.first,
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Category get _result => Category(
    id: widget.category?.id ?? '',
    emoji: _emoji,
    color: _color,
    name: _name.text.trim(),
    createdAt: widget.category?.createdAt,
  );

  void _save() {
    if (_name.text.trim().isEmpty) return;
    Navigator.of(context).pop(_result);
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showConfirmDialog(
      context,
      title: l10n.deleteCategoryTitle(widget.category!.name ?? ''),
      message: l10n.deleteCategoryBody,
      confirmLabel: CoreLocalizations.of(context).commonDelete,
      destructive: true,
    );
    if (ok && mounted) Navigator.of(context).pop(_deleted);
  }

  Future<void> _editLimit(Category category) async {
    if (!ref.read(premiumUnlockedProvider)) {
      await context.push('/paywall?source=category_limit');
      return;
    }
    final l10n = AppLocalizations.of(context);
    final limit = await showAmountSheet(
      context,
      title: l10n.limitTitle(categoryName(l10n, category)),
      initial: ref.read(profileProvider).limits[category.id] ?? 0,
      clearLabel: l10n.removeLimit,
    );
    if (limit == null) return;
    final repo = ref.read(budgetRepositoryProvider);
    await repo.ensureCurrency(ref.read(deviceCurrencyProvider));
    await repo.saveProfile(
      ref.read(profileProvider).withLimit(category.id, limit),
    );
    ref.track('category_limit_set', {'on': limit > 0});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final existing = widget.category;
    final premium = ref.watch(premiumUnlockedProvider);
    final limit = ref.watch(profileProvider).limits[existing?.id];
    final money = moneyOf(context, ref);
    final preview = Category(id: '', emoji: _emoji, color: _color);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isNew
                  ? l10n.newCategory
                  : _editable
                  ? l10n.editCategory
                  : categoryName(l10n, existing),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const Gap(Space.md),
            Center(
              child: CategoryBubble(category: preview, size: 64)
                  .animate(key: ValueKey('$_emoji$_color'))
                  .scaleXY(begin: 0.85, duration: 400.ms, curve: Motion.spring),
            ),
            if (_editable) ...[
              const Gap(Space.md),
              TextField(
                controller: _name,
                autofocus: _isNew,
                maxLength: kMaxCategoryNameLength,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(hintText: l10n.categoryNameHint),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _save(),
              ),
              SectionHeader(l10n.icon),
              EvenGrid(
                key: const ValueKey('emoji-grid'),
                itemSize: 44,
                minGap: Space.xxs,
                children: [
                  for (final e in kCategoryEmojis)
                    Pressable(
                      onTap: () => setState(() => _emoji = e),
                      semanticLabel: e,
                      child: AnimatedContainer(
                        duration: Motion.fast,
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: e == _emoji
                              ? Color(_color).withValues(alpha: 0.18)
                              : null,
                          border: Border.all(
                            color: e == _emoji
                                ? Color(_color)
                                : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          e,
                          style: const TextStyle(fontSize: 22),
                          textScaler: TextScaler.noScaling,
                        ),
                      ),
                    ),
                ],
              ),
              SectionHeader(l10n.color),
              EvenGrid(
                key: const ValueKey('color-grid'),
                itemSize: 36,
                minGap: Space.xs,
                children: [
                  for (final c in kCategoryColors)
                    Pressable(
                      onTap: () => setState(() => _color = c),
                      child: AnimatedContainer(
                        duration: Motion.fast,
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: c == _color
                                ? scheme.onSurface
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: c == _color
                            ? const Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                ],
              ),
            ],
            if (existing != null) ...[
              const Gap(Space.md),
              AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.md,
                  vertical: Space.sm,
                ),
                onTap: () => _editLimit(existing),
                child: Row(
                  children: [
                    Icon(Icons.speed_rounded, color: scheme.primary),
                    const Gap(Space.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.monthlyLimit,
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            l10n.monthlyLimitSub,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (!premium)
                      const PremiumBadge()
                    else
                      Text(
                        limit == null ? l10n.noLimit : money.format(limit),
                        style: theme.textTheme.titleMedium,
                      ),
                  ],
                ),
              ),
            ],
            const Gap(Space.lg),
            if (_editable)
              GradientButton(
                label: _isNew ? l10n.createCategory : core.commonSave,
                icon: Icons.check_rounded,
                onPressed: _name.text.trim().isEmpty ? null : _save,
              )
            else
              GradientButton(
                label: core.commonDone,
                icon: Icons.check_rounded,
                onPressed: () => Navigator.of(context).pop(),
              ),
            if (existing != null && existing.isCustom) ...[
              const Gap(Space.xs),
              TextButton.icon(
                onPressed: _delete,
                style: TextButton.styleFrom(foregroundColor: scheme.error),
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l10n.deleteCategory),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Every category with what went into it this month and, with premium,
/// its monthly limit. Custom ones can be added (3 free), edited and
/// deleted.
class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final money = moneyOf(context, ref);
    final custom = ref.watch(customCategoriesProvider);
    final premium = ref.watch(premiumUnlockedProvider);
    final free = ref.watch(freeCustomCategoriesProvider);
    final totals = ref.watch(currentTotalsProvider).byCategory;
    final limits = ref.watch(categoryLimitsProvider);

    Widget row(Category c, int i) => Padding(
      padding: const EdgeInsets.only(bottom: Space.xs),
      child: _CategoryRow(
        key: ValueKey(c.id),
        category: c,
        spent: totals[c.id] ?? 0,
        limit: limits[c.id],
        money: money,
        onTap: () => editCategory(context, ref, c),
      ).animate().fadeIn(delay: Motion.stagger * i.clamp(0, 10)),
    );

    return AppPage(
      title: l10n.categoriesTitle,
      actions: [
        IconButton.filledTonal(
          tooltip: l10n.newCategory,
          onPressed: () => createCustomCategory(context, ref),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverList.list(
            children: [
              SectionHeader(l10n.yourCategories),
              if (custom.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.sm),
                  child: Text(
                    l10n.noCustomCategories,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              for (final (i, c) in custom.indexed) row(c, i),
              if (!premium)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.xs),
                  child: Text(
                    l10n.freeCategoriesLeft(
                      (free - custom.length).clamp(0, free),
                    ),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              OutlinedButton.icon(
                onPressed: () => createCustomCategory(context, ref),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.newCategory),
              ),
              SectionHeader(l10n.builtInCategories),
              for (final (i, c) in kBuiltInCategories.indexed)
                row(c, i + custom.length),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    super.key,
    required this.category,
    required this.spent,
    required this.limit,
    required this.money,
    required this.onTap,
  });

  final Category category;
  final int spent;
  final int? limit;
  final Money money;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final name = categoryName(l10n, category);
    final limit = this.limit;
    final over = limit != null && spent > limit;
    final detail = limit != null
        ? (over
              ? l10n.overLimit(money.format(spent - limit))
              : l10n.ofLimit(money.format(spent), money.format(limit)))
        : spent > 0
        ? l10n.categorySpent(money.format(spent))
        : l10n.nothingSpent;
    return AppCard(
      onTap: onTap,
      semanticLabel: '$name, $detail',
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.sm,
      ),
      child: Row(
        children: [
          CategoryBubble(category: category, size: 42),
          const Gap(Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: over
                        ? brand.warning
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: over ? FontWeight.w700 : null,
                  ),
                ),
                if (limit != null) ...[
                  const Gap(Space.xxs + 2),
                  ThinBar(
                    value: limit == 0 ? 0 : spent / limit,
                    color: Color(category.color),
                    height: 6,
                  ),
                ],
              ],
            ),
          ),
          const Gap(Space.xs),
          Icon(
            Icons.chevron_right_rounded,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

/// Equal-sized [children] in columns spread evenly across the width, every
/// row starting at the left edge (a centred wrap left the last row adrift).
/// When a slightly smaller column count fills every row, that one is used.
class EvenGrid extends StatelessWidget {
  const EvenGrid({
    super.key,
    required this.itemSize,
    required this.minGap,
    required this.children,
  });

  final double itemSize;
  final double minGap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final n = children.length;
      final fit = math.max(
        1,
        ((box.maxWidth + minGap) / (itemSize + minGap)).floor(),
      );
      var columns = math.min(fit, n);
      for (var k = columns; k >= (columns * 0.7).ceil(); k--) {
        if (n % k == 0) {
          columns = k;
          break;
        }
      }
      // Rounded down a hair so the last column never wraps early.
      final gap = columns < 2
          ? minGap
          : ((box.maxWidth - columns * itemSize) / (columns - 1) * 100)
                    .floorToDouble() /
                100;
      return Wrap(spacing: gap, runSpacing: minGap, children: children);
    },
  );
}
