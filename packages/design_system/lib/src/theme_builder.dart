import 'package:flutter/material.dart';

import 'colors.dart';
import 'ds_tokens.dart';
import 'on_brand.dart';
import 'icons.dart';
import 'text.dart';
import 'themes.dart';
import 'cursor.dart';

/// The Material 3 [ColorScheme] of [colors].
///
/// Slots outside the table keep the Flutter defaults (which copy the main
/// pair), except [ColorScheme.shadow] and [ColorScheme.surfaceTint], which are
/// transparent: the design system separates with surfaces and borders, never
/// with shadows or tinted elevation.
ColorScheme buildDsColorScheme(DsColors colors, Brightness brightness) {
  return ColorScheme(
    brightness: brightness,
    surface: colors.surface,
    surfaceContainerLowest: colors.ground,
    surfaceContainerLow: colors.ground,
    surfaceContainer: colors.surfaceAlt,
    surfaceContainerHigh: colors.surfaceAlt,
    surfaceContainerHighest: colors.surfaceAlt,
    onSurface: colors.ink,
    onSurfaceVariant: colors.inkMuted,
    outline: colors.borderStrong,
    outlineVariant: colors.border,
    primary: colors.brand,
    onPrimary: colors.onBrand,
    primaryContainer: colors.brandSoft,
    onPrimaryContainer: colors.ink,
    inversePrimary: colors.brandStrong,
    secondary: colors.accent,
    onSecondary: colors.onAccent,
    // Without them, Material fills the containers with accent and info, and
    // the ink of a card or a chip on them falls below 4.5:1: the soft
    // selection (brand-soft) and the soft info, each with its text.
    secondaryContainer: colors.brandSoft,
    onSecondaryContainer: colors.ink,
    tertiary: colors.info,
    onTertiary: colors.surface,
    tertiaryContainer: colors.infoSoft,
    onTertiaryContainer: colors.info,
    error: colors.danger,
    onError: colors.onDanger,
    errorContainer: colors.dangerSoft,
    onErrorContainer: colors.danger,
    inverseSurface: colors.surfaceInverse,
    onInverseSurface: colors.onInverse,
    shadow: Colors.transparent,
    surfaceTint: Colors.transparent,
  );
}

/// The Material 3 slots of the [TextTheme], filled with the text roles so
/// that no Material widget falls below `small` (14px).
TextTheme buildDsTextTheme(DsText text, Color ink) {
  return TextTheme(
    displayLarge: text.hero,
    displayMedium: text.hero,
    displaySmall: text.title,
    headlineLarge: text.title,
    headlineMedium: text.title,
    headlineSmall: text.heading,
    titleLarge: text.heading,
    titleMedium: text.subtitle,
    titleSmall: text.label,
    bodyLarge: text.body,
    bodyMedium: text.body,
    bodySmall: text.small,
    labelLarge: text.subtitle,
    labelMedium: text.label,
    labelSmall: text.small,
  ).apply(bodyColor: ink, displayColor: ink);
}

/// Scale that [InputDecoration] applies to a floating label.
const floatingLabelScale = 0.75;

