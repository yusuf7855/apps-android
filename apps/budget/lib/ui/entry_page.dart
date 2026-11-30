import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/money.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'categories.dart';
import 'format.dart';
import 'keypad.dart';
import 'widgets.dart';

/// What the entry screen did.
sealed class EntryResult {
  const EntryResult();
}

final class EntrySaved extends EntryResult {
  const EntrySaved(this.entry, {required this.isNew});

  final Entry entry;
  final bool isNew;
}

final class EntryDeleted extends EntryResult {
  const EntryDeleted(this.entry);

  final Entry entry;
}

/// Opens the add screen (or [entry]'s editor) and follows up: a toast
/// after saving, undo after a delete. Never an ad: saving is the core
/// action.
Future<void> openEntry(
  BuildContext context,
  WidgetRef ref, {
  Entry? entry,
  EntryKind kind = EntryKind.expense,
}) async {
  final result = await context.push<EntryResult>(
    entry != null
        ? '/entry/${entry.id}'
        : kind == EntryKind.income
        ? '/entry/new?kind=income'
        : '/entry/new',
  );
  if (result == null || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  switch (result) {
    case EntrySaved(entry: final saved, isNew: true):
      final money = Money(ref.read(currencyProvider), localeTag(context));
      final name = saved.isIncome
          ? l10n.income
          : categoryName(
              l10n,
              displayCategory(saved, ref.read(categoriesByIdProvider)),
            );
      showToast(
        context,
        l10n.entryAdded(name, money.format(saved.amount)),
        icon: Icons.check_circle_rounded,
      );
      _maybeAskForReview(ref);
    case EntrySaved():
      showToast(context, l10n.entryUpdated);
    case EntryDeleted(entry: final deleted):
      final repo = ref.read(budgetRepositoryProvider);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.entryDeleted),
            action: SnackBarAction(
              label: l10n.undo,
              onPressed: () => repo.save(deleted),
            ),
          ),
        );
  }
}

/// A good moment for a rating: logging regularly and still within the
/// budget (the review service decides whether it is time).
void _maybeAskForReview(WidgetRef ref) {
  final status = ref.read(budgetStatusProvider);
  if (!status.hasBudget || status.over) return;
  if (ref.read(allEntriesProvider).length < 8) return;
  final review = ref.read(reviewServiceProvider);
  unawaited(
    Future<void>.delayed(const Duration(milliseconds: 1200))
        .then((_) => review.maybeRequestReview(trigger: 'under_budget')),
  );
}

/// Add an expense (or income) in three taps: amount, category (the last
/// one is already picked), save. Also edits and deletes an entry.
class EntryPage extends ConsumerStatefulWidget {
  const EntryPage({super.key, this.entryId, this.kind = EntryKind.expense});

  /// Null for a new entry.
  final String? entryId;
  final EntryKind kind;

  @override
  ConsumerState<EntryPage> createState() => _EntryPageState();
}

class _EntryPageState extends ConsumerState<EntryPage> {
  final _note = TextEditingController();
  final _noteFocus = FocusNode();
  Entry? _original;
  late EntryKind _kind = widget.kind;
  AmountInput? _input;
  late String _categoryId = ref.read(lastCategoryProvider);
  late DateTime _day = ref.read(todayProvider);
  bool _saving = false;

  bool get _isNew => widget.entryId == null;

