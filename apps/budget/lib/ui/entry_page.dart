import 'dart:async';
import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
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

/// Opens the add screen (or [entry]'s editor) and follows up: a short
/// confirmation at the top after saving (the row lights up on Home), undo
/// after a delete. Never an ad: saving is the core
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
      ref.read(justSavedProvider.notifier).mark(saved.id);
      showConfirmation(
        context,
        l10n.entryAdded(name, money.format(saved.amount)),
      );
      _maybeAskForReview(ref);
    case EntrySaved(entry: final saved):
      ref.read(justSavedProvider.notifier).mark(saved.id);
      showConfirmation(context, l10n.entryUpdated);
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

  /// Taken off each key's height so the form above the keypad fits
  /// without scrolling (short phones, large text), down to [kMinKeyHeight].
  /// Worked out again whenever the screen, text size or kind changes.
  double _keyTrim = 0;
  Object? _trimmedFor;

  /// Set while the screen closes itself (saved, deleted, discarded), so
  /// the "discard?" check doesn't stop it.
  bool _leaving = false;

  bool get _isNew => widget.entryId == null;

  /// Whether leaving now would lose something: an amount or a note typed
  /// into a new entry, any change to one being edited.
  bool get _dirty {
    final input = _input;
    final note = _note.text.trim();
    final original = _original;
    if (_isNew) return (input != null && !input.isEmpty) || note.isNotEmpty;
    if (original == null || input == null) return false;
    final category = resolveCategory(
      original.categoryId,
      ref.read(categoryIdsProvider),
    );
    return input.minor != original.amount ||
        note != original.note ||
        _day != original.day ||
        _kind != original.kind ||
        (_kind == EntryKind.expense && _categoryId != category);
  }

  /// Back, the close button or a swipe with something typed: asks first.
  Future<void> _confirmLeave() async {
    final l10n = AppLocalizations.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(
          !_isNew
              ? l10n.discardChangesTitle
              : _kind == EntryKind.income
              ? l10n.discardIncomeTitle
              : l10n.discardExpenseTitle,
        ),
        content: Text(l10n.discardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: Text(l10n.keepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(c).colorScheme.error,
            ),
            child: Text(l10n.discard),
          ),
        ],
      ),
    );
    if (discard != true || !mounted) return;
    ref.track('entry_discarded', {'new': _isNew});
    _leave(null);
  }

  /// Closes the screen with [result], past the "discard?" check.
  void _leave(EntryResult? result) {
    setState(() => _leaving = true);
    // Opened by a link (nothing under it): go home instead.
    if (context.canPop()) {
      context.pop(result);
    } else {
      context.go('/');
    }
  }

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
    if (mounted) _leave(EntrySaved(saved, isNew: original == null));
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
    if (mounted) _leave(EntryDeleted(original));
  }

  /// Shortens the keys by what the form above them overflows (it reports
  /// its scroll extent after each layout), so it fits without scrolling.
  bool _fitForm(ScrollMetricsNotification n, double keyHeight) {
    if (n.depth != 0) return false; // the category strip, sideways
    final over = n.metrics.maxScrollExtent;
    final room = keyHeight - kMinKeyHeight - _keyTrim;
    if (over > 0.5 && room > 0.5) {
      setState(() => _keyTrim += math.min(room, (over / 4).ceilToDouble()));
    }
    return false;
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
          if (mounted) _leave(null);
        });
      }
    }
    final input = _input ??= AmountInput(money.digits);
    final income = _kind == EntryKind.income;
    final showKeypad = !_noteFocus.hasFocus;

    final size = MediaQuery.sizeOf(context);
    // Short phones (360 × 640 and the like) get tighter gaps and a
    // smaller amount so the categories keep room above the keypad.
    final compact = size.height < 700;
    final gap = compact ? Space.xs : Space.md;
    final edge = compact ? Space.xxs : Space.sm;
    final textFactor = MediaQuery.textScalerOf(context).scale(100) / 100;
    final keyHeight = keyHeightFor(context);
    final trimKey = (size, textFactor, income);
    if (trimKey != _trimmedFor) {
      _trimmedFor = trimKey;
      _keyTrim = 0;
    }

    final header = Padding(
      padding: const EdgeInsets.fromLTRB(Space.sm, Space.xs, Space.sm, 0),
      child: Row(
        children: [
          CircleIconButton(
            icon: Icons.close_rounded,
            tooltip: core.commonClose,
            onPressed: () => Navigator.of(context).maybePop(),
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
    );

    final toggle = SegmentedButton<EntryKind>(
      showSelectedIcon: false,
      style: compact
          ? const ButtonStyle(visualDensity: VisualDensity.compact)
          : null,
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
    );

    final dayAndNote = Row(
      children: [
        ActionChip(
          avatar: const Icon(Icons.calendar_today_rounded, size: 18),
          label: Text(dayLabel(context, _day, today)),
          tooltip: l10n.pickDay,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
              contentPadding: const EdgeInsets.symmetric(
                horizontal: Space.md,
                vertical: Space.sm,
              ),
              prefixIcon: const Icon(Icons.edit_note_rounded, size: 20),
            ),
            // Rebuilds the "discard?" check as the note fills or empties.
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _noteFocus.unfocus(),
          ),
        ),
      ],
    );

    // Everything above the keypad: the toggle on top, the amount in the
    // middle, day, note and categories just above the keys. When it
    // doesn't fit, the keys get shorter (see [_fitForm]); past that it
    // scrolls as a whole, fading out under the title, never over it.
    final form = LayoutBuilder(
      builder: (context, box) => NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => _fitForm(n, keyHeight),
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: const [
              Colors.transparent,
              Colors.black,
              Colors.black,
              Colors.transparent,
            ],
            stops: [0, edge / rect.height, 1 - edge / rect.height, 1],
          ).createShader(rect),
          child: SingleChildScrollView(
            key: const ValueKey('entry-form'),
            padding: EdgeInsets.symmetric(vertical: edge),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(0, box.maxHeight - 2 * edge),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Center(child: toggle),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Space.page,
                      vertical: gap,
                    ),
                    child: AmountDisplay(
                      input: input,
                      money: money,
                      color: income ? brand.success : null,
                      size: compact ? 44 : 52,
                    ).animate().fadeIn(duration: Motion.normal),
                  ),
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Space.page,
                        ),
                        child: dayAndNote,
                      ),
                      if (!income) ...[
                        Gap(gap),
                        _CategoryPicker(
                          // Three rows of chips on tall phones, two otherwise.
                          rows: size.height >= 760 * textFactor ? 3 : 2,
                          selected: _categoryId,
                          onSelect: (id) => setState(() => _categoryId = id),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return PopScope<EntryResult>(
      canPop: _leaving || !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        body: AuroraBackground(
          intensity: 0.8,
          child: SafeArea(
            child: Column(
              children: [
                header,
                Expanded(child: form),
                if (showKeypad)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.page - Space.xxs,
                    ),
                    child: AmountKeypad(
                      money: money,
                      keyHeight: keyHeight - _keyTrim,
                      onKey: (k) => setState(() => _input = input.press(k)),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    Space.page,
                    compact ? Space.xs : Space.sm,
                    Space.page,
                    compact ? Space.xs : Space.sm,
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
      ),
    );
  }
}

/// Every category as a chip (most used first) and "New", in [rows]
/// rows that scroll sideways together: all of them stay reachable
/// however many there are, and none hides under the keypad. The picked
/// one is scrolled into view.
class _CategoryPicker extends ConsumerStatefulWidget {
  const _CategoryPicker({
    required this.rows,
    required this.selected,
    required this.onSelect,
  });

  final int rows;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  ConsumerState<_CategoryPicker> createState() => _CategoryPickerState();
}

class _CategoryPickerState extends ConsumerState<_CategoryPicker> {
  final _scroll = ScrollController();
  final _selectedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  @override
  void didUpdateWidget(_CategoryPicker old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _reveal(animate: true),
      );
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Scrolls sideways (only) until the picked chip is fully visible.
  void _reveal({bool animate = false}) {
    if (!mounted || !_scroll.hasClients) return;
    final chip = _selectedKey.currentContext?.findRenderObject();
    if (chip is! RenderBox || !chip.attached) return;
    final viewport = RenderAbstractViewport.maybeOf(chip);
    if (viewport == null) return;
    final position = _scroll.position;
    // Offsets that put the chip at the leading and at the trailing edge.
    final leading = viewport.getOffsetToReveal(chip, 0).offset;
    final trailing = viewport.getOffsetToReveal(chip, 1).offset;
    if (position.pixels >= trailing && position.pixels <= leading) return;
    final target = viewport
        .getOffsetToReveal(chip, 0.5)
        .offset
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    if (animate) {
      _scroll.animateTo(
        target,
        duration: Motion.normal,
        curve: Motion.standard,
      );
    } else {
      _scroll.jumpTo(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(categoriesByUseProvider);
    final chips = <Widget>[
      for (final (i, c) in categories.indexed)
        CategoryChip(
          key: c.id == widget.selected ? _selectedKey : ValueKey(c.id),
          emoji: c.emoji,
          label: categoryName(l10n, c),
          color: Color(c.color),
          selected: widget.selected == c.id,
          onTap: () {
            Haptics.selection();
            widget.onSelect(c.id);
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
          if (id != null) widget.onSelect(id);
        },
      ),
    ];
    // Column by column, so the most used fill the first screenful.
    final rows = widget.rows.clamp(1, chips.length);
    final lines = [
      for (var r = 0; r < rows; r++)
        [for (var i = r; i < chips.length; i += rows) chips[i]],
    ];
    return SingleChildScrollView(
      key: const ValueKey('category-strip'),
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Space.page),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (r, line) in lines.indexed)
            Padding(
              padding: EdgeInsets.only(top: r == 0 ? 0 : Space.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (i, chip) in line.indexed) ...[
                    if (i > 0) const Gap(Space.xs),
                    // A bound for the chip's ellipsis (the strip itself
                    // is as wide as its chips).
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 220),
                      child: chip,
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
