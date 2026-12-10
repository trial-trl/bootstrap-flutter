import 'package:design_system/design_system.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('WCAG contrast: black on white 21:1, same color 1:1', () {
    expect(
      dsContrast(const Color(0xFF000000), const Color(0xFFFFFFFF)),
      closeTo(21, 1e-9),
    );
    expect(
      dsContrast(const Color(0xFF777777), const Color(0xFF777777)),
      closeTo(1, 1e-9),
    );
  });

  test('hex: round trip, lowercase, alpha ignored, bad input rejected', () {
    expect(dsColorToHex(const Color(0xFFFF6640)), '#ff6640');
    expect(dsColorToHex(const Color(0x80FF6640)), '#ff6640');
    expect(dsColorFromHex('#FF6640'), const Color(0xFFFF6640));
    expect(dsColorFromHex('ff6640'), const Color(0xFFFF6640));
    for (final bad in ['', '#fff', '#ff664', '#ff66400', 'red', '#gg6640']) {
      expect(() => dsColorFromHex(bad), throwsFormatException, reason: bad);
    }
  });

  test('OKLCH: known values and a lossless round trip at 8 bits', () {
    final white = DsOklch.fromColor(const Color(0xFFFFFFFF));
    expect(white.lightness, closeTo(1, 1e-6));
    expect(white.chroma, closeTo(0, 1e-4));
    final coral = DsOklch.fromColor(const Color(0xFFFF6640));
    expect(coral.lightness, closeTo(0.699, 0.001));
    expect(coral.chroma, closeTo(0.194, 0.001));
    expect(coral.hue, closeTo(35.1, 0.1));
    for (final theme in DsThemes.all) {
      for (final color in theme.colors.toMap().values) {
        expect(
          DsOklch.fromColor(color).toColor(),
          color,
          reason: dsColorToHex(color),
        );
      }
    }
  });

  test('OKLCH: out-of-gamut colors keep lightness and hue, lose chroma', () {
    const wild = DsOklch(0.9, 0.4, 30);
    final color = wild.toColor();
    final back = DsOklch.fromColor(color);
    expect(back.lightness, closeTo(0.9, 0.01));
    expect(back.hue, closeTo(30, 3));
    expect(back.chroma, lessThan(0.4));
  });

  test(
    'lightness search: first passing step, deterministic, null at the end',
    () {
      const brand = Color(0xFFFF6640);
      bool readsOnWhite(Color c) =>
          dsContrast(c, const Color(0xFFFFFFFF)) >= 4.5;
      final found = dsSearchLightness(
        brand,
        darker: true,
        accept: readsOnWhite,
      )!;
      expect(readsOnWhite(found), isTrue);
      final previous = DsOklch.fromColor(found)
          .copyWith(
            lightness: DsOklch.fromColor(found).lightness + dsLightnessStep,
          )
          .toColor();
      expect(readsOnWhite(previous), isFalse, reason: 'one step back fails');
      expect(
        dsSearchLightness(brand, darker: true, accept: readsOnWhite),
        found,
      );
      expect(
        dsSearchLightness(brand, darker: false, accept: readsOnWhite),
        isNull,
      );
      expect(
        dsSearchLightness(brand, darker: true, accept: (_) => true),
        brand,
      );
    },
  );

  test('ratios in pt-BR, never rounding a failure up to the minimum', () {
    expect(dsFormatRatio(4.507), '4,51:1');
    expect(dsFormatRatio(2.96), '2,96:1');
    expect(dsFormatRatio(4.497, min: 4.5), '4,49:1');
    expect(dsFormatRatio(4.497), '4,50:1');
  });
}
