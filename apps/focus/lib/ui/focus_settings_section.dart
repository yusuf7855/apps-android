import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/notification_access.dart';
import '../state/providers.dart';
import 'format.dart';
import 'labels.dart';

/// Timer rows injected into the shared settings screen: session lengths
/// (premium), daily goal, auto-start, alerts and labels.
class FocusSettingsSection extends ConsumerWidget {
  const FocusSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final profile = ref.watch(profileProvider);
    final settings = ref.watch(timerSettingsProvider);
    final custom = ref.watch(customDurationsProvider);
    final labels = ref.watch(customLabelsProvider);
    final repo = ref.read(focusRepositoryProvider);
    final value = theme.textTheme.titleMedium;
    // Alerts are on only with notifications allowed: turned off in the
    // system settings, the switch shows off and says why.
    final allowed = ref.watch(notificationsAllowedProvider).value ?? true;

    Future<void> save(FocusProfile Function(FocusProfile p) update) =>
        repo.saveProfile(update(ref.read(profileProvider)));

    return SettingsGroup(
      title: l10n.timerSection,
      children: [
        SettingsTile(
          icon: Icons.timer_rounded,
          color: const Color(0xFF65A30D),
          title: l10n.durations,
          subtitle: l10n.durationsSub,
          trailing: _Trailing(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!custom) ...[const PremiumBadge(), const Gap(Space.xs)],
                Text(
                  '${settings.focus.inMinutes} · '
                  '${settings.shortBreak.inMinutes} · '
                  '${settings.longBreak.inMinutes}',
                  style: value,
                ),
              ],
            ),
          ),
          onTap: () async {
            if (!ref.read(customDurationsProvider)) {
              await context.push('/paywall?source=durations');
              return;
            }
            final p = ref.read(profileProvider);
            final result = await showAppSheet<FocusProfile>(
              context,
              builder: (_) => DurationsSheet(profile: p),
            );
            if (result == null || result == p) return;
            ref.track('durations_changed', {
              'focus': result.focusMinutes,
              'short': result.shortBreakMinutes,
              'long': result.longBreakMinutes,
            });
            await save(
              (p) => p.copyWith(
                focusMinutes: result.focusMinutes,
                shortBreakMinutes: result.shortBreakMinutes,
                longBreakMinutes: result.longBreakMinutes,
              ),
            );
          },
        ),
        SettingsTile(
          icon: Icons.flag_rounded,
          color: const Color(0xFFF59E0B),
          title: l10n.dailyGoal,
          subtitle: l10n.dailyGoalSub,
          trailing: _Trailing(
            Text(l10n.sessions(profile.dailyGoal), style: value),
          ),
          onTap: () async {
            final goal = await showAppSheet<int>(
              context,
              builder: (_) => GoalSheet(
                initial: profile.dailyGoal,
                focusMinutes: settings.focus.inMinutes,
              ),
            );
            if (goal == null) return;
            ref.track('goal_changed', {'goal': goal});
            await save((p) => p.copyWith(dailyGoal: goal));
          },
        ),
        SettingsSwitchTile(
          icon: Icons.coffee_rounded,
          color: const Color(0xFF0EA5E9),
          title: l10n.autoStartBreaks,
          subtitle: l10n.autoStartBreaksSub,
          value: profile.autoStartBreaks,
          onChanged: (v) => save((p) => p.copyWith(autoStartBreaks: v)),
        ),
        SettingsSwitchTile(
          icon: Icons.replay_rounded,
          color: const Color(0xFF8B5CF6),
          title: l10n.autoStartFocus,
          subtitle: l10n.autoStartFocusSub,
          value: profile.autoStartFocus,
          onChanged: (v) => save((p) => p.copyWith(autoStartFocus: v)),
        ),
        SettingsSwitchTile(
          icon: Icons.notifications_active_rounded,
          color: const Color(0xFFEF4444),
          title: l10n.alerts,
          subtitle: profile.alerts && !allowed
              ? l10n.alertsBlocked
              : l10n.alertsSub,
          value: profile.alerts && allowed,
          onChanged: (v) async {
            if (v && !await allowNotificationsForAlerts(context, ref)) {
              return;
            }
            ref.track('alerts_toggle', {'on': v});
            await save((p) => p.copyWith(alerts: v));
          },
        ),
        SettingsTile(
          icon: Icons.sell_rounded,
          color: const Color(0xFF14B8A6),
          title: l10n.manageLabels,
          subtitle: l10n.labelsSub(labels.length),
          onTap: () => showAppSheet<void>(
            context,
            builder: (_) => const ManageLabelsSheet(),
          ),
        ),
      ],
    );
  }
}

/// A settings value that shrinks to fit instead of squeezing the title
/// (large text, long translations).
class _Trailing extends StatelessWidget {
  const _Trailing(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: MediaQuery.sizeOf(context).width * 0.3,
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: child,
    ),
  );
}

