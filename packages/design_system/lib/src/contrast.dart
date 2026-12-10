import 'package:flutter/painting.dart';
import 'package:flutter/foundation.dart';

import 'color_math.dart';
import 'colors.dart';

/// What a contrast pair carries, which sets its minimum (WCAG 2.2).
enum DsContrastKind {
  /// Text on a background: 4.5:1 (1.4.3, AA).
  text(4.5),

  /// Control borders, icons, focus rings and fills next to a background:
  /// 3:1 (1.4.11).
  ui(3.0);

  const DsContrastKind(this.min);

  /// The minimum ratio.
  final double min;
}

/// A pair of tokens named in the `usage` of tokens.json.
@immutable
class DsContrastPair {
  const DsContrastPair(
    this.foreground,
    this.background,
    this.kind, {
    required this.adjust,
  });

  /// Token on top (`ink`, `on-brand`...).
  final String foreground;

  /// Token behind it (`ground`, `brand`...).
  final String background;

  /// Text (4.5:1) or control (3:1).
  final DsContrastKind kind;

  /// The token "adjust by itself" moves to fix this pair, or `null` when the
  /// pair is fixed by the base (state colors are not customized).
  final String? adjust;

  /// The minimum ratio of [kind].
  double get min => kind.min;

  /// `foreground/background`.
  String get key => '$foreground/$background';

  @override
  bool operator ==(Object other) =>
      other is DsContrastPair &&
      other.foreground == foreground &&
      other.background == background &&
      other.kind == kind &&
      other.adjust == adjust;

  @override
  int get hashCode => Object.hash(foreground, background, kind, adjust);

  @override
  String toString() => 'DsContrastPair($key, ${kind.name})';
}

/// The pairs of every theme, from the `usage` of each token in tokens.json.
const List<DsContrastPair> dsContrastPairs = [
  // ink: "sobre ground, surface, surface-alt e brand-soft"
  DsContrastPair('ink', 'ground', DsContrastKind.text, adjust: 'ink'),
  DsContrastPair('ink', 'surface', DsContrastKind.text, adjust: 'ink'),
  DsContrastPair('ink', 'surface-alt', DsContrastKind.text, adjust: 'ink'),
  DsContrastPair('ink', 'brand-soft', DsContrastKind.text, adjust: 'ink'),
  // ink-muted: "sobre ground, surface e surface-alt"
  DsContrastPair(
    'ink-muted',
    'ground',
    DsContrastKind.text,
    adjust: 'ink-muted',
  ),
  DsContrastPair(
    'ink-muted',
    'surface',
    DsContrastKind.text,
    adjust: 'ink-muted',
  ),
  DsContrastPair(
    'ink-muted',
    'surface-alt',
    DsContrastKind.text,
    adjust: 'ink-muted',
  ),
  // on-inverse: "texto e ícones sobre surface-inverse"
  DsContrastPair(
    'on-inverse',
    'surface-inverse',
    DsContrastKind.text,
    adjust: 'on-inverse',
  ),
  // on-brand: "texto e ícones sobre brand"; the fix moves brand
  DsContrastPair('on-brand', 'brand', DsContrastKind.text, adjust: 'brand'),
  // brand-strong: "sobre surface, ground e brand-soft"
  DsContrastPair(
    'brand-strong',
    'surface',
    DsContrastKind.text,
    adjust: 'brand-strong',
  ),
  DsContrastPair(
    'brand-strong',
    'ground',
    DsContrastKind.text,
    adjust: 'brand-strong',
  ),
  DsContrastPair(
    'brand-strong',
    'brand-soft',
    DsContrastKind.text,
    adjust: 'brand-strong',
  ),
  // on-accent: "texto e ícones sobre accent"
  DsContrastPair('on-accent', 'accent', DsContrastKind.text, adjust: 'accent'),
  // success, warning, danger: "sobre surface e <estado>-soft"
  DsContrastPair('success', 'surface', DsContrastKind.text, adjust: null),
  DsContrastPair('success', 'success-soft', DsContrastKind.text, adjust: null),
  DsContrastPair('warning', 'surface', DsContrastKind.text, adjust: null),
  DsContrastPair('warning', 'warning-soft', DsContrastKind.text, adjust: null),
  DsContrastPair('danger', 'surface', DsContrastKind.text, adjust: null),
  DsContrastPair('danger', 'danger-soft', DsContrastKind.text, adjust: null),
  // on-danger: "texto sobre danger usado como preenchimento"
  DsContrastPair('on-danger', 'danger', DsContrastKind.text, adjust: null),
  // info-soft: "com texto em info"
  DsContrastPair('info', 'info-soft', DsContrastKind.text, adjust: null),
  // border-strong: "≥3:1 sobre surface e ground"
  DsContrastPair(
    'border-strong',
    'surface',
    DsContrastKind.ui,
    adjust: 'border-strong',
  ),
  DsContrastPair(
    'border-strong',
    'ground',
    DsContrastKind.ui,
    adjust: 'border-strong',
  ),
  // focus: "cai sobre surface ou ground"
  DsContrastPair('focus', 'surface', DsContrastKind.ui, adjust: 'focus'),
  DsContrastPair('focus', 'ground', DsContrastKind.ui, adjust: 'focus'),
  // brand: the fill of the primary button, a graphical object on the surface
  DsContrastPair('brand', 'surface', DsContrastKind.ui, adjust: 'brand'),
];

