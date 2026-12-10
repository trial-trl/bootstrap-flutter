/// Design system of the TRIAL Flutter bootstrap: tokens, themes, the
/// Material 3 theme and the generic components.
///
/// ```dart
/// MaterialApp(
///   theme: buildDsTheme(DsThemes.trial),
///   darkTheme: buildDsTheme(DsThemes.trialDark),
/// );
/// // in a widget:
/// Text('Conta', style: context.ds.text.heading.copyWith(
///   color: context.ds.colors.brandStrong,
/// ));
/// // icons: Material Symbols Rounded
/// DsIcon(Symbols.settings_rounded);
/// DsIconButton(icon: Symbols.edit_rounded, label: 'Editar perfil',
///     onPressed: edit);
/// ```
library;

export 'package:material_symbols_icons/symbols.dart' show Symbols;

export 'src/color_math.dart';
export 'src/colors.dart';
export 'src/contrast.dart';
export 'src/cursor.dart';
export 'src/distance_scale.dart';
export 'src/ds_tokens.dart';
export 'src/focus_ring.dart';
export 'src/fonts.dart';
export 'src/icons.dart';
export 'src/on_brand.dart';
export 'src/scales.dart';
export 'src/text.dart';
export 'src/theme_builder.dart';
export 'src/theme_deriver.dart';
export 'src/themes.dart';
export 'src/widgets/block/live_dot.dart';
export 'src/widgets/block/status_badge.dart';
export 'src/widgets/button/custom_text_button.dart';
export 'src/widgets/button/link.dart';
export 'src/widgets/button/quantity_stepper.dart';
export 'src/widgets/button/rectangular_button.dart';
export 'src/widgets/dialog/base.dart';
export 'src/widgets/dialog/confirmation.dart';
export 'src/widgets/form/input/affix.dart';
export 'src/widgets/form/input/input_wrapper.dart';
export 'src/widgets/layout/fluid_grid.dart';
export 'src/widgets/toast/feedback.dart';
export 'src/tokens.g.dart'
    show dsSpace, dsRadius, dsSize, dsStroke, dsBreakpoints, dsText;
