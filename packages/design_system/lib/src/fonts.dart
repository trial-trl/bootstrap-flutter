/// Font families of the text roles: the single place that picks them.
///
/// The generator reads only the roles of `type.groups` in tokens.json and
/// takes the families from here. Another font only changes the constants
/// below and the `fonts` section of the pubspec, never the screens.
///
/// The families are assets of this package, so a `TextStyle` uses them with
/// `fontFamily: DsFontFamilies.ui, package: DsFontFamilies.package`.
abstract final class DsFontFamilies {
  /// Package that declares the fonts in its pubspec.
  static const package = 'design_system';

  /// `hero`: the main number of a screen.
  static const hero = 'Lato';

  /// `display`: screen titles and section headings.
  static const display = 'Lato';

  /// `ui`: interface labels, values and buttons.
  static const ui = 'Lato';

  /// `body`: running text and metadata.
  static const body = 'Lato';

  /// `brand`: only `brand-name`, the product name when there is no logo.
  static const brand = 'Lato';
}
