import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/habit.dart';
import '../data/habit_repository.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/notification_access.dart';
import '../state/providers.dart';
import 'habit_actions.dart';

class _Template {
  const _Template(this.emoji, this.name, this.color, {this.goal = 1});
  final String emoji;
  final String Function(AppLocalizations) name;
  final int color;
  final int goal;
}

final _templates = <_Template>[
  _Template('💧', (l) => l.tplWater, 0xFF0EA5E9, goal: 8),
  _Template('📚', (l) => l.tplRead, 0xFF7C5CFF),
  _Template('🚶', (l) => l.tplWalk, 0xFF22C55E),
  _Template('🧘', (l) => l.tplMeditate, 0xFF14B8A6),
  _Template('🌅', (l) => l.tplWakeUp, 0xFFF59E0B),
  _Template('🤸', (l) => l.tplStretch, 0xFFEC4899),
  _Template('✍️', (l) => l.tplJournal, 0xFFA855F7),
  _Template('📵', (l) => l.tplNoPhone, 0xFF6366F1),
  _Template('💊', (l) => l.tplVitamins, 0xFFFF6B6B),
  _Template('🗣️', (l) => l.tplLanguage, 0xFFF97316),
];

class HabitEditorPage extends ConsumerStatefulWidget {
  const HabitEditorPage({super.key, this.habitId});

  /// Null when creating a new habit.
  final String? habitId;

  @override
  ConsumerState<HabitEditorPage> createState() => _HabitEditorPageState();
}

class _HabitEditorPageState extends ConsumerState<HabitEditorPage> {
  final _name = TextEditingController();
  Habit? _original;
  String _emoji = '✅';
  int _color = kHabitColors.first;
  bool _everyDay = true;
  Set<int> _weekdays = {1, 2, 3, 4, 5};
  int _goal = 1;
  int? _reminder;
  bool _saving = false;
  bool _showErrors = false;

  /// What the form held when it opened; leaving with anything else asks
  /// first.
  late final Object _initial;

  /// Set while the screen closes itself (saved, deleted, discarded), so
  /// the "discard?" check doesn't stop it.
  bool _leaving = false;

  bool get _isNew => widget.habitId == null;

  Object get _snapshot => (
    _name.text.trim(),
    _emoji,
    _color,
    _everyDay,
    _everyDay ? '' : (_weekdays.toList()..sort()).join(','),
    _goal,
    _reminder,
  );

  bool get _dirty => _snapshot != _initial;

  @override
  void initState() {
    super.initState();
    final id = widget.habitId;
    if (id != null) {
      final habit = (ref.read(allHabitsProvider).value ?? const <Habit>[])
          .where((h) => h.id == id)
          .firstOrNull;
      if (habit != null) {
        _original = habit;
        _name.text = habit.name;
        _emoji = habit.emoji;
        _color = habit.color;
        _everyDay = habit.everyDay;
        if (!habit.everyDay) _weekdays = habit.weekdays.toSet();
        _goal = habit.goal;
        _reminder = habit.reminderMinutes;
      }
    }
    _initial = _snapshot;
    _name.addListener(() => setState(() {}));
  }

  /// Back, the close button or a swipe with something typed or changed:
  /// asks first.
  Future<void> _confirmLeave() async {
    final l10n = AppLocalizations.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(_isNew ? l10n.discardHabitTitle : l10n.discardChangesTitle),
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
    ref.track('habit_discarded', {'new': _isNew});
    _leave();
  }

  /// Closes the editor, past the "discard?" check. Opened by a link
  /// (nothing under it), it goes home instead.
  void _leave() {
    setState(() => _leaving = true);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _applyTemplate(_Template t, AppLocalizations l10n) {
    Haptics.selection();
    setState(() {
      _name.text = t.name(l10n);
      _emoji = t.emoji;
      _color = t.color;
      _goal = t.goal;
    });
    ref.track('template_used', {'emoji': t.emoji});
  }

  Future<void> _pickReminder() async {
    final initial = _reminder ?? 9 * 60;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    );
    if (picked != null) {
      setState(() => _reminder = picked.hour * 60 + picked.minute);
    }
  }

