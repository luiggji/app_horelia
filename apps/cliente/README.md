# Horélia: app da cliente

App Flutter da cliente (Android e iPhone). A estrutura e as escolhas estão no
ADR-0020; as regras de arquitetura, no `CLAUDE.md` (seção 6).

## Rodar

1. Copie a configuração do ambiente (o arquivo real fica fora do git):

   ```bash
   cp config/dev.example.json config/dev.json
   ```

   O `dev` aponta para o Supabase local (`supabase start`, a partir do bloco 8). No
   emulador Android, o endereço é `10.0.2.2`; no simulador do iPhone e na web, troque por
   `127.0.0.1`. Só a chave **publicável** entra aqui: o app recusa a chave secreta.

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

As imagens de origem ficam em `branding/` (feitas a partir de `docs/design/kit/`). Depois
de trocar alguma:

```bash
dart pub global activate flutter_launcher_icons
```

```bash
dart pub global run flutter_launcher_icons -f flutter_launcher_icons.yaml
```

```bash
dart run flutter_native_splash:create --path=flutter_native_splash.yaml
```
