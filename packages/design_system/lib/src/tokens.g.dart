// GENERATED CODE - DO NOT MODIFY BY HAND.
// Source: tokens/tokens.json. Regenerate with `dart run tool/generate_tokens.dart`.

import 'dart:ui' show Brightness;

import 'package:flutter/painting.dart';

import 'colors.dart';
import 'fonts.dart';
import 'scales.dart';
import 'text.dart';
import 'themes.dart';

/// `trial`: TRIAL.
const DsThemeData dsThemeTrial = DsThemeData(
  id: 'trial',
  name: 'TRIAL',
  brightness: Brightness.light,
  colors: DsColors(
    ground: Color(0xFFF2F2F2),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFE5E5E5),
    surfaceInverse: Color(0xFF333333),
    onInverse: Color(0xFFFFFFFF),
    ink: Color(0xFF333333),
    inkMuted: Color(0xFF555555),
    border: Color(0xFFE5E5E5),
    borderStrong: Color(0xFF808080),
    brand: Color(0xFF1FAD39),
    onBrand: Color(0xFFFFFFFF),
    brandStrong: Color(0xFF1A7F2E),
    brandSoft: Color(0xFFE7F6EA),
    accent: Color(0xFF24C7AA),
    onAccent: Color(0xFF333333),
    success: Color(0xFF1A7F2E),
    successSoft: Color(0xFFE7F6EA),
    warning: Color(0xFF8A5300),
    warningSoft: Color(0xFFFFF1D6),
    danger: Color(0xFFA3002D),
    onDanger: Color(0xFFFFFFFF),
    dangerSoft: Color(0xFFFCE4E4),
    info: Color(0xFF1D5FA8),
    infoSoft: Color(0xFFE1ECF8),
    focus: Color(0xFF333333),
  ),
);

/// `trial-dark`: TRIAL · escuro.
const DsThemeData dsThemeTrialDark = DsThemeData(
  id: 'trial-dark',
  name: 'TRIAL · escuro',
  brightness: Brightness.dark,
  colors: DsColors(
    ground: Color(0xFF151815),
    surface: Color(0xFF1E221E),
    surfaceAlt: Color(0xFF292E29),
    surfaceInverse: Color(0xFFF2F2F2),
    onInverse: Color(0xFF333333),
    ink: Color(0xFFF2F2F2),
    inkMuted: Color(0xFFAABEAA),
    border: Color(0xFF343A34),
    borderStrong: Color(0xFF758675),
    brand: Color(0xFF1FAD39),
    onBrand: Color(0xFFFFFFFF),
    brandStrong: Color(0xFF27B23E),
    brandSoft: Color(0xFF1B391D),
    accent: Color(0xFF24C7AA),
    onAccent: Color(0xFF333333),
    success: Color(0xFF5FD9AA),
    successSoft: Color(0xFF163A2C),
    warning: Color(0xFFF2B84B),
    warningSoft: Color(0xFF3D2E10),
    danger: Color(0xFFFF8A96),
    onDanger: Color(0xFF1F1F1F),
    dangerSoft: Color(0xFF4A1A22),
    info: Color(0xFF8DB8F0),
    infoSoft: Color(0xFF17283D),
    focus: Color(0xFFF2F2F2),
  ),
);

const DsSpace dsSpace = DsSpace(
  s1: 4,
  s2: 8,
  s3: 12,
  s4: 16,
  s5: 24,
  s6: 32,
  s7: 48,
);

const DsRadius dsRadius = DsRadius(sm: 8, md: 12, lg: 16, xl: 24, full: 999);

const DsSize dsSize = DsSize(
  touchMin: 48,
  touchDefault: 56,
  touchPrimary: 64,
  iconMd: 24,
  iconLg: 32,
);

const DsStroke dsStroke = DsStroke(
  hairline: 1,
  control: 2,
  focusRing: 3,
  focusOffset: 2,
);

const DsBreakpoints dsBreakpoints = DsBreakpoints(
  compact: 0,
  medium: 600,
  expanded: 840,
  large: 1200,
);

const DsText dsText = DsText(
  hero: TextStyle(
    fontFamily: DsFontFamilies.hero,
    package: DsFontFamilies.package,
    fontSize: 40,
    height: 44 / 40,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
  ),
  title: TextStyle(
    fontFamily: DsFontFamilies.display,
    package: DsFontFamilies.package,
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w700,
  ),
  heading: TextStyle(
    fontFamily: DsFontFamilies.display,
    package: DsFontFamilies.package,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w700,
  ),
  subtitle: TextStyle(
    fontFamily: DsFontFamilies.ui,
    package: DsFontFamilies.package,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
  ),
  label: TextStyle(
    fontFamily: DsFontFamilies.ui,
    package: DsFontFamilies.package,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  ),
  buttonLg: TextStyle(
    fontFamily: DsFontFamilies.ui,
    package: DsFontFamilies.package,
    fontSize: 20,
    height: 24 / 20,
    fontWeight: FontWeight.w700,
  ),
  body: TextStyle(
    fontFamily: DsFontFamilies.body,
    package: DsFontFamilies.package,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
  ),
  small: TextStyle(
    fontFamily: DsFontFamilies.body,
    package: DsFontFamilies.package,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
  ),
  brandName: TextStyle(
    fontFamily: DsFontFamilies.brand,
    package: DsFontFamilies.package,
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w700,
  ),
);