/// A pair that may stay below its minimum, for the exact colors measured.
///
/// It holds only while both colors are the ones recorded: if the project
/// changes either of them, the pair is checked again.
@immutable
class DsContrastExemption {
  const DsContrastExemption({
    required this.foreground,
    required this.background,
    required this.foregroundColor,
    required this.backgroundColor,
    required this.reason,
    this.themeId,
    this.approved = true,
  });

  /// Token on top.
  final String foreground;

  /// Token behind it.
  final String background;

  /// The exact color of [foreground] the exemption covers.
  final Color foregroundColor;

  /// The exact color of [background] the exemption covers.
  final Color backgroundColor;

  /// Why, in pt-BR.
  final String reason;

  /// The theme it was granted to, for reference only.
  final String? themeId;

  /// `false` while it has not been approved yet.
  final bool approved;

  /// Whether it covers [pair] with these [colors].
  bool covers(DsContrastPair pair, Map<String, Color> colors) =>
      pair.foreground == foreground &&
      pair.background == background &&
      colors[foreground] == foregroundColor &&
      colors[background] == backgroundColor;

  @override
  String toString() =>
      'DsContrastExemption(${themeId ?? '*'}/$foreground/$background)';
}

/// The exemptions of the design system.
abstract final class DsContrastExemptions {
  /// `on-brand` on `brand` in `trial` (2.96:1): white on the TRIAL green.
  static const trialOnBrand = DsContrastExemption(
    themeId: 'trial',
    foreground: 'on-brand',
    background: 'brand',
    foregroundColor: Color(0xFFFFFFFF),
    backgroundColor: Color(0xFF1FAD39),
    reason:
        'Branco sobre o verde da TRIAL (2,96:1) por decisão da marca; '
        'só em rótulos de 19px bold ou maiores (button-lg).',
  );

  /// `brand` on `surface` in `trial` (2.96:1): the green fill on white.
  static const trialBrandOnSurface = DsContrastExemption(
    themeId: 'trial',
    foreground: 'brand',
    background: 'surface',
    foregroundColor: Color(0xFF1FAD39),
    backgroundColor: Color(0xFFFFFFFF),
    reason:
        'Verde #1fad39 sobre o branco (2,96:1): preenchimento de controle '
        'com rótulo; brand nunca é texto nem o único limite de um controle.',
  );

  /// The exemptions in force.
  static const List<DsContrastExemption> approved = [
    trialOnBrand,
    trialBrandOnSurface,
  ];
}

/// One measured pair.
@immutable
class DsContrastCheck {
  const DsContrastCheck({
    required this.pair,
    required this.ratio,
    this.exemption,
  });

