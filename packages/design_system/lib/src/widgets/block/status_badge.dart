import 'package:flutter/material.dart';

import '../../colors.dart';
import '../../focus_ring.dart';
import '../../icons.dart';

/// Tone of a [DsStatusBadge] (`StatusBadgeProps.tone`): the `-soft`
/// background and the text and icon color.
enum DsTone {
  /// `success` on `success-soft`.
  success,

  /// `warning` on `warning-soft`.
  warning,

  /// `danger` on `danger-soft`.
  danger,

  /// `info` on `info-soft`: in progress (waiting, syncing).
  info,

  /// `ink` on `surface-alt`.
  neutral,

  /// `brand-strong` on `brand-soft`.
  brand;

  /// The (background, foreground) pair of this tone in [colors].
  (Color, Color) colorsOf(DsColors colors) => switch (this) {
    success => (colors.successSoft, colors.success),
    warning => (colors.warningSoft, colors.warning),
    danger => (colors.dangerSoft, colors.danger),
    info => (colors.infoSoft, colors.info),
    neutral => (colors.surfaceAlt, colors.ink),
    brand => (colors.brandSoft, colors.brandStrong),
  };
}

/// A status badge (`StatusBadge` of the design system): an icon and a word
/// on the `-soft` background of the [tone], in the color of the tone. The
/// color never carries the meaning alone.
///
/// Not tappable; one per card (the most serious state wins). A pure visual
/// composer: the app gives the [label], a short word (up to 2 words), and
/// the [icon] (`Symbols.*_rounded`).
class DsStatusBadge extends StatelessWidget {
  const DsStatusBadge({
    super.key,
    required this.tone,
    required this.icon,
    required this.label,
  });

  final DsTone tone;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ds = dsTokensOf(context);
    final (background, foreground) = tone.colorsOf(ds.colors);
    final word = label;

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: word,
      child: ConstrainedBox(
        // a minimum: the badge grows with the text
        constraints: const BoxConstraints(minHeight: 32),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(ds.radius.full),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: ds.space.s2,
              end: ds.space.s3,
              top: ds.space.s1,
              bottom: ds.space.s1,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DsIcon(icon, size: 20, color: foreground),
                SizedBox(width: ds.space.s1),
                Flexible(
                  child: Text(
                    word,
                    style: ds.text.label.copyWith(color: foreground),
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
