# bootstrap-flutter

Esqueleto de todo projeto Flutter novo da TRIAL: a arquitetura, as
ferramentas e os fluxos de build dos apps da TRIAL, sem domínio. Crie o
repositório do projeto a partir deste (**Use this template** no GitHub) e
siga o [Começo rápido](#começo-rápido).

## O que vem pronto

-   **Flutter 3.44.9 pelo FVM** (`.fvmrc`), com Android, iOS, web, Windows,
    Linux e macOS.
-   **flutter_modular 7**: módulos com rotas e injeção, um módulo por
    feature e estado por página (`ChangeNotifier` no `provide` da rota).
-   **Camadas por feature** (`domain`, `data`, `infra`, `presentation`), com
    a feature de exemplo `note` completa, do banco à tela, e seus testes.
-   **Banco local** com drift (arquivo no nativo, WASM na web) e migrações
    por snapshot (`yarn db:migrate`).
-   **Cliente da API** gerado pelo openapi-generator a partir do spec
    (`api/README.md`).
-   **i18n** com i18next e a classe `I18n` gerada das chaves.
-   **Design System** no pacote `packages/design_system`: tokens, tema do
    Material 3, ícones e componentes.
-   **Sentry**, ligado só com `SENTRY_DSN`.
-   **Builds** de todas as plataformas com a versão da tag, pacotes Linux
    (`.tar.gz`, `.deb`, AppImage), MSIX do Windows e fastlane para as lojas.
-   **Qualidade**: lints estritos, lefthook (formatação), commitlint com
    escopos por pasta, semantic-release e GitHub Actions.
-   **Dev Container** e `AGENTS.md` com `memory-bank/` para agentes de
    código.

## Começo rápido

No Dev Container (recomendado), o `yarn bootstrap` roda sozinho ao criar o
contêiner. Fora dele, instale [FVM](https://fvm.app), Node 24 (com
corepack) e Java 17, e rode:

```sh
yarn bootstrap
```

Depois, dê o nome do projeto e rode o app:

```sh
yarn rename "Meu App" com.trialent.meuapp
yarn generate
yarn start -d linux     # ou -d chrome, ou um aparelho
```

O `yarn rename` troca o título, o id e o nome do executável em todas as
plataformas, no `scripts/project.sh`, no MSIX e nas traduções. Em seguida:

1.  Troque a feature `note` pelas do projeto (ou a mantenha como
    referência até a primeira feature real).
2.  Defina o tema do projeto em `packages/design_system`.
3.  Troque o ícone em `assets/brand/icon.png` e rode `yarn icons`.
4.  Preencha o `memory-bank/` com o contexto do projeto.

## Comandos

| Comando | Uso |
| --- | --- |
| `yarn bootstrap` | Flutter do `.fvmrc`, dependências, hooks, `.env` e código gerado |
| `yarn generate` | regera o código fora do git (cliente da API, drift, mappers, i18n) |
| `yarn start [variante] [args]` | `flutter run` com o `.env[.variante]` |
| `yarn build <alvo> [variante] [args]` | build com a versão da tag: `apk`, `appbundle`, `ipa`, `ios`, `web`, `linux`, `windows`, `macos` |
| `yarn analyze` / `yarn test` / `yarn format` | análise, testes e formatação |
| `yarn db:migrate` | snapshot do schema e passos da migração |
| `yarn db:web` | `sqlite3.wasm` e `drift_worker.js` da web, nas versões do lock |
| `yarn api:generate` | cliente da API a partir de `api/spec/` |
| `yarn rename "<Título>" <id> [slug]` | renomeia o app |
| `yarn icons` | ícones das plataformas a partir de `assets/brand/icon.png` |
| `yarn commit` | assistente de commit (Conventional Commits) |
| `yarn release:dry` | prévia da próxima versão |

## Estrutura

```text
lib/
  main.dart                 inicialização (loaders, Sentry, ModularApp)
  loaders/                  passos da inicialização e relato de erros
  shared/env.dart           variáveis do build (--dart-define-from-file)
  i18n/                     delegates e a classe I18n (gerada)
  app/
    app.dart                MaterialApp.router
    modules/                módulo raiz, coreModule e telas sem feature
    features/<nome>/        uma pasta por feature, em camadas
    database/               AppDatabase (drift) e a conexão
    shared/                 HTTP e o que as features compartilham
localizations/<idioma>/     textos, um JSON por namespace
packages/                   design_system e o gerador do i18n
api/                        spec e cliente gerado da API
drift_schemas/              snapshots do schema, um por versão
scripts/                    bootstrap, build, empacotamento, rename
memory-bank/                contexto do projeto para pessoas e agentes
```

Os padrões de cada camada estão em `memory-bank/systemPatterns.md`.

## Ambientes

As variáveis do app ficam em `.env` (e `.env.<variante>`: `.env.dev`,
`.env.prod`...), fora do git, a partir do `.env.example`. Entram no app por
`--dart-define-from-file` e são lidas em `lib/shared/env.dart`. Vão dentro
do app: **nunca coloque segredo nelas**.

## Versão

A versão é a tag `vX.Y.Z`, criada pelo semantic-release a partir dos
commits (`feat` sobe a minor, `fix` a patch, `BREAKING CHANGE` a major); o
GitHub Release leva as notas. O `pubspec.yaml` fica em `0.0.0+1`: os builds
leem a versão da tag e o número do build da contagem de commits
(`scripts/release/version.sh`).

## Commits

[Conventional Commits](https://www.conventionalcommits.org/) em inglês,
conferidos pelo commitlint no `commit-msg` e na CI. Os escopos válidos são
os genéricos do `commitlint.config.js` e o nome de cada pasta de features,
módulos e pacotes. Detalhes em `memory-bank/conventions.md`.

No Windows, configure o git para LF antes de clonar:

```sh
git config --global core.autocrlf false
git config --global core.eol lf
```

## Distribuição

-   **Android e iOS**: `yarn build apk|appbundle|ipa <variante>`; envio às
    lojas pelo fastlane (`bundle exec fastlane android internal`), com as
    variáveis de `fastlane/.env.default.example`. A chave de upload do
    Android fica em `android/key.properties` (modelo em
    `android/key.properties.example`) ou vem dos segredos da CI
    (`scripts/android/signing.sh`).
-   **Linux**: `yarn build linux <variante>` gera `.tar.gz`, `.deb` e
    AppImage em `build/linux-artifacts/`.
-   **Windows**: `yarn build windows <variante>` (num Windows) gera o MSIX
    do `msix_config`; assine com o certificado do projeto.
-   **Web**: `yarn build web <variante>` gera `build/web/`.

## CI

| Workflow | Quando | O que faz |
| --- | --- | --- |
| `ci.yml` | todo PR e push no branch principal | commits, formato, análise e testes |
| `release.yml` | push no branch principal | tag e GitHub Release (semantic-release) |
| `build.yml` | à mão ou numa release publicada | APK, web, Linux e Windows como artefatos |

Segredos do `build.yml`: `ENV_FILE` (o conteúdo de um `.env`) e, para
assinar o Android, `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
`ANDROID_KEY_ALIAS` e `ANDROID_KEY_PASSWORD`.
