import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('factorForWidth: 1.25 from 1920px up', () {
    expect(DsDistanceScale.factorForWidth(1919), 1);
    expect(DsDistanceScale.factorForWidth(1920), DsDistanceScale.wideFactor);
  });

  test('scaleDsTokens scales space, size and text; colors and radii stay', () {
    final base = DsTokens.of(DsThemes.trial);
    expect(scaleDsTokens(base, 1), same(base));
    final scaled = scaleDsTokens(base, 1.25);
    expect(scaled.space.s4, 20);
    expect(scaled.size.touchMin, 60);
    expect(scaled.text.body.fontSize, 20);
    expect(scaled.colors, base.colors);
    expect(scaled.radius, base.radius);
    expect(scaled.stroke, base.stroke);
  });

  testWidgets('the scope replaces the DsTokens of the theme', (tester) async {
    late DsTokens read;
    late double factor;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildDsTheme(DsThemes.trial),
        home: DsDistanceScale(
          factor: 1.25,
          child: Builder(
            builder: (context) {
              read = context.ds;
              factor = DsDistanceScale.of(context);
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(factor, 1.25);
    expect(read.space.s4, 20);
    expect(read.colors, DsThemes.trial.colors);
  });
}
