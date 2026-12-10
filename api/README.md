# Cliente da API

O app fala com a API pelo pacote `api_client`, gerado pelo
[openapi-generator](https://openapi-generator.tech) (gerador `dart-dio`,
modelos built_value), como nos outros apps da TRIAL.

-   `api/spec/api.json` (ou `.yaml`): cópia versionada do `openapi.json` da
    API;
-   `api/generated/api_client`: o pacote gerado, fora do git;
-   `openapitools.json`: versão do gerador (o jar é baixado pelo
    `@openapitools/openapi-generator-cli`; precisa de Java 17);
-   `scripts/node/generate/api.js`: roda o gerador e monta o pacote;
-   `scripts/node/generate/apiPostProcess.js`: acrescenta `toJson`/`fromJson`
    aos modelos;
-   `lib/app/shared/http/http_client.dart`: o `Dio` do app, com a URL de
    `API_URL` e o token de acesso.

## Como começar

1.  Copie o spec da API para `api/spec/api.json`.
2.  Gere o pacote: `yarn api:generate` (o `yarn generate` também gera, antes
    do `build_runner` do app).
3.  Acrescente o pacote ao `pubspec.yaml` do app:

    ```yaml
    dependencies:
      api_client:
        path: api/generated/api_client
    ```

4.  Registre o cliente no `coreModule`, com o `Dio` do app:

    ```dart
    c.addSingleton<ApiClient>(
      () => ApiClient(dio: createHttpClient(baseUrl: Env.apiUrl)),
    );
    ```

Se o spec não mudou desde a última geração, o script pula o gerador;
`yarn api:generate --force` regera mesmo assim. `API_OPENAPI=<caminho>`
copia o spec da API para `api/spec/` antes de gerar.
