import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../focus_ring.dart';
import '../../icons.dart';
import '../button/rectangular_button.dart';

/// Tone of a [DsFeedback] (`FeedbackProps.tone`).
enum DsFeedbackTone {
  /// After a finished action ("Alterações salvas"):
  /// `success` on `success-soft`.
  success,

  /// Persistent states ("Sem conexão"): `warning` on `warning-soft`.
  warning,

  /// Failures that ask for an action: `danger` on `danger-soft`.
  danger,

  /// Neutral notices, inverted: `on-inverse` on `surface-inverse`.
  info;

  /// The default icon of the tone.
  IconData get icon => switch (this) {
    success => Symbols.check_rounded,
    warning || danger => Symbols.warning_rounded,
    info => Symbols.info_rounded,
  };
}

/// A notice of a result or a situation (`Feedback` of the design system):
/// icon, [title], optional [message] and at most one action, on the `-soft`
/// background of the tone (the inverse surface for [DsFeedbackTone.info]),
/// at most 560px wide.
///
/// The notice is a live region: the screen reader announces it when it
/// shows up. A pure visual composer: the app gives the texts and the action;
/// how long it stays (and where) is the app's.
class DsFeedback extends StatelessWidget {
  const DsFeedback({
    super.key,
    required this.title,
    this.tone = DsFeedbackTone.info,
    this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  final DsFeedbackTone tone;

  /// Short: what happened.
  final String title;

  /// The detail, only when it helps (what to do).
  final String? message;

  /// Overrides the icon of the tone (`Symbols.*_rounded`).
  final IconData? icon;

  /// The one action ("Tentar de novo"), with [onAction].
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ds = dsTokensOf(context);
    final c = ds.colors;
    final (Color background, Color foreground, Color body) = switch (tone) {
      DsFeedbackTone.success => (c.successSoft, c.success, c.ink),
      DsFeedbackTone.warning => (c.warningSoft, c.warning, c.ink),
      DsFeedbackTone.danger => (c.dangerSoft, c.danger, c.ink),
      DsFeedbackTone.info => (c.surfaceInverse, c.onInverse, c.onInverse),
    };
    final action = actionLabel;

    return Semantics(
      container: true,
      liveRegion: true,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(ds.radius.md),
            ),
            child: Padding(
              padding: EdgeInsets.all(ds.space.s4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DsIcon(icon ?? tone.icon, color: foreground),
                  SizedBox(width: ds.space.s3),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: ds.text.label.copyWith(color: foreground),
                        ),
                        if (message != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            message!,
                            style: ds.text.body.copyWith(color: body),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (action != null) ...[
                    SizedBox(width: ds.space.s3),
                    // shares the width: with large text, the label wraps
                    Flexible(
                      flex: 2,
                      child: _Action(
                        label: action,
                        onPressed: onAction,
                        variant: tone == DsFeedbackTone.info
                            ? DsButtonVariant.primary
                            : DsButtonVariant.secondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The action of a [DsFeedback]: a [DsButton] look at `touch-min` (48).
class _Action extends StatelessWidget {
  const _Action({
    required this.label,
    required this.onPressed,
    required this.variant,
  });

  final String label;
  final VoidCallback? onPressed;
  final DsButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final ds = dsTokensOf(context);
    final style =
        DsButton.styleOf(
          ds,
          variant: variant,
          size: DsButtonSize.md,
          padding: EdgeInsets.symmetric(
            horizontal: ds.space.s3,
            vertical: ds.space.s1,
          ),
        ).copyWith(
          minimumSize: WidgetStatePropertyAll(Size.square(ds.size.touchMin)),
        );

    return DsFocusRing(
      child: TextButton(
        onPressed: onPressed,
        style: style,
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
