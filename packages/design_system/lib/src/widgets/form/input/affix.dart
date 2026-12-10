import 'package:flutter/material.dart';

import '../../../focus_ring.dart';

/// A text before or after the value of a field ("kg", "%"): 18/24
/// semibold in `ink-muted`, out of the semantics (the label says the unit).
/// The value keeps its own padding, so only the outer side is padded.
class DsFieldAffix extends StatelessWidget {
  const DsFieldAffix(this.text, {super.key, this.trailing = false});

  final String text;

  /// After the value (a suffix).
  final bool trailing;

  @override
  Widget build(BuildContext context) {
    final ds = dsTokensOf(context);
    final side = ds.space.s4;

    return ExcludeSemantics(
      child: Padding(
        padding: trailing
            ? EdgeInsetsDirectional.only(end: side)
            : EdgeInsetsDirectional.only(start: side),
        child: Text(
          text,
          style: ds.text.subtitle.copyWith(color: ds.colors.inkMuted),
        ),
      ),
    );
  }
}
