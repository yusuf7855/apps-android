import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/money.dart';
import '../l10n/gen/app_localizations.dart';
import 'format.dart';
import 'widgets.dart';

/// The big typed amount with the currency symbol on the locale's side.
class AmountDisplay extends StatelessWidget {
  const AmountDisplay({
    super.key,
    required this.input,
    required this.money,
    this.color,
    this.size = 52,
  });

  final AmountInput input;
  final Money money;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final faded = theme.colorScheme.onSurfaceVariant;
    final main = TextStyle(
      fontSize: size,
      height: 1.1,
      fontWeight: FontWeight.w800,
      letterSpacing: -1,
      color: input.isEmpty ? faded.withValues(alpha: 0.5) : color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final symbol = TextStyle(
      fontSize: size * 0.5,
      fontWeight: FontWeight.w700,
      color: faded,
    );
    final number = input.display(money);
    return Semantics(
      liveRegion: true,
      label: input.isEmpty ? null : money.format(input.minor, decimals: true),
      child: ExcludeSemantics(
        child: SizedBox(
          height: size * 1.3,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
              TextSpan(
                children: [
                  if (money.symbolFirst)
                    TextSpan(text: '${money.symbol} ', style: symbol),
                  TextSpan(text: number, style: main),
                  if (!money.symbolFirst)
                    TextSpan(text: ' ${money.symbol}', style: symbol),
                ],
              ),
              maxLines: 1,
              textScaler: TextScaler.noScaling,
            ),
          ),
        ),
      ),
    );
  }
}

/// 1–9, the decimal separator (or `000` for currencies without
/// decimals), 0 and backspace. Long-press backspace clears.
class AmountKeypad extends StatelessWidget {
  const AmountKeypad({
    super.key,
    required this.money,
    required this.onKey,
    this.keyHeight = 56,
  });

  final Money money;
  final ValueChanged<String> onKey;
  final double keyHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final extra = money.digits > 0
        ? AmountInput.decimalKey
        : AmountInput.thousandKey;
    final rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      [extra, '0', AmountInput.backspaceKey],
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in rows)
          Row(
            children: [
              for (final key in row)
                Expanded(
                  child: _Key(
                    height: keyHeight,
                    label: switch (key) {
                      AmountInput.decimalKey => money.decimalSeparator,
                      AmountInput.thousandKey => '000',
                      _ => key,
                    },
                    icon: key == AmountInput.backspaceKey
                        ? Icons.backspace_outlined
                        : null,
                    tooltip: key == AmountInput.backspaceKey
                        ? l10n.keypadBackspace
                        : null,
                    onTap: () => onKey(key),
                    onLongPress: key == AmountInput.backspaceKey
                        ? () {
                            for (var i = 0; i < 16; i++) {
                              onKey(AmountInput.backspaceKey);
                            }
                          }
                        : null,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.height,
    required this.label,
    required this.onTap,
    this.icon,
    this.tooltip,
    this.onLongPress,
  });

  final double height;
  final String label;
  final IconData? icon;
  final String? tooltip;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final child = Padding(
      padding: const EdgeInsets.all(Space.xxs),
      child: Material(
        color: theme.colorScheme.surfaceContainerLow.withValues(alpha: 0.8),
        borderRadius: Radii.mdAll,
        child: InkWell(
          borderRadius: Radii.mdAll,
          onTap: () {
            Haptics.selection();
            onTap();
          },
          onLongPress: onLongPress,
          child: SizedBox(
            height: height,
            child: Center(
              child: icon != null
                  ? Icon(icon, size: 24, color: theme.colorScheme.onSurface)
                  : Text(
                      label,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      textScaler: TextScaler.noScaling,
                    ),
            ),
          ),
        ),
      ),
    );
    return tooltip == null ? child : Tooltip(message: tooltip, child: child);
  }
}

/// Key height that fits the screen: roomy on tall phones, compact on
/// small ones.
double keyHeightFor(BuildContext context) =>
    (MediaQuery.sizeOf(context).height * 0.07).clamp(42.0, 60.0);

/// The shortest a key gets when the add screen needs the room.
const kMinKeyHeight = 36.0;

/// Asks for an amount (monthly budget, a category limit). Returns the
/// amount in minor units, 0 for "none" ([clearLabel]), null when dismissed.
Future<int?> showAmountSheet(
  BuildContext context, {
  required String title,
  String? hint,
  required int initial,
  required String clearLabel,
}) => openSheet<int>(
  context,
  builder: (_) => _AmountSheet(
    title: title,
    hint: hint,
    initial: initial,
    clearLabel: clearLabel,
  ),
);

class _AmountSheet extends ConsumerStatefulWidget {
  const _AmountSheet({
    required this.title,
    required this.hint,
    required this.initial,
    required this.clearLabel,
  });

  final String title;
  final String? hint;
  final int initial;
  final String clearLabel;

  @override
  ConsumerState<_AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends ConsumerState<_AmountSheet> {
  AmountInput? _input;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final core = CoreLocalizations.of(context);
    final money = moneyOf(context, ref);
    final input = _input ??= AmountInput.fromMinor(
      widget.initial,
      money.digits,
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            if (widget.hint != null) ...[
              const Gap(Space.xxs),
              Text(
                widget.hint!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const Gap(Space.md),
            AmountDisplay(input: input, money: money, size: 44),
            const Gap(Space.md),
            AmountKeypad(
              money: money,
              keyHeight: keyHeightFor(context) - 4,
              onKey: (k) => setState(() => _input = input.press(k)),
            ),
            const Gap(Space.md),
            GradientButton(
              label: core.commonSave,
              icon: Icons.check_rounded,
              onPressed: input.isValid
                  ? () => Navigator.of(context).pop(input.minor)
                  : null,
            ),
            if (widget.initial > 0) ...[
              const Gap(Space.xs),
              TextButton(
                onPressed: () => Navigator.of(context).pop(0),
                child: Text(widget.clearLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
