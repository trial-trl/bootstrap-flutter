# design_system

Design system do bootstrap Flutter da TRIAL: tokens (cores por tema, espaços,
raios, tamanhos, faixas de largura, traços e tipografia), o `ThemeData` do
Material 3, a `ThemeExtension` `DsTokens` e componentes genéricos (botões,
campos, diálogos, avisos). Todo projeto criado a partir do bootstrap começa
por aqui e troca só a cor da marca.

O pacote depende apenas de `flutter` e de `material_symbols_icons` (versão
fixada). A fonte Lato vem dentro do pacote, com a licença OFL ao lado
(`assets/fonts/lato/OFL.txt`), e funciona offline.

## Fonte de verdade: `tokens/tokens.json`

- `tokens/tokens.json` define todos os tokens; `lib/src/tokens.g.dart` é
  gerado a partir dele e nunca é editado à mão.
- O arquivo gerado fica versionado (o `.gitignore` do pacote abre exceção à
  regra `*.g.dart` da raiz), já no estilo do `dart format`.
- Depois de mudar o JSON, regere de dentro da pasta do pacote:

```sh
cd packages/design_system
dart run tool/generate_tokens.dart
```

- O teste `test/tokens_test.dart` falha quando o `tokens.g.dart` está
  desatualizado em relação ao JSON.
- Estrutura do JSON:
    - `color.themes`: os temas (`id` e nome).
    - `color.tokens`: primitivas (valor único, como `trial-green`, usadas só
      como alias `{trial-green}`) e os 25 tokens semânticos, com um valor por
      tema.
    - `type`: os papéis de texto (`hero`, `title`, `heading`, `subtitle`,
      `label`, `button-lg`, `body`, `small`, `brand-name`); `small` (14px) é o
      menor tamanho permitido.
    - `spacing`, `radius`, `size`, `breakpoint` e `stroke`: as escalas.

## Temas

- `DsThemes.trial`: o padrão (e o `DsThemes.fallback`), base neutra com o
  verde da TRIAL.
- `DsThemes.trialDark`: o modo escuro do `trial`, derivado por
  `DsThemeDeriver.deriveDark` e conferido pelos testes de contraste.
- O branco sobre o verde da TRIAL mede 2,96:1: é uma exceção aprovada
  (`DsContrastExemptions`), válida só para essas cores exatas. Por isso o
  botão primário usa o tamanho `lg` (rótulo de 20px bold) nesses temas.

## Uso

- Dependência no `pubspec.yaml` do app:

```yaml
dependencies:
  design_system:
    path: packages/design_system
```

- Tema claro e escuro no `MaterialApp`:

```dart
import 'package:design_system/design_system.dart';

MaterialApp(
  theme: buildDsTheme(DsThemes.trial),
  darkTheme: buildDsTheme(DsThemes.trialDark),
  home: const HomePage(),
);
```

- Tokens nos widgets, por `context.ds`:

```dart
final ds = context.ds;
Padding(
  padding: EdgeInsets.all(ds.space.s4),
  child: Text(
    'Conta',
    style: ds.text.heading.copyWith(color: ds.colors.brandStrong),
  ),
);
```

- Layout pela largura disponível (nunca pelo tipo de aparelho), com
  `DsBreakpoint`:

```dart
final bp = DsBreakpoint.of(context);
if (bp >= DsBreakpoint.expanded) {
  // lista e detalhe lado a lado
}
// dentro de um painel: DsBreakpoint.forWidth(constraints.maxWidth)
```

- Ícones: só Material Symbols Rounded (`Symbols.*_rounded`), por `DsIcon` e
  `DsIconButton` (o rótulo é obrigatório e vira tooltip e nome acessível).
- Componentes:
    - Botões: `DsButton` (`primary`, `secondary`, `quiet`, `danger`; `md` e
      `lg`), `DsTextButton`, `DsLink`, `DsIconButton`, `DsQuantityStepper`.
    - Campos: `DsFieldBox`, `DsFieldLabel`, `DsFieldAffix`.
    - Estados e avisos: `DsStatusBadge` (com `DsTone`), `DsFeedback`,
      `DsLiveDot`.
    - Diálogos: `DsDialog` e `showDsDialog`, `DsConfirmDialog` e
      `showDsConfirmDialog` (folha inferior em `compact`, painel central nas
      outras faixas).
    - Layout e acessibilidade: `DsFluidGrid`, `DsFocusRing`,
      `DsDistanceScale` (telas lidas de longe).
- Página de demonstração: `import 'package:design_system/demo.dart';` e
  `DsDemoPage()`, útil para conferir um tema a olho.

## Tema do projeto

### A partir da cor da marca

- `DsThemeDeriver.derive` gera os 25 tokens claros e escuros a partir de
  `brand` (e, se quiser, `accent` e `ground`), ajusta o mínimo necessário para
  o contraste e explica o que mudou em `notes`:

```dart
final derived = DsThemeDeriver.derive(brand: const Color(0xFF1F78B4));
assert(derived.canSave, derived.explanation);

MaterialApp(
  theme: buildDsTheme(derived.lightTheme(id: 'acme', name: 'Acme')),
  darkTheme: buildDsTheme(derived.darkTheme(id: 'acme', name: 'Acme')),
);
```

- As cores de estado (`success`, `warning`, `danger`, `info` e os `-soft`)
  vêm do `trial` e do `trial-dark`: não se personalizam.
- Quando `canSave` é falso, `DsContrastValidator().autoFix(colors)` corrige com
  o menor passo de luminosidade, ou escolha outra cor.

### Fixando o tema no `tokens.json`

- Para versionar o tema (recomendado depois de escolhida a cor), copie os
  valores derivados para o JSON:
    - Acrescente o tema em `color.themes` (por exemplo `acme` e `acme-dark`).
    - Dê um valor para cada um dos 25 tokens semânticos nesse tema; o gerador
      recusa tema incompleto.
    - Rode `dart run tool/generate_tokens.dart`: ele cria `dsThemeAcme` e
      `dsThemeAcmeDark` em `tokens.g.dart`.
    - Exponha as constantes em `DsThemes` (`lib/src/themes.dart`), ajuste o
      `fallback` e a lista `all`.
- Os testes de contraste (`test/contrast_test.dart` e
  `test/contrast_validator_test.dart`) passam a valer para o tema novo; uma
  exceção só entra em `DsContrastExemptions` com as cores exatas e o motivo.

## Regra do app

- O app usa só as cores do design system: nada de `Color(0x...)`, `Colors.*`
  ou cor do `ColorScheme` escolhida à mão nas telas; sempre
  `context.ds.colors.<token>` (ou o tema do Material, que já vem dos tokens).
- O app usa só os ícones do design system: `Symbols.*_rounded` por `DsIcon` e
  `DsIconButton`; `DsIcon` recusa ícone de outra família.
- Espaços, raios, tamanhos e textos também vêm de `context.ds`; nenhum texto
  abaixo de `small` (14px).
- Faltou um token ou um componente: ele entra aqui (no `tokens.json` ou em
  `lib/src/widgets`), com teste, e não direto na tela.

## Desenvolvimento

- `flutter test` roda os testes do pacote (tokens, tema, contraste, cores,
  anel de foco, ícones, faixas e componentes); não há testes de golden.
- `flutter analyze` sem avisos.
