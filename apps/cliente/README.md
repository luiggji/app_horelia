# Horélia: app da cliente

App Flutter da cliente (Android e iPhone). A estrutura e as escolhas estão no
ADR-0020; as regras de arquitetura, no `CLAUDE.md` (seção 6).

## Rodar

1. Copie a configuração do ambiente (o arquivo real fica fora do git):

   ```bash
   cp config/dev.example.json config/dev.json
   ```

   Até o beta, `dev` e `stg` usam o mesmo projeto do Supabase na nuvem (ADR-0021):
   preencha o endereço e a chave publicável, que ficam no painel do Supabase, em
   Project Settings, na parte de API Keys. Só a chave **publicável** entra aqui: o app
   recusa a chave secreta. Para usar o Supabase local (Docker), troque pelo endereço que
   o `npx supabase db start` mostra (`10.0.2.2` no emulador Android, `127.0.0.1` no
   simulador do iPhone e na web).

2. Rode no emulador ou no celular:

   ```bash
   flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/dev.json
   ```

   Com FVM, é `fvm flutter run ...`. No iPhone, sem `--flavor` por enquanto (os
   esquemas por ambiente vêm com a esteira de loja).

3. Para só ver as telas no navegador, sem emulador:

   ```bash
   flutter run -d chrome -t lib/main_dev.dart --dart-define-from-file=config/dev.json
   ```

`stg` e `prod` seguem o mesmo padrão (`--flavor stg -t lib/main_stg.dart
--dart-define-from-file=config/stg.json`).

## Pastas

```
lib/
├── main_dev.dart, main_stg.dart, main_prod.dart
├── app/            # bootstrap, flavor, DI, rotas, abas e mensagens de erro
├── features/       # uma pasta por feature (tools/create_feature.sh)
└── l10n/           # app_pt.arb e os arquivos gerados em gen/
config/             # *.example.json por ambiente
branding/           # imagens de origem do ícone e da splash do sistema
```

## Código gerado

Textos, rotas e estados (freezed) são gerados e vão para o git. Depois de mudar o ARB,
uma rota ou um estado:

```bash
melos run gen
```

## Ícone e splash do sistema

As imagens de origem ficam em `branding/` e saem do símbolo da marca com
`node tools/design/build_brand.cjs` (na raiz; passos em `tools/design/README.md`). Depois
de gerá-las:

```bash
dart pub global activate flutter_launcher_icons
```

```bash
dart pub global run flutter_launcher_icons -f flutter_launcher_icons.yaml
```

```bash
dart run flutter_native_splash:create --path=flutter_native_splash.yaml
```

O favicon da prévia web é só o símbolo, recortado justo (`web/favicon.png`, 64 px). O
`flutter_launcher_icons` sobrescreve esse arquivo; depois de rodá-lo, restaure com (na
raiz):

```bash
node tools/design/build_brand.cjs --favicon-only
```

**Ícone.** O símbolo sobre um fundo rosé médio (`roseMedio`: `#FCECEF`, `#F6CDD8` e
`#EBACC0`, a meio caminho entre `rose` e `roseForte`), ocupando 82% da moldura que a
pessoa vê. Para testar outro fundo (`rose`, `roseClaro`, `roseForte`, `creme`, `ameixa` ou
`framboesa`), troque
`ICON_BACKGROUND` no `build_brand.cjs` e rode os comandos acima de novo. No Android o
ícone tem duas camadas (`app_icon_background.png` e `app_icon_foreground.png`); o
gerador encolhe a camada do símbolo em 16% de cada lado, e o script já desconta isso.

**Splash.** A do sistema mostra só o símbolo, com 144 dp, no centro exato da tela, sobre
o off-white. A splash do app (CLI-01) começa desse mesmo quadro: o símbolo sobe para o
lugar dele enquanto o nome, a frase e a barra aparecem; depois de 2 segundos a primeira
tela entra por cima, esmaecendo. Com "reduzir movimento" nada se mexe. O app só desenha
o primeiro quadro quando as imagens da splash estão carregadas, para não piscar entre a
splash do sistema e a do app. Em modo debug a splash do sistema dura mais (o app demora
a iniciar); no APK de `stg` e de `prod` ela passa rápido.

## QA no celular com scrcpy e hot reload

Para ver o app no celular e espelhar a tela no computador enquanto mexe no código:

1. No celular, ligue as opções de desenvolvedor e a depuração USB. Em aparelhos Xiaomi
   e parecidos, ligue também "Instalar via USB" (sem isso a instalação falha com
   `INSTALL_FAILED_USER_RESTRICTED`). Conecte o cabo e aceite o aviso de depuração.
2. Num terminal, espelhe a tela:

   ```bash
   scrcpy
   ```

3. Em outro terminal, dentro de `apps\cliente`, rode o app:

   ```bash
   fvm flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/dev.json
   ```

4. Com o app aberto, nesse segundo terminal: `r` aplica a mudança de código na hora
   (hot reload, mantém a tela em que você está), `R` reinicia o app do começo (hot
   restart, volta para a splash) e `q` encerra.

O hot reload cobre telas, textos e cores. Mudança no ícone, na splash do sistema, em
`config/dev.json` ou em arquivos do Android pede parar (`q`) e rodar de novo. O painel de
demonstração (só em `dev` e `stg`) troca o cenário sem reiniciar.
