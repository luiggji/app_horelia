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

## Demonstração

Até o backend chegar, o app roda com dados fictícios em memória (spec 002): nada vai
para a rede e nada é gravado; fechar o app volta tudo ao começo. Os lugares são o
Studio Bela Flor, o Espaço Dália e o Ateliê Íris.

**Painel de demonstração.** Só nos builds `dev` e `stg`, um botão redondo fica por cima
de todas as telas; dá para arrastá-lo para fora do caminho. Ele abre uma folha com:

- **O que as telas recebem:** Normal, Carregando, Vazio, Sem internet, Erro e Horário
  indisponível. As telas passam a receber esse estado, e cada um aparece sem mexer em
  código. "Horário indisponível" faz o horário escolhido ser tomado na hora de
  confirmar o agendamento (CLI-37).
- **Quem está usando:** Convidada ou Com conta, sem passar pelo login.
- **Recomeçar do início:** apaga o que foi feito (favoritos, agendamentos, avaliações) e
  começa de novo pela entrada.

### Roteiro

1. **Entrada.** Splash e a tela de entrar (prancha F3: a foto com "Seu tempo também é
   beleza." e a folha com as formas de entrar). Google e Apple (só no iPhone) entram
   direto; "Continuar com e-mail" abre o campo do e-mail, e o código é sempre `123456`
   (qualquer outro mostra o erro). Na primeira vez vem o cadastro (nome e celular com WhatsApp) e os pedidos de
   localização e notificações. "Continuar como convidada" pula tudo isso.
2. **Início.** Saudação, o próximo horário, os nichos e os lugares perto. A convidada
   vê o Início sem os dados da conta (CLI-11).
3. **Descobrir.** Lista e mapa, a busca com sugestões e os filtros.
4. **Lugar.** O perfil com as abas Serviços, Equipe, Avaliações e Sobre. Um serviço com
   opções (comprimento, adicionais), o perfil da profissional e as fotos do portfólio.
   Os atalhos que sairiam do app (WhatsApp, Instagram, mapa, compartilhar) só mostram um
   aviso.
5. **Agendar.** Escolha um ou mais serviços e toque em "Agendar": com quem, quando
   (calendário do mês e horários do dia) e conferir. Um dia lotado oferece outros dias e
   a lista de espera. A convidada entra no meio do caminho e volta para a conferência.
6. **Agendamentos.** Próximos e anteriores. O detalhe confirma presença, muda o
   lembrete, remarca e cancela (com o aviso de prazo quando já passou). Depois do prazo
   dá para remarcar uma vez: a manicure de hoje às 16:00, remarcada para amanhã cedo,
   fica só com "Cancelar". Um atendimento anterior sem nota pode ser avaliado.
7. **Favoritos.** O coração no perfil do lugar guarda o lugar; aqui ele sai com
   "Desfazer".
8. **Perfil.** Meus dados, preferências de notificação, privacidade, excluir conta e
   sair. O sino do Início abre as notificações.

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

**Ícone.** O símbolo sobre um fundo rosé forte (`roseForte`: `#FBE6EA`, `#F3C3D0` e
`#E6A1B7`), ocupando 82% da moldura que a pessoa vê. Para testar outro fundo (`roseMedio`,
`rose`, `roseClaro`, `creme`, `ameixa` ou `framboesa`), troque
`ICON_BACKGROUND` no `build_brand.cjs` e rode os comandos acima de novo. No Android o
ícone tem duas camadas (`app_icon_background.png` e `app_icon_foreground.png`); o
gerador encolhe a camada do símbolo em 16% de cada lado, e o script já desconta isso.

**Splash.** A do sistema mostra só o fundo off-white, sem o símbolo (no Android 12+ o
ícone do centro é uma imagem transparente, `branding/splash_blank.png`; no iPhone, a
`LaunchImage` também). Nada parado aparece antes da splash do app (CLI-01), que faz a
entrada inteira a partir do primeiro quadro: a flor abre com o ponteiro girando, e o
nome, a frase e a barra aparecem (900 ms). Ela fica no mínimo 2 segundos e a primeira
tela entra por cima, esmaecendo. Com "reduzir movimento" ela aparece inteira e parada. O
app só desenha o primeiro quadro quando as imagens da splash estão carregadas, para a
flor não surgir no meio da entrada. Em modo debug a splash do sistema dura mais (o app
demora a iniciar); para ver o tempo real, rode em release no celular:

```bash
fvm flutter run --release --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/dev.json
```

O `flutter_native_splash` não é dependência do workspace (ADR-0020) e, ativado com
`dart pub global`, recusa projetos Flutter. Rode-o de uma pasta à parte que o tenha como
`dev_dependency` (versão 2.4.8), com links para `android`, `ios`, `branding` e `web`
deste app, e confira depois se ele só reordenou os itens dos `styles.xml` (pode
descartar essa mudança).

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
