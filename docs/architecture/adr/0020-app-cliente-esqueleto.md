# ADR-0020: Esqueleto do app Cliente: flavors, rotas, textos e splash

- Status: aceito
- Data: 16/11/2026

## Contexto

O bloco 7 do Sprint 0 cria `apps/cliente`. Ele precisa abrir em `dev`, mostrar a splash
neutra (CLI-01) e navegar entre as 5 abas, já com o padrão que toda feature vai seguir:
Cubit, use case, get_it, rotas tipadas e textos no ARB. Ficaram algumas escolhas que o
`CLAUDE.md` não fixa.

## Decisão

**Pacotes.** `flutter_bloc` 9.1, `get_it` 9.3, `go_router` 18.1, `freezed_annotation`
3.1 e `intl` (a versão que o Flutter fixa). Para desenvolvimento: `go_router_builder` 4.5,
`freezed` 4.0, `build_runner` 2.16, `bloc_test` 10, `mocktail` 1.0, `fake_async` e
`flutter_native_splash` 2.4. Todos estão na pilha do `CLAUDE.md`, menos os dois geradores
de imagem abaixo.

**Flavors.**
- Android: três `productFlavors` (`dev`, `stg`, `prod`). `dev` e `stg` acrescentam `.dev`
  e `.stg` ao `br.com.horelia.cliente`, então os três apps convivem no mesmo celular. O
  nome no celular vem de um placeholder do manifesto ("Horélia Dev", "Horélia Stg",
  "Horélia").
- iPhone: por enquanto, um único alvo, com os três `main_<flavor>.dart`. Os esquemas do
  Xcode por ambiente entram junto com a esteira de build para a loja (Codemagic ou
  GitHub com macOS, ainda em aberto), porque precisam de um Mac para criar e conferir.
- Web: só para ver as telas durante o desenvolvimento, sem flavor. O app da cliente não
  sai na web.
- Builds `dev` e `stg` mostram uma faixa com o nome do ambiente no canto da tela.

**Configuração.** `config/<flavor>.json` com `SUPABASE_URL` e `SUPABASE_PUBLISHABLE_KEY`,
lidos pelo `SupabaseConfig` (ADR-0019). No git só vão os `*.example.json`. O de `dev`
aponta para o Supabase local pelo endereço do emulador Android (`10.0.2.2`).

**Inicialização.** `bootstrap(flavor)`: Supabase, depois o get_it, depois o app. A splash
fica pelo menos 1,5 s na tela enquanto o use case `GetStartDestination` decide para onde
ir. Hoje é sempre o Início; as boas-vindas (CLI-02) e a sessão restaurada entram com a
spec de onboarding. Sentry, PostHog e Firebase entram no bloco 10.

**Injeção de dependência.** Um `getIt` global. Cada feature tem `<feature>_di.dart` com
`register<Feature>Feature(GetIt)`, chamado em `app/di/injector.dart`. Repositórios e use
cases são *lazy singletons*; Cubits são *factories*. A página pega o Cubit do get_it;
o resto recebe tudo pelo construtor.

**Rotas.** `go_router_builder` com `TypedStatefulShellRoute`: cada aba é um ramo com o
seu próprio histórico, e tocar na aba aberta volta para a primeira tela dela. Caminhos em
inglês (`/home`, `/appointments`, `/discover`, `/favorites`, `/profile`); a splash é
`/`. Quem abre um link direto para uma aba pula a splash.

**Textos.** `flutter gen-l10n` com `lib/l10n/app_pt.arb`. Os arquivos gerados ficam em
`lib/l10n/gen` e vão para o git, como os `.g.dart` e `.freezed.dart`. `melos run gen`
gera os textos e depois roda o build_runner; `gen:check` confere no CI se o código gerado
está em dia.

**Erros na tela.** `failureMessage` dá o ícone, o título e a mensagem de cada
`AppFailure` a partir do ARB: sem conexão (CLI-15c) ou erro nosso (CLI-15d). Uma feature
com códigos próprios trata os dela primeiro e cai nesse padrão.

**Splash e ícone.**
- A splash do sistema é off-white, com o símbolo exatamente onde a splash do Flutter o
  desenha, então a troca não pula. Gerada pelo `flutter_native_splash` a partir de
  `branding/`. No Android 12 ou mais novo, o sistema só aceita um ícone no centro.
- O ícone do app é o símbolo sobre off-white, gerado pelo `flutter_launcher_icons`
  (ícone adaptativo no Android). Esse gerador roda fora do workspace (`dart pub global`),
  porque a versão atual pede um `cli_util` que conflita com o Melos.

**Android.** Permissão de internet no manifesto principal, já que o modelo do Flutter só
a coloca no de debug. Backup desligado: a sessão não vai para outro aparelho, como no
iPhone (ADR-0019).

**Geração de features.** `tools/create_feature.sh <app> <feature>` cria as pastas de
domain, data e presentation, o `<feature>_di.dart` e as pastas de teste.

## Alternativas

- **`flutter_flavorizr` para criar os esquemas do iPhone agora:** edita o projeto do Xcode
  por um script Ruby que não dá para conferir sem um Mac. Fica para a esteira de loja.
- **Rotas escritas à mão com `GoRoute`:** sem tipo, um caminho errado só aparece com o
  app rodando. A regra 11 pede rotas tipadas.
- **Não versionar o código gerado:** cada máquina e o CI teriam que gerar antes de
  analisar, e uma diferença de versão do gerador passaria sem ninguém ver.
- **Splash do sistema com o logo inteiro (símbolo, nome e frase):** precisaria de uma
  imagem com o texto desenhado, que fica borrada em alguns tamanhos de tela. Só o símbolo
  basta para ligar com a splash do Flutter.

## Consequências

- Rodar no Android pede `--flavor dev -t lib/main_dev.dart`. Sem `--flavor`, o Gradle
  recusa o build.
- Até a esteira de loja, o iPhone roda sem `--flavor`, com o mesmo bundle ID para os três
  ambientes.
- Feature nova começa no script e se registra numa linha do `injector.dart`.
- Trocar o logo é trocar as imagens de `branding/` e rodar os dois geradores (comandos no
  README do app).