  /// On only once notifications are allowed: a refusal keeps it off and
  /// says why (see [allowNotificationsForReminder]).
  Future<void> _toggleReminder(bool on) async {
    if (!on) {
      setState(() => _reminder = null);
      return;
    }
    if (!await allowNotificationsForReminder(context, ref)) return;
    if (!mounted) return;
    setState(() => _reminder = _reminder ?? 9 * 60);
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty || (!_everyDay && _weekdays.isEmpty)) {
      setState(() => _showErrors = true);
      Haptics.heavy();
      return;
    }
    setState(() => _saving = true);
    final repo = ref.read(habitRepositoryProvider);
    final weekdays = _everyDay ? <int>[] : (_weekdays.toList()..sort());
    final original = _original;
    final habit = original == null
        ? Habit(
            id: HabitRepository.newId(),
            name: name,
            emoji: _emoji,
            color: _color,
            weekdays: weekdays,
            goal: _goal,
            reminderMinutes: _reminder,
            createdAt: DateTime.now(),
            order: await repo.nextOrder(),
          )
        : original.copyWith(
            name: name,
            emoji: _emoji,
            color: _color,
            weekdays: weekdays,
            goal: _goal,
            reminderMinutes: () => _reminder,
          );
    await repo.save(habit);
    ref.track(original == null ? 'habit_created' : 'habit_edited', {
      'emoji': _emoji,
      'goal': _goal,
      'every_day': _everyDay,
      'reminder': _reminder != null,
    });
    if (!mounted) return;
    Haptics.success();
    _leave();
    // Natural break after finishing a flow: allowed interstitial slot.
    await ref.read(adsServiceProvider).onAction('habit_saved');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    final isPremium = ref.watch(premiumUnlockedProvider);
    final color = Color(_color);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final nameMissing = _showErrors && _name.text.trim().isEmpty;
    final daysMissing = _showErrors && !_everyDay && _weekdays.isEmpty;
    // A reminder only rings with notifications allowed: blocked, the
    // switch shows off and says why (the time is kept for when they are
    // allowed again).
    final allowed = ref.watch(notificationsAllowedProvider).value ?? true;
    final reminderOn = _reminder != null && allowed;

