import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// [child] in an app with the design system [theme] (default `trial`), the
/// text scaled by [scale] and the animations still (the loading spinner).
Widget dsApp(
  Widget child, {
  DsThemeData theme = DsThemes.trial,
  double scale = 1,
  double? width,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildDsTheme(theme),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true),
      child: child!,
    ),
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: width == null ? child : SizedBox(width: width, child: child),
        ),
      ),
    ),
  );
}

/// Font sizes (before the text scaler) of every painted text span.
List<(String, double)> paintedFontSizes(WidgetTester tester) {
  final sizes = <(String, double)>[];
  for (final paragraph
      in tester.allRenderObjects.whereType<RenderParagraph>()) {
    paragraph.text.visitChildren((span) {
      final size = span.style?.fontSize;
      if (size != null) sizes.add((span.toPlainText(), size));
      return true;
    });
  }
  return sizes;
}

/// No painted text below `small` (14px).
void expectNoTextBelow14(WidgetTester tester) {
  for (final (text, size) in paintedFontSizes(tester)) {
    expect(size, greaterThanOrEqualTo(14), reason: '"$text" is ${size}px');
  }
}

/// The painter of the focus ring around [finder], or null when it is off.
DsFocusRingPainter? focusRingOf(WidgetTester tester, Finder finder) {
  final ring = find.ancestor(of: finder, matching: find.byType(DsFocusRing));
  final paint = tester.widget<CustomPaint>(
    find.descendant(of: ring.first, matching: find.byType(CustomPaint)).first,
  );
  return paint.foregroundPainter as DsFocusRingPainter?;
}

/// Whether the [DsFocusRing] around [finder] is showing.
bool ringShowing(WidgetTester tester, Finder finder) =>
    focusRingOf(tester, finder) != null;