  final DsContrastPair pair;

  /// The measured ratio (WCAG 2.2).
  final double ratio;

  /// The exemption that covers the pair, when it is below the minimum.
  final DsContrastExemption? exemption;

  /// The minimum of [pair].
  double get min => pair.min;

  /// Whether the ratio reaches the minimum.
  bool get meetsMinimum => ratio >= min;

  /// Whether the pair is fine: it meets the minimum or is exempted.
  bool get passes => meetsMinimum || exemption != null;

  @override
  String toString() =>
      '${pair.key} ${dsFormatRatio(ratio, min: min)} '
      '(min ${_formatMin(min)})${exemption != null ? ' exempted' : ''}';
}

/// The result of [DsContrastValidator.validate].
@immutable
class DsContrastReport {
  const DsContrastReport(this.checks);

  /// Every pair of [dsContrastPairs], in order.
  final List<DsContrastCheck> checks;

  /// The pairs below the minimum without an exemption.
  List<DsContrastCheck> get failures =>
      checks.where((check) => !check.passes).toList();

  /// The pairs below the minimum covered by an exemption.
  List<DsContrastCheck> get exempted => checks
      .where((check) => !check.meetsMinimum && check.exemption != null)
      .toList();

  /// Whether the theme can be saved: no pair fails.
  bool get canSave => failures.isEmpty;

  /// The lowest text ratio, exemptions left out.
  DsContrastCheck get lowestText => checks
      .where((c) => c.pair.kind == DsContrastKind.text && c.exemption == null)
      .reduce((a, b) => b.ratio < a.ratio ? b : a);

  /// Why the theme cannot be saved, in pt-BR, or `null` when it can.
  String? get explanation {
    final failing = failures;
    if (failing.isEmpty) return null;
    final lines = [
      for (final check in failing) '- ${dsExplainContrast(check)}',
    ];
    final fixable = failing.every((check) => check.pair.adjust != null);
    final intro = failing.length == 1
        ? 'O tema não pode ser salvo: um par de cores não tem contraste '
              'suficiente para ler.'
        : 'O tema não pode ser salvo: ${failing.length} pares de cores não '
              'têm contraste suficiente para ler.';
    final outro = fixable
        ? 'Use o ajuste automático para corrigir com o menor passo, ou '
              'escolha outra cor.'
        : 'As cores de estado não se personalizam: escolha outro fundo.';
    return [intro, ...lines, outro].join('\n');
  }
}

/// Names of the tokens in pt-BR, for the explanations.
const Map<String, String> dsTokenDescriptions = {
  'ground': 'o fundo da tela',
  'surface': 'o fundo dos painéis',
  'surface-alt': 'as faixas dos painéis',
  'surface-inverse': 'o painel invertido',
  'on-inverse': 'o texto do painel invertido',
  'ink': 'o texto principal',
  'ink-muted': 'o texto secundário',
  'border': 'as divisórias',
  'border-strong': 'a borda dos campos',
  'brand': 'a cor principal',
  'on-brand': 'o texto sobre a cor principal',
  'brand-strong': 'a cor principal como texto',
  'brand-soft': 'o fundo de seleção',
  'accent': 'a cor de destaque',
  'on-accent': 'o texto sobre a cor de destaque',
  'success': 'a cor de sucesso',
  'success-soft': 'o fundo de sucesso',
  'warning': 'a cor de atenção',
  'warning-soft': 'o fundo de atenção',
  'danger': 'a cor de erro',
  'on-danger': 'o texto sobre a cor de erro',
  'danger-soft': 'o fundo de erro',
  'info': 'a cor informativa',
  'info-soft': 'o fundo informativo',
  'focus': 'o anel de foco',
};

String _formatMin(double min) =>
    '${min.toString().replaceAll('.0', '').replaceAll('.', ',')}:1';