    final scaffold = Scaffold(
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
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: Text(
                        _isNew ? l10n.newHabit : l10n.editHabit,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(width: 44),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    Space.page,
                    Space.lg,
                    Space.page,
                    Space.xxl,
                  ),
                  children: [
                    Center(
                      child: IconBubble(emoji: _emoji, color: color, size: 96)
                          .animate(key: ValueKey('$_emoji$_color'))
                          .scaleXY(
                            begin: 0.8,
                            duration: 500.ms,
                            curve: Curves.elasticOut,
                          ),
                    ),
                    const Gap(Space.lg),
                    TextField(
                      controller: _name,
                      autofocus: _isNew,
                      maxLength: 40,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      style: theme.textTheme.titleMedium,
                      decoration: InputDecoration(
                        hintText: l10n.habitNameHint,
                        counterText: '',
                        errorText: nameMissing ? l10n.nameRequired : null,
                      ),
                    ),
                    if (_isNew) ...[
                      SectionHeader(l10n.templates),
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          clipBehavior: Clip.none,
                          itemCount: _templates.length,
                          separatorBuilder: (_, _) => const Gap(Space.xs),
                          itemBuilder: (context, i) {
                            final t = _templates[i];
                            return ActionChip(
                              avatar: Text(t.emoji),
                              label: Text(t.name(l10n)),
                              onPressed: () => _applyTemplate(t, l10n),
                            );
                          },
                        ),
                      ),
                    ],
                    SectionHeader(l10n.icon),
                    AppCard(
                      padding: const EdgeInsets.all(Space.sm),
                      child: Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final e in kHabitEmojis)
                            Pressable(
                              onTap: () => setState(() => _emoji = e),
                              semanticLabel: e,
                              child: AnimatedContainer(
                                duration: Motion.fast,
                                width: 46,
                                height: 46,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: e == _emoji
                                      ? color.withValues(alpha: 0.2)
                                      : Colors.transparent,
                                  borderRadius: Radii.smAll,
                                  border: e == _emoji
                                      ? Border.all(color: color, width: 2)
                                      : null,
                                ),
                                child: Text(
                                  e,
                                  style: const TextStyle(fontSize: 24),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SectionHeader(l10n.color),
                    Wrap(
                      spacing: Space.sm,
                      runSpacing: Space.sm,
                      children: [
                        for (var i = 0; i < kHabitColors.length; i++)
                          _ColorDot(
                            color: Color(kHabitColors[i]),
                            selected: kHabitColors[i] == _color,
                            locked: !isPremium && i >= kFreeColorCount,
                            lockedLabel: l10n.lockedColor,
                            onTap: () {
                              if (!isPremium && i >= kFreeColorCount) {
                                context.push('/paywall?source=habit_color');
                                return;
                              }
                              setState(() => _color = kHabitColors[i]);
                            },
                          ),
                      ],
                    ),
                    SectionHeader(l10n.frequency),
                    SegmentedButton<bool>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(value: true, label: Text(l10n.everyDay)),
                        ButtonSegment(
                          value: false,
                          label: Text(l10n.specificDays),
                        ),
                      ],
                      selected: {_everyDay},
                      onSelectionChanged: (v) {
                        Haptics.selection();
                        setState(() => _everyDay = v.first);
                      },
                    ),
                    AnimatedSize(
                      duration: Motion.normal,
                      curve: Motion.standard,
                      child: _everyDay
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.only(top: Space.md),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      for (var d = 1; d <= 7; d++)
                                        _DayToggle(
                                          // 2024-01-01 was a Monday.
                                          label: DateFormat.E(locale)
                                              .format(DateTime(2024, 1, d)),
                                          selected: _weekdays.contains(d),
                                          color: color,
                                          onTap: () => setState(() {
                                            _weekdays.contains(d)
                                                ? _weekdays.remove(d)
                                                : _weekdays.add(d);
                                          }),
                                        ),
                                    ],
                                  ),
                                  if (daysMissing)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        top: Space.xs,
                                      ),
                                      child: Text(
                                        l10n.pickAtLeastOneDay,
                                        style: TextStyle(
                                          color: theme.colorScheme.error,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                    ),
                    SectionHeader(l10n.dailyGoal),
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.md,
                        vertical: Space.xs,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.timesPerDay(_goal),
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          IconButton.filledTonal(
                            onPressed: _goal > 1
                                ? () => setState(() => _goal--)
                                : null,
                            icon: const Icon(Icons.remove_rounded),
                          ),
                          SizedBox(
                            width: 36,
                            child: AnimatedCount(
                              value: _goal,
                              duration: Motion.fast,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          IconButton.filledTonal(
                            onPressed: _goal < 20
                                ? () => setState(() => _goal++)
                                : null,
                            icon: const Icon(Icons.add_rounded),
                          ),
                        ],
                      ),
                    ),
                    SectionHeader(l10n.reminder),
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.md,
                        vertical: Space.xs,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.notifications_active_rounded,
                            color: color,
                          ),
                          const Gap(Space.sm),
                          Expanded(
                            child: Pressable(
                              onTap: reminderOn ? _pickReminder : null,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: Space.sm,
                                ),
                                child: Text(
                                  _reminder != null && !allowed
                                      ? l10n.reminderBlocked
                                      : !reminderOn
                                      ? l10n.reminderOff
                                      : TimeOfDay(
                                          hour: _reminder! ~/ 60,
                                          minute: _reminder! % 60,
                                        ).format(context),
                                  style: _reminder != null && !allowed
                                      ? theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.error,
                                        )
                                      : theme.textTheme.titleSmall,
                                ),
                              ),
                            ),
                          ),
                          Switch(value: reminderOn, onChanged: _toggleReminder),
                        ],
                      ),
                    ),
                    if (!_isNew && _original != null) ...[
                      const Gap(Space.xxl),
                      TextButton.icon(
                        onPressed: () async {
                          final deleted = await confirmDeleteHabit(
                            context,
                            ref,
                            _original!,
                          );
                          if (!deleted || !context.mounted) return;
                          setState(() => _leaving = true);
                          context.go('/');
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                        ),
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: Text(l10n.deleteHabit),
                      ),
                    ],
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.page,
                    Space.xs,
                    Space.page,
                    Space.sm,
                  ),
                  child: GradientButton(
                    label: core.commonSave,
                    icon: Icons.check_rounded,
                    loading: _saving,
                    colors: [color, Color.lerp(color, Colors.white, 0.25)!],
                    onPressed: _save,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return PopScope<Object?>(
      canPop: _leaving || !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: scaffold,
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.locked,
    required this.lockedLabel,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final bool locked;
  final String lockedLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      semanticLabel: locked ? lockedLabel : null,
      child: AnimatedContainer(
        duration: Motion.normal,
        curve: Motion.spring,
        width: 44,
        height: 44,
        padding: EdgeInsets.all(selected ? 4 : 0),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? color : Colors.transparent,
            width: 2.5,
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: locked
              ? const Icon(Icons.lock_rounded, size: 16, color: Colors.white)
              : selected
              ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
              : null,
        ),
      ),
    );
  }
}

class _DayToggle extends StatelessWidget {
  const _DayToggle({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: AnimatedContainer(
        duration: Motion.normal,
        curve: Motion.standard,
        width: 42,
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? color : theme.colorScheme.surfaceContainerLow,
          border: Border.all(
            color: selected ? color : theme.colorScheme.outlineVariant,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          style: theme.textTheme.labelSmall?.copyWith(
            color: selected ? Colors.white : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
