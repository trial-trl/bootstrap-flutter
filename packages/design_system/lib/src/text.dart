import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Text roles (`type.groups`). Sizes, weights and line heights are fixed by
/// the design system; [small] (14px) is the smallest one allowed.
///
/// The styles carry no color: inside a themed app the text takes `ink` from
/// the [TextTheme]; use `copyWith(color: ...)` for the other inks.
@immutable
class DsText {
  const DsText({
    required this.hero,
    required this.title,
    required this.heading,
    required this.subtitle,
    required this.label,
    required this.buttonLg,
    required this.body,
    required this.small,
    required this.brandName,
  });

  /// `hero` (40/44 bold, tabular): the main number of a screen; one per
  /// screen.
  final TextStyle hero;

  /// `title` (28/34 bold): screen or open record title.
  final TextStyle title;

  /// `heading` (22/28 bold): sections and dialog titles.
  final TextStyle heading;

  /// `subtitle` (18/24 semibold): item names, button labels.
  final TextStyle subtitle;

  /// `label` (16/22 semibold, tabular): values, field labels, tabs, badges.
  final TextStyle label;

  /// `button-lg` (20/24 bold): label of the large (primary) button.
  final TextStyle buttonLg;

  /// `body` (16/24): running text and descriptions.
  final TextStyle body;

  /// `small` (14/20): metadata; the minimum size.
  final TextStyle small;

  /// `brand-name` (32/40 bold): only the product name without a logo.
  final TextStyle brandName;

  /// Every role by its design system name.
  Map<String, TextStyle> toMap() => {
    'hero': hero,
    'title': title,
    'heading': heading,
    'subtitle': subtitle,
    'label': label,
    'button-lg': buttonLg,
    'body': body,
    'small': small,
    'brand-name': brandName,
  };

  DsText copyWith({
    TextStyle? hero,
    TextStyle? title,
    TextStyle? heading,
    TextStyle? subtitle,
    TextStyle? label,
    TextStyle? buttonLg,
    TextStyle? body,
    TextStyle? small,
    TextStyle? brandName,
  }) => DsText(
    hero: hero ?? this.hero,
    title: title ?? this.title,
    heading: heading ?? this.heading,
    subtitle: subtitle ?? this.subtitle,
    label: label ?? this.label,
    buttonLg: buttonLg ?? this.buttonLg,
    body: body ?? this.body,
    small: small ?? this.small,
    brandName: brandName ?? this.brandName,
  );

  static DsText lerp(DsText a, DsText b, double t) {
    TextStyle mix(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return DsText(
      hero: mix(a.hero, b.hero),
      title: mix(a.title, b.title),
      heading: mix(a.heading, b.heading),
      subtitle: mix(a.subtitle, b.subtitle),
      label: mix(a.label, b.label),
      buttonLg: mix(a.buttonLg, b.buttonLg),
      body: mix(a.body, b.body),
      small: mix(a.small, b.small),
      brandName: mix(a.brandName, b.brandName),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DsText && mapEquals(other.toMap(), toMap());

  @override
  int get hashCode => Object.hashAll(toMap().values);
}
