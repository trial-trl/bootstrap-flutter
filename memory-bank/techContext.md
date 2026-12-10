# Tech Context

## Pilha

| Peça | Versão | Para quê |
| --- | --- | --- |
| Flutter (FVM) | 3.44.9 | `.fvmrc` |
| flutter_modular | 7.x | rotas, injeção e estado por página |
| dart_mappable | 4.x | modelos |
| drift + drift_flutter | 2.36 / 0.3 | banco local (nativo e web) |
| dio | 5.x | HTTP e cliente gerado da API |
| i18next | 0.9 | traduções (formato JSON v3) |
| sentry_flutter | 10.x | relato de erros |
| Node + yarn | 24 / 4 | commitlint, lefthook, openapi-generator, semantic-release |

## Ambiente

-   Dev Container (`.devcontainer/`): Flutter pelo FVM, Android SDK,
    JDK 17, Chrome e o necessário para o build Linux; tela virtual por
    noVNC em `http://localhost:6080`. O `yarn bootstrap` roda ao criar.
-   Variáveis: `.env.example` lista todas; `.env` e `.env.<variante>` ficam
    fora do git e entram no app por `--dart-define-from-file`.

## Build e distribuição

-   `yarn build <alvo> [variante]` (`scripts/build/app.sh`): versão da tag,
    Android ofuscado com o debug info em `build/debug-info/`.
-   Linux: `.tar.gz`, `.deb` e AppImage em `build/linux-artifacts/`
    (`scripts/linux/`). Dependências de sistema dos plugins vão no
    `Depends` do `scripts/linux/deb.sh`.
-   Windows: MSIX pelo `msix_config` do `pubspec.yaml`; a assinatura vem do
    certificado (`certificate_path`).
-   Lojas: fastlane (`fastlane/`), pelo mesmo script de build.
-   Web: `web/sqlite3.wasm` e `web/drift_worker.js` nas versões do
    `pubspec.lock` (`yarn db:web` depois de atualizar o drift).

## CI (GitHub Actions)

-   `ci.yml`: commits, formato, análise e testes, em todo PR.
-   `release.yml`: semantic-release no branch principal.
-   `build.yml`: artefatos de APK, web, Linux e Windows, à mão ou numa
    release. Segredos: `ENV_FILE` e `ANDROID_*`.
