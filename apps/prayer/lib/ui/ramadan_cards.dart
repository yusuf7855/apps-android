import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../data/calc/prayer_times.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';
import 'widgets.dart';

/// The traditional iftar dua: "O Allah, for You I fasted, in You I believe,
/// on You I rely and with Your provision I break my fast." Its core ("for You
/// I fasted … I break my fast") is narrated by Abu Dawud (Sawm 22, #2358);
/// "in You I believe, on You I rely" is the common popular addition.
const kIftarDuaArabic =
    'اللَّهُمَّ لَكَ صُمْتُ وَبِكَ آمَنْتُ وَعَلَيْكَ تَوَكَّلْتُ وَعَلَى رِزْقِكَ أَفْطَرْتُ';

LinearGradient _ramadanGradient(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: dark
        ? const [Color(0xFF1B1F4B), Color(0xFF3A2A57)]
        : const [Color(0xFF26306E), Color(0xFF5A3D7A)],
  );
}

/// Before Ramadan: how many days are left and when the first sahur is.
class RamadanCountdownCard extends ConsumerWidget {
  const RamadanCountdownCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = ref.watch(ramadanProvider);
    final period = status.period!;
    final days = status.daysUntil!;
    final lang = localeTag(context);
    final start = DateFormat.MMMMEEEEd(lang).format(period.start);
    return AppCard(
      gradient: _ramadanGradient(context),
      padding: const EdgeInsets.all(Space.lg),
      onTap: () => context.push('/imsakiye'),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.ramadanInDays(days),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const Gap(Space.xxs),
                Text(
                  l10n.ramadanStarts(start),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
                if (period.approximate)
                  Text(
                    l10n.ramadanApproximate,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                const Gap(Space.sm),
                Pill(
                  onDark: true,
                  icon: Icons.table_chart_rounded,
                  label: l10n.imsakiyeTitle,
                ),
              ],
            ),
          ),
          const Gap(Space.sm),
          const _Crescent(size: 64),
        ],
      ),
    );
  }
}

/// In Ramadan: the day, today's imsak and iftar, the Night of Power, the
/// iftar dua and the imsakiye.
class RamadanTodayCard extends ConsumerWidget {
  const RamadanTodayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = ref.watch(ramadanProvider);
    final calc = ref.watch(calculatorProvider)!;
    final day = ref.watch(todayTimesProvider)!;
    final white = Colors.white;
    return AppCard(
      gradient: _ramadanGradient(context),
      padding: const EdgeInsets.all(Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.ramadanDay(status.day!),
                  style: theme.textTheme.titleLarge?.copyWith(color: white),
                ),
              ),
              const _Crescent(size: 36),
            ],
          ),
          if (status.isQadrEvening) ...[
            const Gap(Space.xs),
            Pill(
              onDark: true,
              color: kGold,
              icon: Icons.auto_awesome_rounded,
              label: l10n.qadrTonight,
            ),
          ],
          const Gap(Space.md),
          Row(
            children: [
              Expanded(
                child: _TimeBlock(
                  label: l10n.imsakLabel,
                  time: formatClock(context, calc.local(day[Prayer.fajr])),
                ),
              ),
              const Gap(Space.md),
              Expanded(
                child: _TimeBlock(
                  label: l10n.iftarLabel,
                  time: formatClock(context, calc.local(day[Prayer.maghrib])),
                ),
              ),
            ],
          ),
          const Gap(Space.md),
          const IftarDua(onDark: true),
          const Gap(Space.sm),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: white),
              onPressed: () => context.push('/imsakiye'),
              icon: const Icon(Icons.table_chart_rounded, size: 18),
              label: Text(l10n.imsakiyeTitle),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeBlock extends StatelessWidget {
  const _TimeBlock({required this.label, required this.time});

  final String label;
  final String time;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium?.copyWith(
            color: Colors.white.withValues(alpha: 0.75),
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            time,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

/// The iftar dua, folded until tapped: Arabic, a transliteration and the
/// meaning in the app language.
class IftarDua extends StatefulWidget {
  const IftarDua({super.key, this.onDark = false});

  final bool onDark;

  @override
  State<IftarDua> createState() => _IftarDuaState();
}

class _IftarDuaState extends State<IftarDua> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final fg = widget.onDark ? Colors.white : theme.colorScheme.onSurface;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fg.withValues(alpha: 0.08),
        borderRadius: Radii.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Pressable(
            onTap: () => setState(() => _open = !_open),
            semanticLabel: l10n.iftarDuaTitle,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.md,
                vertical: Space.sm,
              ),
              child: Row(
                children: [
                  Icon(Icons.volunteer_activism_rounded, size: 18, color: fg),
                  const Gap(Space.xs),
                  Expanded(
                    child: Text(
                      l10n.iftarDuaTitle,
                      style: theme.textTheme.titleSmall?.copyWith(color: fg),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: Motion.normal,
                    child: Icon(Icons.expand_more_rounded, color: fg),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: Motion.normal,
            curve: Motion.standard,
            alignment: Alignment.topCenter,
            child: !_open
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Space.md,
                      0,
                      Space.md,
                      Space.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(
                            kIftarDuaArabic,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontFamily: kQuranFont,
                              fontSize: 22,
                              height: 1.9,
                              color: fg,
                            ),
                          ),
                        ),
                        const Gap(Space.xs),
                        Text(
                          l10n.iftarDuaTransliteration,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: fg,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const Gap(Space.xs),
                        Text(
                          l10n.iftarDuaMeaning,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: fg.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class EidCard extends StatelessWidget {
  const EidCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AppCard(
      gradient: const LinearGradient(
        colors: [Color(0xFF0F766E), Color(0xFFB7791F)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      padding: const EdgeInsets.all(Space.lg),
      child: Row(
        children: [
          const Text('🌙', style: TextStyle(fontSize: 40)),
          const Gap(Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.eidTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const Gap(Space.xxs),
                Text(
                  l10n.eidBody,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Crescent extends StatelessWidget {
  const _Crescent({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _CrescentPainter()),
  );
}

class _CrescentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [kGold.withValues(alpha: 0.35), kGold.withValues(alpha: 0)],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawCircle(c, r, glow);
    final path = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: c, radius: r * 0.62)),
      Path()..addOval(
        Rect.fromCircle(
          center: c + Offset(r * 0.3, -r * 0.2),
          radius: r * 0.52,
        ),
      ),
    );
    canvas.drawPath(path, Paint()..color = kGold);
  }

  @override
  bool shouldRepaint(_CrescentPainter old) => false;
}
