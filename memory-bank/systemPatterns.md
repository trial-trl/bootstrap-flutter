# System Patterns

## Camadas por feature

Toda feature em `lib/app/features/<nome>/` segue a mesma divisão. A
feature `note` é o exemplo completo:

```text
features/note/
  module.dart             módulo do flutter_modular: binds e rotas
  routes.dart             caminhos da feature (NoteRoutes)
  domain/                 regras e contratos (sem Flutter, sem drift, sem HTTP)
    model/                modelos de negócio (@MappableClass), sufixo Model
    exception/            exceções do domínio
    repository/           contrato abstrato (NoteRepository)
    use_case/             um caso de uso por arquivo, método run
  data/
    repository/           implementações: drift_note.dart, memory_note.dart
  infra/drift/            persistência local
    entity/               tabelas (extends BaseEntity)
    dao/                  @DriftAccessor: só SQL, nenhuma regra
  presentation/<tela>/    um diretório por tela
    controller.dart       ChangeNotifier da página
    view.dart             widget
```

-   **Contrato no `domain`, implementação no `data`**: uma variante por
    fonte (drift, API, memória). A de memória serve a testes e a telas
    feitas antes da fonte real.
-   **Modelo de domínio separado da linha do banco**: o repositório
    converte; o domínio nunca vê drift nem o cliente gerado da API.
-   **DAO sem regra de negócio**: query sim, decisão não.

## Módulos, rotas e injeção (flutter_modular 7)

-   `lib/app/modules/app_module.dart`: o módulo raiz; inclui o
    `coreModule` e um módulo por feature.
-   `lib/app/modules/core_module.dart`: o que todas as features usam
    (`AppDatabase`, `Dio`), sem `path`, de vida igual à do app. Os testes
    o montam com outras fontes (`createCoreModule(openDatabase: ...)`).
-   Módulo de feature: `createModule(path: ..., register: ...)`; seus
    binds nascem na primeira rota da feature e morrem com a última.
-   Estado da tela: `provide: (s) => s.addChangeNotifier<C>(C.new)` na
    rota e `context.watch<C>()` na view; descartado quando a rota sai.
-   Navegação: `context.pushNamed(NoteRoutes.list)`, `context.navigate`,
    `context.pop`.

## Banco local (drift)

-   `lib/app/database/database.dart`: `AppDatabase` com as tabelas e os
    DAOs; `connection.dart` abre pelo `drift_flutter` (arquivo no
    nativo, WASM na web).
-   Mudança de schema: suba `schemaVersion`, rode `yarn db:migrate` e
    escreva o passo em `stepByStep` (exemplo no comentário do
    `database.dart`). Os testes de migração saem em `test/drift/`.

## API

-   Spec em `api/spec/api.json`; cliente gerado em `api/generated/`
    (`api/README.md`). O `Dio` do app vem do `coreModule`;
    `catchDioException` transforma resposta de erro em `HttpException`.

## i18n, tema e erros

-   Textos em `localizations/pt-BR/<namespace>.json`; `I18n.of(context)`.
    Plural: `chave` e `chave_plural` viram `chave(count)`.
-   Tema e componentes do `packages/design_system`.
-   Erros: `lib/loaders/error_reporting.dart` registra todo erro com a
    pilha; Sentry só com `SENTRY_DSN`.

## Testes

-   Casos de uso e repositórios com a fonte em memória ou o drift em
    memória (`NativeDatabase.memory()`).
-   Telas pelo app inteiro: `pumpApp(tester)` (`test/helpers/app.dart`),
    com o banco em memória.
