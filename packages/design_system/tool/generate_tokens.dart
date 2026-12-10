// Generates lib/src/tokens.g.dart from tokens/tokens.json.
//
// Run from this package with `dart run tool/generate_tokens.dart`. The output
// is already in `dart format` style, so the drift test compares it byte for
// byte.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

/// Path of the source JSON, relative to the package root.
const tokensJsonPath = 'tokens/tokens.json';

/// Path of the generated Dart file, relative to the package root.
const tokensDartPath = 'lib/src/tokens.g.dart';

/// Text roles whose values are numbers (amounts, counts): they get tabular
/// figures (`font-variant-numeric: tabular-nums`).
const tabularRoles = {'hero', 'label'};

/// Number of semantic color tokens every theme must define.
const semanticColorCount = 25;

/// Font family roles of `type.families`, each one a field of DsFontFamilies.
const fontRoles = {'hero', 'display', 'ui', 'body', 'brand'};

void main(List<String> args) {
  final root = args.isEmpty ? Directory.current.path : args.first;
  final json = File('$root/$tokensJsonPath').readAsStringSync();
  File('$root/$tokensDartPath').writeAsStringSync(generateTokensSource(json));
  stdout.writeln('Wrote $tokensDartPath');
}

/// Turns `surface-alt` into `surfaceAlt`.
String camelCase(String name) {
  final parts = name.split('-');
  return parts.first +
      parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1)).join();
}

/// Dart field of a color token (`ink-muted` → `inkMuted`).
String colorField(String token) => camelCase(token);

/// Dart field of a spacing token (`space-4` → `s4`).
String spaceField(String token) => 's${_strip(token, 'space-')}';

/// Dart field of a radius token (`radius-md` → `md`).
String radiusField(String token) => camelCase(_strip(token, 'radius-'));

/// Dart field of a size token (`touch-min` → `touchMin`).
String sizeField(String token) => camelCase(token);

/// Dart field of a breakpoint token (`bp-medium` → `medium`).
String breakpointField(String token) => camelCase(_strip(token, 'bp-'));

/// Dart field of a stroke token (`border-control` → `control`,
/// `focus-ring` → `focusRing`).
String strokeField(String token) =>
    camelCase(token.startsWith('border-') ? _strip(token, 'border-') : token);

/// Dart field of a text style (`button-lg` → `buttonLg`).
String textField(String style) => camelCase(style);

/// Dart constant of a theme (`trial-dark` → `dsThemeTrialDark`).
String themeConst(String id) {
  final camel = camelCase(id);
  return 'dsTheme${camel[0].toUpperCase()}${camel.substring(1)}';
}

String _strip(String token, String prefix) {
  if (!token.startsWith(prefix)) {
    throw FormatException('Token "$token" should start with "$prefix"');
  }
  return token.substring(prefix.length);
}

/// Parses `"48px"` into `48`.
num parsePx(Object? value) {
  final text = '$value';
  if (!text.endsWith('px')) {
    throw FormatException('Expected a px value, got "$text"');
  }
  return num.parse(text.substring(0, text.length - 2));
}

/// `#1fad39` → `0xFF1FAD39`.
String colorLiteral(String hex) {
  final match = RegExp(r'^#([0-9a-fA-F]{6})$').firstMatch(hex);
  if (match == null) throw FormatException('Expected #rrggbb, got "$hex"');
  return '0xFF${match.group(1)!.toUpperCase()}';
}

/// Relative luminance (WCAG 2.x) of `#rrggbb`.
double relativeLuminance(String hex) {
  double channel(int start) {
    final c = int.parse(hex.substring(start, start + 2), radix: 16) / 255;
    return c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4) * 1.0;
  }

  return 0.2126 * channel(1) + 0.7152 * channel(3) + 0.0722 * channel(5);
}

/// Semantic colors resolved per theme: `{themeId: {token: '#rrggbb'}}`.
///
/// Primitive tokens (a plain string value, such as `trial-green`) only feed
/// the `{alias}` references and are left out of the result.
Map<String, Map<String, String>> resolveThemeColors(Map<String, dynamic> json) {
  final color = json['color'] as Map<String, dynamic>;
  final themeIds = [
    for (final theme in color['themes'] as List) (theme as Map)['id'] as String,
  ];
  final tokens = (color['tokens'] as List).cast<Map<String, dynamic>>();
  final primitives = <String, String>{
    for (final token in tokens)
      if (token['value'] is String)
        token['name'] as String: token['value'] as String,
  };

  String resolve(String value, String token, String theme) {
    final alias = RegExp(r'^\{([a-z0-9-]+)\}$').firstMatch(value);
    if (alias == null) return value;
    final target = primitives[alias.group(1)];
    if (target == null) {
      throw FormatException('$token/$theme: unknown alias "$value"');
    }
    return target;
  }

  final result = {for (final id in themeIds) id: <String, String>{}};
  for (final token in tokens) {
    final value = token['value'];
    if (value is! Map) continue;
    final name = token['name'] as String;
    for (final id in themeIds) {
      final raw = value[id];
      if (raw is! String) {
        throw FormatException('Token "$name" has no value for theme "$id"');
      }
      result[id]![name] = resolve(raw, name, id);
    }
  }
  for (final entry in result.entries) {
    if (entry.value.length != semanticColorCount) {
      throw FormatException(
        'Theme "${entry.key}" has ${entry.value.length} semantic colors, '
        'expected $semanticColorCount',
      );
    }
  }
  return result;
}

