import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../focus_ring.dart';

/// A fluid grid, as the CSS `repeat(auto-fill, minmax(min, 1fr))`: as many
/// columns of at least [minItemWidth] as fit the width, all of the same
/// width, `space-3` apart (or [spacing]).
///
/// [minItemWidth] grows with the system text size (the text scaler), so the
/// grid drops columns when the text is enlarged instead of cutting it. The
/// items of a row share the height of the tallest one, like the cells of a
/// CSS grid.
///
/// Builds every item (no lazy building): for a screen of cards. A long
/// list builds its own `SliverGrid` with [columnsFor].
class DsFluidGrid extends StatelessWidget {
  const DsFluidGrid({
    super.key,
    required this.minItemWidth,
    required this.children,
    this.spacing,
    this.scaleWithText = true,
  });

  /// The minimum width of an item at text size 1.0.
  final double minItemWidth;

  final List<Widget> children;

  /// Gap between rows and columns; `space-3` when null.
  final double? spacing;

  /// Whether [minItemWidth] grows with the text scaler (default true).
  final bool scaleWithText;

  /// How many columns of at least [minItemWidth] fit [width] with [gap]
  /// between them (at least one).
  static int columnsFor(
    double width, {
    required double minItemWidth,
    required double gap,
  }) {
    if (!width.isFinite) return 1;
    return math.max(1, ((width + gap) / (minItemWidth + gap)).floor());
  }

  /// [minItemWidth] as the [context] scales it, when [scaleWithText].
  static double scaledMinWidth(
    BuildContext context,
    double minItemWidth, {
    bool scaleWithText = true,
  }) => scaleWithText
      ? MediaQuery.textScalerOf(context).scale(minItemWidth)
      : minItemWidth;

  @override
  Widget build(BuildContext context) {
    final ds = dsTokensOf(context);
    final gap = spacing ?? ds.space.s3;
    final min = scaledMinWidth(
      context,
      minItemWidth,
      scaleWithText: scaleWithText,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = columnsFor(
          constraints.maxWidth,
          minItemWidth: min,
          gap: gap,
        );
        final rows = <Widget>[];
        for (var start = 0; start < children.length; start += columns) {
          final end = math.min(start + columns, children.length);
          if (rows.isNotEmpty) rows.add(SizedBox(height: gap));
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = start; i < start + columns; i++) ...[
                    if (i > start) SizedBox(width: gap),
                    Expanded(
                      child: i < end ? children[i] : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}
