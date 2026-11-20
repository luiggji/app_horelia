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
