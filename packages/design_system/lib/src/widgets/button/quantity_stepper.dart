import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../focus_ring.dart';
import '../../icons.dart';

/// Minus, value and plus in one control (`QuantityStepper` of the design
/// system): two `touch-min` (48) buttons and the value in tabular figures,
/// inside a 2px `border-strong` box.
///
/// [value] stays between [min] (default 1) and [max]. At the minimum, the
/// minus becomes "remove" (a trash icon) when [onRemove] is given; without
/// it, the minus is disabled.
///
/// A pure visual composer: the app gives the accessible names, already with
/// the item name ([valueLabel] "Quantidade de ingressos", [decreaseLabel]
/// "Diminuir ingressos", [increaseLabel] "Aumentar ingressos",
/// [removeLabel] "Remover ingressos"). The value reads as "Quantidade de
/// ingressos, 2" and is
/// announced when it changes.
class DsQuantityStepper extends StatelessWidget {
  const DsQuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max,
    required this.valueLabel,
    required this.decreaseLabel,
    required this.increaseLabel,
    this.removeLabel,
    this.onRemove,
  }) : assert(max == null || max >= min),
       assert(onRemove == null || removeLabel != null);

  final int value;

  /// Null disables both buttons.
  final ValueChanged<int>? onChanged;
  final int min;
  final int? max;

  /// Accessible name of the value ("Quantidade de ingressos").
  final String valueLabel;

  /// Accessible name of the minus ("Diminuir ingressos").
  final String decreaseLabel;

  /// Accessible name of the plus ("Aumentar ingressos").
  final String increaseLabel;

  /// Accessible name of the minus at the minimum ("Remover ingressos");
  /// required with [onRemove].
  final String? removeLabel;

  /// Called by the minus at the minimum.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final ds = dsTokensOf(context);
    final atMin = value <= min;
    final removes = atMin && onRemove != null;
    final change = onChanged;

    final VoidCallback? decrease = removes
        ? onRemove
        : atMin || change == null
        ? null
        : () => change(value - 1);
    final atMax = max != null && value >= max!;
    final VoidCallback? increase = atMax || change == null
        ? null
        : () => change(value + 1);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: ds.colors.surface,
        borderRadius: BorderRadius.circular(ds.radius.md),
        border: Border.all(
          color: ds.colors.borderStrong,
          width: ds.stroke.control,
        ),
      ),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _StepButton(
              icon: removes ? Symbols.delete_rounded : Symbols.remove_rounded,
              label: removes ? removeLabel! : decreaseLabel,
              onPressed: decrease,
            ),
            Semantics(
              container: true,
              liveRegion: true,
              label: valueLabel,
              value: '$value',
              child: ExcludeSemantics(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 40),
                  child: Text(
                    '$value',
                    textAlign: TextAlign.center,
                    style: ds.text.subtitle.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: ds.colors.ink,
                    ),
                  ),
                ),
              ),
            ),
            _StepButton(
              icon: Symbols.add_rounded,
              label: increaseLabel,
              onPressed: increase,
            ),
          ],
        ),
      ),
    );
  }
}

/// A 48px button of the stepper: `brand-strong`, `brand-soft` on hover,
/// `ink-muted` with no fill when disabled, and the focus ring.
class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final ds = dsTokensOf(context);
    final style = DsIconButton.styleOf(ds, variant: DsIconButtonVariant.quiet)
        .copyWith(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) =>
                !states.contains(WidgetState.disabled) &&
                    (states.contains(WidgetState.hovered) ||
                        states.contains(WidgetState.pressed))
                ? ds.colors.brandSoft
                : Colors.transparent,
          ),
        );

    return Semantics(
      container: true,
      excludeSemantics: true,
      button: true,
      enabled: onPressed != null,
      label: label,
      onTap: onPressed,
      child: DsFocusRing(
        child: IconButton(
          onPressed: onPressed,
          style: style,
          icon: DsIcon(icon),
        ),
      ),
    );
  }
}
