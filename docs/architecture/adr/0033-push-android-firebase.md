# ADR-0033: Push no Android pelo Firebase, mostrado pelo próprio app

- Status: aceito
- Data: 01/12/2026
- Origem: plano da spec 006 (push no Android e preferências), aprovado pelo dono em
  01/12/2026; research R1, R2, R7, R16 e R18
- Atualiza: ADR-0023 (projeto do Firebase, apps por flavor e arquivo de configuração)
- Pacotes novos, no app da cliente: `firebase_core`, `firebase_messaging` e
  `flutter_local_notifications` (a estável mais nova de cada um na implementação,
  conferida contra o Flutter 3.47.9 e fixada no `pubspec.lock`; os dois do Firebase saem da
  mesma família de versões, e o `firebase_core` manda na compatibilidade)

## Contexto

O lembrete só protege contra a falta se chegar com o app fechado (REA L2). No Android, o
único caminho para acordar o app é o Firebase Cloud Messaging (ADR-0023). Até a spec 005,
o canal `push` da fila de avisos existia só no banco e todo envio terminava `skipped` com
`not_configured`.

A spec 006 pede, além de entregar: descartar a mensagem que chega para outra conta no mesmo
celular (FR-021), escrever "hoje" ou "amanhã" certo na hora em que a notificação aparece
(FR-003), duas categorias que a cliente controla nos ajustes do Android (FR-009), mostrar
também com o app aberto (FR-007), bandeja limpa ao sair da conta (FR-020), e nenhum alarme
exato nem permissão de anúncio no manifesto (FR-012, SC-008).

## Decisão

**Firebase só para o push.** `firebase_core` e `firebase_messaging`, sem Analytics,
Crashlytics nem outro produto do Firebase. A permissão `com.google.android.gms.permission.AD_ID`
sai do manifesto final (`tools:node="remove"`) e o início automático do Firebase fica
desligado: o app liga pelo Dart.

**Ligado pelo Dart, sem o plugin do Gradle (R1).** O app chama
`Firebase.initializeApp(options: FirebaseOptions(...))` com quatro valores do
`config/<flavor>.json`: `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_PROJECT_ID` e
`FIREBASE_MESSAGING_SENDER_ID`. O plugin `google-services` do Gradle não entra. O dono baixa
o `google-services.json` de cada app, guarda fora do git e copia os quatro valores para o
`config/<flavor>.json`; no CI, os do `stg` são variáveis do Environment `staging`. Os quatro
valores são públicos por natureza (vão dentro do APK). Como no ADR-0023, **valor vazio
desliga**: um build sem eles roda como antes, sem push, inclusive no CI e nos testes.

**Prova antes de seguir.** A primeira tarefa da implementação (T002 e T003 da spec 006) é
receber, num celular, uma mensagem de dados com o Firebase ligado só pelo Dart. Se falhar,
vale a saída: o plugin `google-services` entra aplicado só quando o arquivo do flavor existe,
e o CI monta o arquivo do `stg` a partir de um segredo do Environment `staging` (T040 e
T069). O resultado da prova entra como nota no fim deste ADR.

**Um projeto do Firebase agora.** Com dois apps Android, `dev` e `stg` (Q8 da spec 006). A
produção ganha um projeto próprio junto com o projeto de produção do Supabase (ADR-0021).

**Mensagens só de dados, mostradas pelo app (R2).** A função manda a mensagem sem o bloco
`notification`, só com `data` e prioridade alta. O app recebe aberto (`onMessage`) ou em
segundo plano (`onBackgroundMessage`), confere se a mensagem é do aparelho da conta logada e
mostra com o `flutter_local_notifications`, que também cria as duas categorias (canais do
Android), limpa a bandeja ao sair da conta e entrega o toque com o app fechado. O título e o
texto são montados no celular com o ARB, a partir dos dados curtos do banco.

**A bandeja (R18; respostas P2 e P3 do dono).** A identidade da notificação sai do
`appointment_id` nos avisos de horário (lembrete e cancelamento) e do id do aviso na vaga.
Assim o cancelamento toma o lugar do lembrete do mesmo horário, e a repetição de um aviso
troca a primeira em vez de somar. Toda notificação sai com `timeoutAfter` até o
`expires_at` (o início do horário; na vaga, o fim do dia dela no fuso do salão), e o
Android a tira sozinho, sem alarme nem tarefa agendada no celular.

**Envio pela API HTTP v1 do FCM (R7).** A `dispatch-notifications` fala direto com a API, sem
SDK: o token de acesso vem de um JWT RS256 assinado pela WebCrypto com a conta de serviço
(`FCM_SERVICE_ACCOUNT`, nos segredos das Edge Functions) e fica guardado por 55 minutos. O
`ttl` vai até o início do horário e o `collapse_key` é o id do aviso.

**O manifesto sob controle (R16).** `POST_NOTIFICATIONS` declarada; nenhuma permissão de
alarme exato (`SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`) nem receptor de lembrete agendado.
O `tools/quality/check_android_permissions.sh` lê o manifesto final do build `stg` no CI e
falha se aparecer permissão fora da lista.

## Alternativas consideradas

- **OneSignal e parecidos:** no Android também passam pelo FCM; só somam outro painel e
  outro processador de dados pessoais.
- **Bloco `notification` mostrado pelo sistema:** com o app fechado, o Android mostra sem
  passar pelo código do app. Não daria para descartar a mensagem de outra conta, escrever o
  dia certo, usar as categorias, mostrar com o app aberto nem limpar a bandeja.
- **`flutterfire configure`:** gera um `firebase_options.dart` com os valores no código e
  soma o plugin do Gradle. Versiona configuração por ambiente, contra a regra 12 da seção 6
  do `CLAUDE.md`.
- **`firebase-admin` na função:** pesado no runtime das Edge Functions do Supabase, para uma
  única chamada HTTP.
- **Tirar a notificação vencida com uma tarefa agendada no celular:** precisaria de alarme,
  contra o FR-012. O `timeoutAfter` é do próprio Android (a partir do 8, o `minSdk` atual).

## Consequências

- O dono cria o projeto do Firebase, os apps `dev` e `stg` e a conta de serviço; a chave de
  envio fica só nos segredos das functions (`docs/engineering/chaves-e-segredos.md`).
- O canal `push` nasce desligado no banco e o dono liga depois da primeira prova no celular
  (`private.set_notification_channel('push', true)`, `supabase/README.md`).
- Um app que a pessoa forçou a parada nos ajustes não recebe mensagem de dados até ser
  aberto de novo (regra do Android, vale também para o bloco `notification`). Fabricantes que
  fecham apps em segundo plano podem atrasar: o roteiro do celular usa duas marcas.
- Toda atualização dos três pacotes passa pela checagem do manifesto no CI, que pega
  permissão nova somada sem aviso.
- O iPhone entra depois, com o APNs, pela mesma função e pelos mesmos dados curtos.

## Nota: resultado da prova da fase 0

Pendente. Quando T003 sair, esta nota diz qual caminho valeu (o Firebase ligado só pelo Dart
ou a saída com o plugin do Gradle) e em que celular foi provado.

## Nota: completado pela spec 010 (07/12/2026)

O Horélia Negócios recebe avisos no navegador pelo **Web Push padrão, com a chave VAPID, sem o
Firebase** (ADR-0040): canal `web_push` na mesma fila, tabela de inscrições própria e um
service worker do site (`push-sw.js`). O push do app da cliente continua como está aqui.

