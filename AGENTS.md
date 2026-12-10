# AGENTS.md

Ponto de entrada para agentes de código (Claude Code, Codex, Copilot,
Cursor e afins). A base de conhecimento do projeto vive no `memory-bank/`;
este arquivo só aponta para ela e resume o essencial.

## Leia antes de agir

| Arquivo | Quando |
| --- | --- |
| `memory-bank/activeContext.md` | sempre |
| `memory-bank/conventions.md` | antes de escrever código ou commitar |
| `memory-bank/systemPatterns.md` | antes de criar feature, tela ou tabela |
| `memory-bank/techContext.md` | antes de mexer em build, CI ou ambiente |
| `memory-bank/progress.md` | para decisões e pendências |

Não duplique fato fora do `memory-bank/`: atualize lá e deixe aqui só o
ponteiro. Ao terminar uma fatia, atualize `activeContext.md` e
`progress.md`.

Idioma: responda e escreva documentação em **pt-BR**; identificadores,
comentários de código e commits em inglês.

## Comandos

| Comando | Uso |
| --- | --- |
| `yarn bootstrap` | Flutter do `.fvmrc`, dependências, hooks, `.env` e código gerado |
| `yarn generate` | regera o código fora do git (cliente da API, drift, mappers, i18n) |
| `yarn start [variante] [args]` | `flutter run` com o `.env[.variante]` (`yarn start -d linux`) |
| `yarn build <alvo> [variante]` | build com a versão da tag (`apk`, `appbundle`, `ipa`, `web`, `linux`, `windows`, `macos`) |
| `yarn analyze` / `yarn test` | análise estática e testes |
| `yarn db:migrate` | snapshot do schema e passos da migração (depois de subir `schemaVersion`) |
| `yarn api:generate` | cliente da API a partir de `api/spec/` |
| `yarn rename "<Título>" <id> [slug]` | renomeia o app em todas as plataformas |

Dart e Flutter sempre pelo FVM (`.fvmrc`): `fvm flutter ...`, ou pelos
scripts, que já usam o FVM quando ele existe.

## Regras não negociáveis

1.  Feature nova nasce em `lib/app/features/<nome>/` com as camadas
    `domain`, `data`, `infra` e `presentation`; view não fala com banco nem
    com HTTP; um caso de uso por arquivo em `domain/use_case/`.
2.  Estado de tela: um `ChangeNotifier` por página, registrado no `provide`
    da rota e lido com `context.watch`; nada de estado global solto.
3.  Nenhum texto de UI literal: chaves em `localizations/<idioma>/` e a
    classe gerada `I18n`.
4.  Schema do banco: nunca subir `schemaVersion` sem `yarn db:migrate`;
    `drift_schemas/` é versionado e não se apaga.
5.  Código gerado fica fora do git; regere com `yarn generate` depois de
    checkout ou rebase.
6.  Commits: Conventional Commits em inglês, minúsculas, imperativo,
    cabeçalho até 100 caracteres, um passo por commit, sem emoji.
7.  Nunca escreva segredos, tokens, senhas ou dados pessoais em código,
    docs, `.env.example` ou commits; as variáveis do `.env` vão dentro do
    app, então só valores públicos.