/// A − value + stepper row.
class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.format,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final String Function(int) format;
  final ValueChanged<int> onChanged;

  void _move(int delta) {
    // Snap to the step grid, so 1 → 5 → 10 and 90 → 85.
    final raw = delta > 0
        ? (value ~/ step + 1) * step
        : ((value + step - 1) ~/ step - 1) * step;
    final next = raw.clamp(min, max);
    if (next == value) return;
    Haptics.selection();
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.titleSmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          CircleIconButton(
            icon: Icons.remove_rounded,
            tooltip: '${l10n.less}: $label',
            onPressed: value > min ? () => _move(-1) : null,
          ),
          SizedBox(
            width: 92,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                format(value),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          CircleIconButton(
            icon: Icons.add_rounded,
            tooltip: '${l10n.more}: $label',
            onPressed: value < max ? () => _move(1) : null,
          ),
        ],
      ),
    );
  }
}

/// Focus 5–90 min, breaks 1–30 min (premium).
class DurationsSheet extends StatefulWidget {
  const DurationsSheet({super.key, required this.profile});

  final FocusProfile profile;

  @override
  State<DurationsSheet> createState() => _DurationsSheetState();
}

class _DurationsSheetState extends State<DurationsSheet> {
  late FocusProfile _p = widget.profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    String minutes(int m) => l10n.minutesShort(m);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.durations,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const Gap(Space.md),
            _Stepper(
              label: l10n.phaseFocus,
              value: _p.focusMinutes,
              min: kMinFocusMinutes,
              max: kMaxFocusMinutes,
              step: 5,
              format: minutes,
              onChanged: (v) => setState(() => _p = _p.copyWith(focusMinutes: v)),
            ),
            _Stepper(
              label: l10n.phaseShortBreak,
              value: _p.shortBreakMinutes,
              min: kMinBreakMinutes,
              max: kMaxBreakMinutes,
              step: 1,
              format: minutes,
              onChanged: (v) =>
                  setState(() => _p = _p.copyWith(shortBreakMinutes: v)),
            ),
            _Stepper(
              label: l10n.phaseLongBreak,
              value: _p.longBreakMinutes,
              min: kMinBreakMinutes,
              max: kMaxBreakMinutes,
              step: 5,
              format: minutes,
              onChanged: (v) =>
                  setState(() => _p = _p.copyWith(longBreakMinutes: v)),
            ),
            const Gap(Space.xs),
            Text(
              l10n.longBreakNote(kLongBreakEvery),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (_p.hasCustomDurations)
              Center(
                child: TextButton(
                  onPressed: () => setState(
                    () => _p = _p.copyWith(
                      focusMinutes: kDefaultFocusMinutes,
                      shortBreakMinutes: kDefaultShortBreakMinutes,
                      longBreakMinutes: kDefaultLongBreakMinutes,
                    ),
                  ),
                  child: Text(l10n.resetDurations),
                ),
              ),
            const Gap(Space.md),
            GradientButton(
              label: core.commonSave,
              icon: Icons.check_rounded,
              onPressed: () => Navigator.of(context).pop(_p),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sessions a day.
class GoalSheet extends StatefulWidget {
  const GoalSheet({
    super.key,
    required this.initial,
    required this.focusMinutes,
  });

  final int initial;

  /// The focus length, for "about 1 h 40 min of focus".
  final int focusMinutes;

  @override
  State<GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends State<GoalSheet> {
  late int _goal = widget.initial;

  void _step(int delta) {
    final next = (_goal + delta).clamp(kMinDailyGoal, kMaxDailyGoal);
    if (next == _goal) return;
    Haptics.selection();
    setState(() => _goal = next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.dailyGoal, style: theme.textTheme.titleLarge),
            const Gap(Space.xs),
            Text(
              l10n.goalHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Gap(Space.lg),
            Row(
              children: [
                CircleIconButton(
                  icon: Icons.remove_rounded,
                  tooltip: l10n.less,
                  onPressed: _goal > kMinDailyGoal ? () => _step(-1) : null,
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: Motion.fast,
                    child: FittedBox(
                      key: ValueKey(_goal),
                      fit: BoxFit.scaleDown,
                      child: Text(
                        l10n.sessions(_goal),
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
                CircleIconButton(
                  icon: Icons.add_rounded,
                  tooltip: l10n.more,
                  onPressed: _goal < kMaxDailyGoal ? () => _step(1) : null,
                ),
              ],
            ),
            const Gap(Space.xs),
            Text(
              l10n.goalAbout(
                formatDuration(
                  l10n,
                  Duration(minutes: _goal * widget.focusMinutes),
                ),
              ),
              style: theme.textTheme.bodySmall,
            ),
            const Gap(Space.xl),
            GradientButton(
              label: core.commonSave,
              icon: Icons.check_rounded,
              onPressed: () => Navigator.of(context).pop(_goal),
            ),
          ],
        ),
      ),
    );
  }
}