/// One sentence, in pt-BR, about a pair below its minimum.
String dsExplainContrast(DsContrastCheck check) {
  final fg = dsTokenDescriptions[check.pair.foreground];
  final bg = dsTokenDescriptions[check.pair.background];
  final what = check.pair.kind == DsContrastKind.text
      ? 'texto pede'
      : 'controle, ícone e foco pedem';
  return '${_capitalize(fg!)} (${check.pair.foreground}) sobre $bg '
      '(${check.pair.background}) mede '
      '${dsFormatRatio(check.ratio, min: check.min)}; $what pelo menos '
      '${_formatMin(check.min)}.';
}

String _capitalize(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// One token "adjust by itself" moved.
@immutable
class DsTokenAdjustment {
  const DsTokenAdjustment({
    required this.token,
    required this.from,
    required this.to,
    required this.pair,
  });

  /// The token that moved.
  final String token;

  /// Its color before.
  final Color from;

  /// Its color after.
  final Color to;

  /// The pair that failed.
  final DsContrastPair pair;

  /// The change, in pt-BR.
  String get description =>
      '${_capitalize(dsTokenDescriptions[token]!)} '
      '($token) passou de ${dsColorToHex(from)} para ${dsColorToHex(to)} '
      'para ${pair.foreground} sobre ${pair.background}.';

  @override
  String toString() =>
      '$token ${dsColorToHex(from)} -> ${dsColorToHex(to)} (${pair.key})';
}

/// The result of [DsContrastValidator.autoFix].
@immutable
class DsAutoFixResult {
  const DsAutoFixResult({
    required this.colors,
    required this.adjustments,
    required this.report,
  });

  /// The colors after the fix.
  final DsColors colors;

  /// What moved, in order. Empty when nothing failed.
  final List<DsTokenAdjustment> adjustments;

  /// The validation of [colors]: [DsContrastReport.canSave] is `false` only
  /// when a failing pair cannot be fixed (state colors, or no lightness
  /// reaches the minimum).
  final DsContrastReport report;
}

/// Measures the pairs of a theme and says whether it can be saved.
class DsContrastValidator {
  const DsContrastValidator({
    this.exemptions = DsContrastExemptions.approved,
    this.pairs = dsContrastPairs,
  });

  /// The exemptions taken into account.
  final List<DsContrastExemption> exemptions;

  /// The pairs measured.
  final List<DsContrastPair> pairs;

  /// Measures every pair of [colors].
  DsContrastReport validate(DsColors colors) => _validate(colors.toMap());

  DsContrastReport _validate(Map<String, Color> map) {
    return DsContrastReport([for (final pair in pairs) _check(pair, map)]);
  }

  DsContrastCheck _check(DsContrastPair pair, Map<String, Color> map) {
    final ratio = dsContrast(map[pair.foreground]!, map[pair.background]!);
    DsContrastExemption? exemption;
    if (ratio < pair.min) {
      for (final candidate in exemptions) {
        if (candidate.covers(pair, map)) {
          exemption = candidate;
          break;
        }
      }
    }
    return DsContrastCheck(pair: pair, ratio: ratio, exemption: exemption);
  }

  /// "Adjust by itself": moves the token of each failing pair (see
  /// [DsContrastPair.adjust]) one OKLCH lightness step at a time, away from
  /// the other color, and stops at the first step that reaches the minimum.
  ///
  /// Pairs are fixed in [pairs] order; a move that breaks an earlier pair is
  /// rolled back to the next step that keeps every pair it touches passing.
  /// The result is deterministic.
  DsAutoFixResult autoFix(DsColors colors) {
    final map = Map<String, Color>.of(colors.toMap());
    final adjustments = <DsTokenAdjustment>[];
    // A few rounds: a move can only touch pairs of the same token.
    for (var round = 0; round < 4; round++) {
      var changed = false;
      for (final pair in pairs) {
        final check = _check(pair, map);
        final token = pair.adjust;
        if (check.passes || token == null) continue;
        final other = token == pair.foreground
            ? pair.background
            : pair.foreground;
        final fixed = map[other]!;
        final current = map[token]!;
        // A fill under its text darkens, switching the text
        // to white when it reads better; anything else moves away from the
        // other color.
        final darker =
            _onTokens[token] == other ||
            dsLuminance(current) <= dsLuminance(fixed);
        // Every pair that involves the token must keep passing, except
        // the ones that already failed before the move.
        final related = [
          for (final p in pairs)
            if (p.foreground == token || p.background == token)
              if (p != pair && _check(p, map).passes) p,
        ];
        // A fill (brand, accent) that moves may switch its text color between
        // white and the dark of the base, as [dsPickOnColor] picks it.
        final onToken = _onTokens[token];
        Map<String, Color> moved(Color candidate) {
          final trial = {...map, token: candidate};
          if (onToken != null) {
            trial[onToken] = dsPickOnColor(candidate, current: map[onToken]);
          }
          return trial;
        }

        bool accept(Color candidate) {
          final trial = moved(candidate);
          return _check(pair, trial).passes &&
              related.every((p) => _check(p, trial).passes);
        }

        // The other direction only when the first one runs out (a white
        // brand on a white surface can only darken).
        final found =
            dsSearchLightness(current, darker: darker, accept: accept) ??
            dsSearchLightness(current, darker: !darker, accept: accept);
        if (found == null || found == current) continue;
        final next = moved(found);
        for (final name in [token, ?onToken]) {
          if (next[name] == map[name]) continue;
          adjustments.add(
            DsTokenAdjustment(
              token: name,
              from: map[name]!,
              to: next[name]!,
              pair: pair,
            ),
          );
        }
        map
          ..[token] = found
          ..addAll(next);
        changed = true;
      }
      if (!changed) break;
    }
    final result = _fromMap(map);
    return DsAutoFixResult(
      colors: result,
      adjustments: adjustments,
      report: validate(result),
    );
  }
}

const _onTokens = {'brand': 'on-brand', 'accent': 'on-accent'};

/// The dark text of the base, the other candidate of `on-brand`.
const Color dsDarkOnColor = Color(0xFF24180F);

/// White, the first candidate of `on-brand`.
const Color dsLightOnColor = Color(0xFFFFFFFF);

/// The text color on the fill [fill]: [current] while it
/// reaches 4.5:1, otherwise white or [dsDarkOnColor], whichever contrasts
/// more.
Color dsPickOnColor(Color fill, {Color? current}) {
  if (current != null && dsContrast(current, fill) >= DsContrastKind.text.min) {
    return current;
  }
  return dsContrast(dsLightOnColor, fill) >= dsContrast(dsDarkOnColor, fill)
      ? dsLightOnColor
      : dsDarkOnColor;
}

DsColors _fromMap(Map<String, Color> map) => DsColors(
  ground: map['ground']!,
  surface: map['surface']!,
  surfaceAlt: map['surface-alt']!,
  surfaceInverse: map['surface-inverse']!,
  onInverse: map['on-inverse']!,
  ink: map['ink']!,
  inkMuted: map['ink-muted']!,
  border: map['border']!,
  borderStrong: map['border-strong']!,
  brand: map['brand']!,
  onBrand: map['on-brand']!,
  brandStrong: map['brand-strong']!,
  brandSoft: map['brand-soft']!,
  accent: map['accent']!,
  onAccent: map['on-accent']!,
  success: map['success']!,
  successSoft: map['success-soft']!,
  warning: map['warning']!,
  warningSoft: map['warning-soft']!,
  danger: map['danger']!,
  onDanger: map['on-danger']!,
  dangerSoft: map['danger-soft']!,
  info: map['info']!,
  infoSoft: map['info-soft']!,
  focus: map['focus']!,
);

/// The [DsColors] of a map keyed by the design system names (see
/// [DsColors.toMap]). Throws an [ArgumentError] when a token is missing.
DsColors dsColorsFromMap(Map<String, Color> map) {
  final missing = [
    for (final name in dsTokenDescriptions.keys)
      if (!map.containsKey(name)) name,
  ];
  if (missing.isNotEmpty) {
    throw ArgumentError.value(map, 'map', 'missing tokens: $missing');
  }
  return _fromMap(map);
}