/// The [ThemeData] of a design system theme.
///
/// Material 3, elevation 0 and no shadow as hierarchy, 2px `border-strong`
/// borders on fields, a `focus` ring on controls, the text roles in the
/// [TextTheme], buttons with a `touch-default` minimum height (never a fixed
/// one) and the [DsTokens] extension. [brightness] defaults to the theme's.
ThemeData buildDsTheme(DsThemeData theme, {Brightness? brightness}) {
  final tokens = DsTokens.of(theme);
  final c = tokens.colors;
  final space = tokens.space;
  final radius = tokens.radius;
  final size = tokens.size;
  final stroke = tokens.stroke;
  final text = tokens.text;
  final scheme = buildDsColorScheme(c, brightness ?? theme.brightness);
  final textTheme = buildDsTextTheme(text, c.ink);

  final controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(radius.md),
  );
  final focusSide = BorderSide(color: c.focus, width: stroke.focusRing);

  OutlineInputBorder fieldBorder(Color color, double width) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius.md),
        borderSide: BorderSide(color: color, width: width),
      );

  ButtonStyle buttonStyle({
    required Color background,
    required Color foreground,
    BorderSide? side,
    Color? pressedBackground,
    TextStyle? label,
  }) {
    return ButtonStyle(
      mouseCursor: dsClickCursor,
      elevation: const WidgetStatePropertyAll(0),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      minimumSize: WidgetStatePropertyAll(
        Size(size.touchMin, size.touchDefault),
      ),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: space.s5, vertical: space.s3),
      ),
      textStyle: WidgetStatePropertyAll(label ?? text.subtitle),
      shape: WidgetStatePropertyAll(controlShape),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return background == Colors.transparent
              ? Colors.transparent
              : c.surfaceAlt;
        }
        if (pressedBackground != null && states.contains(WidgetState.pressed)) {
          return pressedBackground;
        }
        return background;
      }),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.disabled) ? c.inkMuted : foreground,
      ),
      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.focused)) return focusSide;
        if (side != null && states.contains(WidgetState.disabled)) {
          return BorderSide(color: c.border, width: side.width);
        }
        return side;
      }),
    );
  }

  // on-brand below 4.5:1 (the trial theme) only in labels of 19px bold or more
  final primaryButton = buttonStyle(
    background: c.brand,
    foreground: c.onBrand,
    label: DsOnBrand.labelOf(tokens, text.subtitle),
  );

  // Material Symbols Rounded, weight 400, grade 0, optical size 24, outlined.
  final icons = IconThemeData(
    color: c.ink,
    size: size.iconMd,
    fill: DsIconStyle.fill(filled: false),
    weight: DsIconStyle.weight,
    grade: DsIconStyle.grade,
    opticalSize: DsIconStyle.opticalSize,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: scheme.brightness,
    colorScheme: scheme,
    textTheme: textTheme,
    fontFamily: text.body.fontFamily,
    scaffoldBackgroundColor: c.ground,
    canvasColor: c.surface,
    cardColor: c.surface,
    dividerColor: c.border,
    disabledColor: c.inkMuted,
    hintColor: c.inkMuted,
    shadowColor: Colors.transparent,
    applyElevationOverlayColor: false,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    iconTheme: icons,
    primaryIconTheme: icons,
    appBarTheme: AppBarThemeData(
      backgroundColor: c.surface,
      foregroundColor: c.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: text.heading.copyWith(color: c.ink),
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius.lg),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius.xl),
      ),
      titleTextStyle: text.heading.copyWith(color: c.ink),
      contentTextStyle: text.body.copyWith(color: c.ink),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      modalBackgroundColor: c.surface,
      elevation: 0,
      modalElevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(radius.xl)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      mouseCursor: dsClickCursor,
      color: c.surface,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      textStyle: text.body.copyWith(color: c.ink),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius.md),
        side: BorderSide(color: c.borderStrong, width: stroke.control),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: c.border,
      thickness: stroke.hairline,
      space: stroke.hairline,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.surfaceInverse,
      contentTextStyle: text.body.copyWith(color: c.onInverse),
      // inversePrimary (brand-strong) does not read on surface-inverse.
      actionTextColor: c.onInverse,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius.md),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: c.surfaceInverse,
        borderRadius: BorderRadius.circular(radius.sm),
      ),
      textStyle: text.small.copyWith(color: c.onInverse),
    ),
    tabBarTheme: TabBarThemeData(
      mouseCursor: dsClickCursor,
      labelColor: c.brandStrong,
      unselectedLabelColor: c.inkMuted,
      indicatorColor: c.brandStrong,
      dividerColor: c.border,
      labelStyle: text.label,
      unselectedLabelStyle: text.label,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.ink,
      selectionColor: c.brandSoft,
      selectionHandleColor: c.brandStrong,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: c.surface,
      constraints: BoxConstraints(minHeight: size.touchDefault),
      contentPadding: EdgeInsets.symmetric(
        horizontal: space.s4,
        vertical: space.s4,
      ),
      labelStyle: text.label.copyWith(color: c.inkMuted),
      // Material shrinks a floating label to 75%: this size lands on `small`.
      floatingLabelStyle: text.label.copyWith(
        color: c.ink,
        fontSize: text.small.fontSize! / floatingLabelScale,
      ),
      hintStyle: text.body.copyWith(color: c.inkMuted),
      helperStyle: text.small.copyWith(color: c.inkMuted),
      errorStyle: text.small.copyWith(color: c.danger),
      prefixIconColor: c.inkMuted,
      suffixIconColor: c.inkMuted,
      border: fieldBorder(c.borderStrong, stroke.control),
      enabledBorder: fieldBorder(c.borderStrong, stroke.control),
      disabledBorder: fieldBorder(c.border, stroke.control),
      focusedBorder: fieldBorder(c.focus, stroke.focusRing),
      errorBorder: fieldBorder(c.danger, stroke.control),
      focusedErrorBorder: fieldBorder(c.danger, stroke.focusRing),
    ),
    filledButtonTheme: FilledButtonThemeData(style: primaryButton),
    elevatedButtonTheme: ElevatedButtonThemeData(style: primaryButton),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: buttonStyle(
        background: c.surface,
        foreground: c.ink,
        side: BorderSide(color: c.borderStrong, width: stroke.control),
        pressedBackground: c.brandSoft,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: buttonStyle(
        background: Colors.transparent,
        foreground: c.brandStrong,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        mouseCursor: dsClickCursor,
        minimumSize: WidgetStatePropertyAll(Size(size.touchMin, size.touchMin)),
        iconSize: WidgetStatePropertyAll(size.iconMd),
        tapTargetSize: MaterialTapTargetSize.padded,
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.disabled) ? c.inkMuted : c.ink,
        ),
        shape: WidgetStatePropertyAll(controlShape),
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.focused) ? focusSide : null,
        ),
      ),
    ),
    // the controls that take a click show the hand, the disabled ones the
    // arrow
    listTileTheme: const ListTileThemeData(mouseCursor: dsClickCursor),
    switchTheme: const SwitchThemeData(mouseCursor: dsClickCursor),
    radioTheme: const RadioThemeData(mouseCursor: dsClickCursor),
    segmentedButtonTheme: const SegmentedButtonThemeData(
      style: ButtonStyle(mouseCursor: dsClickCursor),
    ),
    checkboxTheme: CheckboxThemeData(
      mouseCursor: dsClickCursor,
      side: BorderSide(color: c.borderStrong, width: stroke.control),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.brand,
      foregroundColor: c.onBrand,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      disabledElevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      indicatorColor: c.brandSoft,
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: c.surface,
      elevation: 0,
      indicatorColor: c.brandSoft,
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: c.surface,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        elevation: const WidgetStatePropertyAll(0),
        shadowColor: const WidgetStatePropertyAll(Colors.transparent),
        backgroundColor: WidgetStatePropertyAll(c.surface),
        side: WidgetStatePropertyAll(
          BorderSide(color: c.borderStrong, width: stroke.control),
        ),
      ),
    ),
    extensions: [tokens],
  );
}
