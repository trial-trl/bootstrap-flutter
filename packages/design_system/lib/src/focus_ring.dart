import 'package:flutter/material.dart';

import 'ds_tokens.dart';
import 'themes.dart';

/// The [DsTokens] of the nearest theme, or those of [DsThemes.fallback] when
/// the theme was not built by `buildDsTheme` (a plain `MaterialApp`).
DsTokens dsTokensOf(BuildContext context) =>
    Theme.of(context).extension<DsTokens>() ?? DsTokens.of(DsThemes.fallback);

/// When a [DsFocusRing] shows its ring.
enum DsFocusRingMode {
  /// Only when the focus came from the keyboard (the CSS `:focus-visible`):
  /// buttons and other controls that also take touch and mouse.
  visible,

  /// Whenever something inside has the focus (the CSS `:focus-within`):
  /// text fields, where the caret is there for any input.
  within,
}

/// The focus ring of the design system: `focus-ring` (3px) in `focus`,
/// `focus-offset` (2px) away from the control, on every control.
///
/// It wraps the control and watches the focus of its descendants, so the
/// control keeps its own focus node, traversal and semantics; the ring is
/// painted over the surroundings and takes no layout space, like a CSS
/// outline. [focused] overrides the watched state (tests, custom
/// controls). [borderRadius] is the radius of the control (default
/// `radius-md`); the ring follows it, grown by the offset.
class DsFocusRing extends StatefulWidget {
  const DsFocusRing({
    super.key,
    required this.child,
    this.borderRadius,
    this.mode = DsFocusRingMode.visible,
    this.focused,
  });

  final Widget child;

  /// Radius of the control; defaults to `radius-md`.
  final BorderRadius? borderRadius;

  final DsFocusRingMode mode;

  /// Forces the ring on or off; null watches the focus of [child].
  final bool? focused;

  @override
  State<DsFocusRing> createState() => _DsFocusRingState();
}

class _DsFocusRingState extends State<DsFocusRing> {
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightMode);
    super.dispose();
  }

  void _onHighlightMode(FocusHighlightMode mode) {
    if (_hasFocus) setState(() {});
  }

  bool get _showing {
    final forced = widget.focused;
    if (forced != null) return forced;
    if (!_hasFocus) return false;
    return switch (widget.mode) {
      DsFocusRingMode.within => true,
      DsFocusRingMode.visible =>
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = dsTokensOf(context);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (value) => setState(() => _hasFocus = value),
      child: CustomPaint(
        foregroundPainter: _showing
            ? DsFocusRingPainter(
                color: tokens.colors.focus,
                width: tokens.stroke.focusRing,
                offset: tokens.stroke.focusOffset,
                borderRadius:
                    widget.borderRadius ??
                    BorderRadius.circular(tokens.radius.md),
              )
            : null,
        child: widget.child,
      ),
    );
  }
}

/// Paints the ring of [DsFocusRing] around the painted box, [offset] away
/// from it, outside its bounds.
class DsFocusRingPainter extends CustomPainter {
  const DsFocusRingPainter({
    required this.color,
    required this.width,
    required this.offset,
    required this.borderRadius,
  });

  final Color color;
  final double width;
  final double offset;
  final BorderRadius borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    // The stroke is centered on the path: half of it inside, half outside.
    final grow = offset + width / 2;
    final rect = (Offset.zero & size).inflate(grow);
    Radius grown(Radius r) => Radius.elliptical(r.x + grow, r.y + grow);
    final rrect = RRect.fromRectAndCorners(
      rect,
      topLeft: grown(borderRadius.topLeft),
      topRight: grown(borderRadius.topRight),
      bottomLeft: grown(borderRadius.bottomLeft),
      bottomRight: grown(borderRadius.bottomRight),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(DsFocusRingPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.width != width ||
      oldDelegate.offset != offset ||
      oldDelegate.borderRadius != borderRadius;
}
