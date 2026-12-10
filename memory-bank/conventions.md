# Conventions

## Código

-   Identificadores e comentários em inglês; textos de UI só pelas chaves
    de `localizations/`.
-   Comentário explica o porquê, não o quê; nada de código comentado.
-   Nomes: `XModel` (domínio), `XRepository` (contrato), `DriftXRepository`
    e `MemoryXRepository` (implementações), `XUseCase` com `run`,
    `XController` (ChangeNotifier), `XView` (widget), `XEntity` (tabela),
    `XDao`.
-   Formatação pelo `dart format` (o lefthook formata o que vai no commit);
    lints do `analysis_options.yaml` sem `ignore` sem motivo escrito.

## Commits

-   Conventional Commits em inglês: `tipo(escopo): assunto`, minúsculas,
    imperativo, cabeçalho até 100 caracteres, sem emoji.
-   Escopos válidos: os genéricos do `commitlint.config.js` e o nome de
    cada pasta de `lib/app/features/`, `lib/app/modules/` e `packages/`
    (vários separados por vírgula: `feat(note,drift)`).
-   Um passo por commit; `yarn commit` abre o assistente.

## Versão

-   A versão é só a tag `vX.Y.Z` do semantic-release, calculada dos
    commits desde a última tag; o `pubspec.yaml` fica em `0.0.0+1`. O
    número do build é a contagem de commits (`scripts/release/version.sh`).