/// Display names of the themes: `{themeId: name}`.
Map<String, String> themeNames(Map<String, dynamic> json) => {
  for (final theme in (json['color'] as Map)['themes'] as List)
    (theme as Map)['id'] as String: theme['name'] as String,
};

List<Map<String, dynamic>> _tokens(Map<String, dynamic> json, String group) =>
    ((json[group] as Map)['tokens'] as List).cast<Map<String, dynamic>>();

String _number(num value) =>
    value == value.roundToDouble() ? '${value.toInt()}' : '$value';

/// Line width of `dart format`.
const _pageWidth = 80;

String _quote(String text) => "'${text.replaceAll("'", r"\'")}'";

/// Generates the Dart source of lib/src/tokens.g.dart.
String generateTokensSource(String jsonSource) {
  final json = jsonDecode(jsonSource) as Map<String, dynamic>;
  final colors = resolveThemeColors(json);
  final names = themeNames(json);
  final out = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND.')
    ..writeln(
      '// Source: tokens/tokens.json. Regenerate with '
      '`dart run tool/generate_tokens.dart`.',
    )
    ..writeln()
    ..writeln("import 'dart:ui' show Brightness;")
    ..writeln()
    ..writeln("import 'package:flutter/painting.dart';")
    ..writeln()
    ..writeln("import 'colors.dart';")
    ..writeln("import 'fonts.dart';")
    ..writeln("import 'scales.dart';")
    ..writeln("import 'text.dart';")
    ..writeln("import 'themes.dart';");

  for (final MapEntry(key: id, value: values) in colors.entries) {
    final dark = relativeLuminance(values['ground']!) < 0.5;
    out
      ..writeln()
      ..writeln('/// `$id`: ${names[id]}.')
      ..writeln('const DsThemeData ${themeConst(id)} = DsThemeData(')
      ..writeln('  id: ${_quote(id)},')
      ..writeln('  name: ${_quote(names[id]!)},')
      ..writeln('  brightness: Brightness.${dark ? 'dark' : 'light'},')
      ..writeln('  colors: DsColors(');
    for (final MapEntry(key: token, value: hex) in values.entries) {
      out.writeln('    ${colorField(token)}: Color(${colorLiteral(hex)}),');
    }
    out
      ..writeln('  ),')
      ..writeln(');');
  }

  void scale(
    String type,
    String name,
    String group,
    String Function(String) field,
  ) {
    final args = [
      for (final token in _tokens(json, group))
        '${field(token['name'] as String)}: '
            '${_number(parsePx(token['value']))}',
    ];
    final head = 'const $type $name = $type(';
    final oneLine = '$head${args.join(', ')});';
    out.writeln();
    // `dart format` (tall style) keeps a call on one line when it fits.
    if (oneLine.length <= _pageWidth) {
      out.writeln(oneLine);
      return;
    }
    out.writeln(head);
    for (final arg in args) {
      out.writeln('  $arg,');
    }
    out.writeln(');');
  }

  scale('DsSpace', 'dsSpace', 'spacing', spaceField);
  scale('DsRadius', 'dsRadius', 'radius', radiusField);
  scale('DsSize', 'dsSize', 'size', sizeField);
  scale('DsStroke', 'dsStroke', 'stroke', strokeField);
  scale('DsBreakpoints', 'dsBreakpoints', 'breakpoint', breakpointField);

  out
    ..writeln()
    ..writeln('const DsText dsText = DsText(');
  for (final group
      in ((json['type'] as Map)['groups'] as List)
          .cast<Map<String, dynamic>>()) {
    final role = group['family'] as String;
    if (!fontRoles.contains(role)) {
      throw FormatException('Unknown font family role "$role"');
    }
    for (final style
        in (group['styles'] as List).cast<Map<String, dynamic>>()) {
      final name = style['name'] as String;
      final size = parsePx(style['fontSize']);
      final lineHeight = parsePx(style['lineHeight']);
      out
        ..writeln('  ${textField(name)}: TextStyle(')
        ..writeln('    fontFamily: DsFontFamilies.$role,')
        ..writeln('    package: DsFontFamilies.package,')
        ..writeln('    fontSize: ${_number(size)},')
        ..writeln('    height: ${_number(lineHeight)} / ${_number(size)},')
        ..writeln('    fontWeight: FontWeight.w${style['fontWeight']},');
      if (tabularRoles.contains(name)) {
        out.writeln('    fontFeatures: [FontFeature.tabularFigures()],');
      }
      out.writeln('  ),');
    }
  }
  out.writeln(');');
  return out.toString();
}