  @override
  void initState() {
    super.initState();
    _noteFocus.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _note.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  /// Fills the form from the entry being edited (once it has loaded).
  void _load(Entry e, int digits) {
    _original = e;
    _kind = e.kind;
    _input = AmountInput.fromMinor(e.amount, digits);
    _categoryId = resolveCategory(e.categoryId, ref.read(categoryIdsProvider));
    _day = e.day;
    _note.text = e.note;
  }

  Future<void> _pickDay() async {
    final today = ref.read(todayProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(today.year - 5),
      lastDate: today,
    );
    if (picked != null && mounted) setState(() => _day = picked);
  }

  Future<void> _save() async {
    final input = _input;
    if (input == null || !input.isValid || _saving) return;
    setState(() => _saving = true);
    final repo = ref.read(budgetRepositoryProvider);
    await repo.ensureCurrency(ref.read(deviceCurrencyProvider));
    final original = _original;
    final category = _kind == EntryKind.expense ? _categoryId : null;
    final Entry saved;
    if (original == null) {
      saved = await repo.add(
        amount: input.minor,
        day: _day,
        kind: _kind,
        categoryId: category,
        note: _note.text,
      );
      ref.track(
        'entry_added',
        entryProps(saved, today: ref.read(todayProvider)),
      );
    } else {
      saved = original.copyWith(
        amount: input.minor,
        day: _day,
        kind: _kind,
        categoryId: () => category,
        note: _note.text,
      );
      if (saved != original) {
        await repo.save(saved);
        ref.track('entry_edited', entryProps(saved));
      }
    }
    Haptics.success();
    if (mounted) context.pop(EntrySaved(saved, isNew: original == null));
  }

  Future<void> _delete() async {
    final original = _original;
    if (original == null) return;
    final l10n = AppLocalizations.of(context);
    final ok = await showConfirmDialog(
      context,
      title: l10n.deleteEntryTitle,
      message: l10n.deleteEntryBody,
      confirmLabel: CoreLocalizations.of(context).commonDelete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await ref.read(budgetRepositoryProvider).remove(original.id);
    ref.track('entry_deleted', {'kind': original.kind.name});
    Haptics.light();
    if (mounted) context.pop(EntryDeleted(original));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final money = moneyOf(context, ref);
    final today = ref.watch(todayProvider);

    if (!_isNew && _original == null) {
      final entry = ref.watch(entryByIdProvider(widget.entryId!));
      if (entry != null) {
        _load(entry, money.digits);
      } else if (ref.watch(entriesStreamProvider).hasValue) {
        // Deleted meanwhile (or a stale link).
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.pop();
        });
      }
    }
    final input = _input ??= AmountInput(money.digits);
    final income = _kind == EntryKind.income;
    final showKeypad = !_noteFocus.hasFocus;

    return Scaffold(
      body: AuroraBackground(
        intensity: 0.8,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.sm,
                  Space.xs,
                  Space.sm,
                  0,
                ),
                child: Row(
                  children: [
                    CircleIconButton(
                      icon: Icons.close_rounded,
                      tooltip: core.commonClose,
                      onPressed: () => context.pop(),
                    ),
                    Expanded(
                      child: Text(
                        !_isNew
                            ? l10n.editEntry
                            : income
                            ? l10n.newIncome
                            : l10n.newExpense,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    if (_isNew)
                      const SizedBox(width: 44)
                    else
                      CircleIconButton(
                        icon: Icons.delete_outline_rounded,
                        tooltip: l10n.deleteEntry,
                        onPressed: _delete,
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    Space.page,
                    Space.sm,
                    Space.page,
                    Space.sm,
                  ),
                  children: [
                    Center(
                      child: SegmentedButton<EntryKind>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: EntryKind.expense,
                            label: Text(l10n.expense),
                            icon: const Icon(Icons.south_west_rounded),
                          ),
                          ButtonSegment(
                            value: EntryKind.income,
                            label: Text(l10n.income),
                            icon: const Icon(Icons.north_east_rounded),
                          ),
                        ],
                        selected: {_kind},
                        onSelectionChanged: (s) {
                          Haptics.selection();
                          setState(() => _kind = s.first);
                        },
                      ),
                    ),
                    const Gap(Space.md),
                    AmountDisplay(
                      input: input,
                      money: money,
                      color: income ? brand.success : null,
                      size: 50,
                    ).animate().fadeIn(duration: Motion.normal),
                    const Gap(Space.md),
                    Row(
                      children: [
                        ActionChip(
                          avatar: const Icon(
                            Icons.calendar_today_rounded,
                            size: 18,
                          ),
                          label: Text(dayLabel(context, _day, today)),
                          tooltip: l10n.pickDay,
                          onPressed: _pickDay,
                        ),
                        const Gap(Space.sm),
                        Expanded(
                          child: TextField(
                            controller: _note,
                            focusNode: _noteFocus,
                            maxLength: kMaxNoteLength,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(
                              hintText: l10n.noteHint,
                              counterText: '',
                              isDense: true,
                              prefixIcon: const Icon(
                                Icons.edit_note_rounded,
                                size: 20,
                              ),
                            ),
                            onSubmitted: (_) => _noteFocus.unfocus(),
                          ),
                        ),
                      ],
                    ),
                    if (!income) ...[
                      const Gap(Space.md),
                      _CategoryPicker(
                        selected: _categoryId,
                        onSelect: (id) => setState(() => _categoryId = id),
                      ),
                    ],
                  ],
                ),
              ),
              if (showKeypad)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Space.page - Space.xxs,
                  ),
                  child: AmountKeypad(
                    money: money,
                    keyHeight: keyHeightFor(context),
                    onKey: (k) => setState(() => _input = input.press(k)),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.page,
                  Space.sm,
                  Space.page,
                  Space.sm,
                ),
                child: GradientButton(
                  label: core.commonSave,
                  icon: Icons.check_rounded,
                  loading: _saving,
                  onPressed: input.isValid ? _save : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Every category as a chip (most used first) and "New".
class _CategoryPicker extends ConsumerWidget {
  const _CategoryPicker({required this.selected, required this.onSelect});

  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(categoriesByUseProvider);
    return Wrap(
      spacing: Space.xs,
      runSpacing: Space.xs,
      children: [
        for (final (i, c) in categories.indexed)
          CategoryChip(
            key: ValueKey(c.id),
            emoji: c.emoji,
            label: categoryName(l10n, c),
            color: Color(c.color),
            selected: selected == c.id,
            onTap: () {
              Haptics.selection();
              onSelect(c.id);
            },
          ).animate().fadeIn(delay: (10 * i.clamp(0, 20)).ms),
        CategoryChip(
          key: const ValueKey('add'),
          emoji: '',
          icon: Icons.add_rounded,
          label: l10n.addCategory,
          color: Theme.of(context).colorScheme.primary,
          selected: false,
          onTap: () async {
            final id = await createCustomCategory(context, ref);
            if (id != null) onSelect(id);
          },
        ),
      ],
    );
  }
}
