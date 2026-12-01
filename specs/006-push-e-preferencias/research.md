# Research: push no Android e preferências

Decisões técnicas do plano da spec 006, cada uma com o porquê e as alternativas. As de
produto que sobraram (P1 a P4) foram respondidas pelo dono em 01/12/2026, todas na opção A
([plan.md](plan.md#respostas-do-dono-01122026)); as que mudam uma decisão técnica estão em R9
(P1) e R18 (P2 e P3).

## R1. Firebase ligado pelo Dart, sem o arquivo `google-services.json` no build

**Decisão.** O app chama `Firebase.initializeApp(options: FirebaseOptions(...))` com quatro
valores do `config/<flavor>.json` (`FIREBASE_API_KEY`, `FIREBASE_APP_ID`,
`FIREBASE_PROJECT_ID`, `FIREBASE_MESSAGING_SENDER_ID`). O plugin `google-services` do Gradle
não entra. O dono baixa o `google-services.json` de cada app (`dev` e `stg`), guarda fora do
git (o `.gitignore` já ignora) e copia os quatro valores para o `config/<flavor>.json`; no
CI, os do `stg` viram variáveis do Environment `staging`.

**Por quê.** Segue o padrão do ADR-0023: valor vazio desliga o serviço, e um build sem as
chaves roda normalmente (FR-011), inclusive no CI e nos testes. Com o plugin do Gradle, o
build do `stg` no CI quebraria sem o arquivo, e seria preciso guardar um arquivo inteiro como
segredo. Os quatro valores são públicos por natureza (vão dentro do APK).

**Risco e saída.** A primeira tarefa da implementação é uma prova curta num celular: receber
uma mensagem de dados com o Firebase ligado só pelo Dart. Se falhar, o plugin do Gradle
entra aplicado só quando o arquivo do flavor existe, e o CI monta o arquivo a partir de um
segredo.

**Alternativas.** `flutterfire configure` (gera `firebase_options.dart` com os valores no
código e adiciona o plugin do Gradle): versiona configuração por ambiente, contra a regra 12
do `CLAUDE.md`, seção 6.

## R2. Mensagens só de dados, mostradas pelo próprio app

**Decisão.** A função manda mensagens sem o bloco `notification`, só com `data` e prioridade
alta. O app recebe em segundo plano (`FirebaseMessaging.onBackgroundMessage`) ou aberto
(`onMessage`) e mostra a notificação com o `flutter_local_notifications`.

**Por quê.** Com o bloco `notification`, o Android mostra sozinho quando o app está fechado,
sem passar pelo código do app. Aí não daria para: descartar a mensagem de outra conta
(FR-021), escrever "hoje" ou "amanhã" certo na hora em que aparece (FR-003), usar as duas
categorias (FR-009), mostrar com o app aberto (FR-007, o Firebase não mostra nada nesse
caso) e limpar a bandeja ao sair (FR-020).

**Custo aceito.** Um app que a pessoa "forçou a parada" nos ajustes não recebe mensagem de
dados até ser aberto de novo (regra do Android). Isso também vale para o bloco
`notification`. Fabricantes que fecham apps em segundo plano podem atrasar: o roteiro usa
duas marcas (spec, casos de borda).

## R3. Texto curto montado no celular, a partir de dados do banco

**Decisão.** O banco manda os dados curtos (`private.push_data`): tipo, salão, fuso, início
em UTC (ou dia e período da vaga), ids e `expires_at`. O app monta o título e o texto da
Q7 com o ARB, o dia em relação a hoje no fuso do salão e a hora no fuso do salão.

**Por quê.** O dia relativo ("amanhã") só fica certo se for escrito na hora em que aparece:
um lembrete que atrasa e passa da meia-noite viraria "amanhã" errado se viesse pronto. Os
textos da interface ficam no ARB (regra 8). O que vai pelo Google é o mínimo da Q7, sem
serviço nem profissional.

**Alternativas.** Texto pronto no banco (como a lista do app): erra o dia relativo depois da
meia-noite. Texto pronto na função: o mesmo problema e uma terceira cópia dos textos.

## R4. Aparelhos em `public.push_devices`, sem acesso direto

**Decisão.** Uma tabela com o código único, a conta, o sistema, o flavor, a versão e as
datas ([data-model.md](data-model.md#publicpush_devices)). RLS ligada, sem política e sem
GRANT para os papéis da API. Escrita por `register_push_device` e `unregister_push_device`;
leitura do código só por `claim_notification_deliveries` (`service_role`). Esquecer é
apagar a linha. Limite de 10 aparelhos por conta.

**Por quê.** O código do aparelho é segredo: quem tem o código e a chave de envio manda push
para aquele celular. Nem a própria conta precisa ler depois de registrar. Apagar (e não
`deleted_at`) porque um código esquecido não serve para nada e não é histórico de negócio.
O limite evita crescer sem fim com reinstalações (o código muda a cada uma).

**Alternativas.** Tabela em `private`: fora da API, mas as funções do app precisariam do
mesmo `security definer`, e o padrão do repositório para "só por função" é tabela em
`public` sem GRANT (`notification_deliveries`). Coluna `token` com GRANT por coluna: mais
fácil de errar numa migration futura.

## R5. A conta certa no celular: o `device_id` na mensagem

**Decisão.** Cada push leva o `device_id` (o `id` da linha em `push_devices`). O app guarda,
ao registrar, o `device_id` da conta logada. Ao chegar uma mensagem, mostra só se os dois
forem iguais. Sair da conta apaga o `device_id` guardado na hora, sem rede. Quando o mesmo
código é registrado por outra conta, a linha ganha `id` novo.

**Por quê.** Cobre o caso difícil do FR-020: sair sem internet, o servidor ainda acha que o
celular é da conta A, e chega um push de A. O celular descarta porque não tem mais o
`device_id` de A. Se a mãe entra no mesmo celular, o registro move o código para ela com
`id` novo, e um push antigo de A (com o `id` velho) também é descartado. O `device_id` não
diz nada a quem o vê no caminho (é um uuid sem ligação com a conta fora do banco).

**Saída da conta, em ordem:** apagar o `device_id` e limpar a bandeja (na hora); com
internet, `unregister_push_device` (até 2 s); sair do Supabase; `deleteToken` no Firebase,
ou guardar a pendência para a próxima abertura, antes de qualquer registro
([contracts/app.md](contracts/app.md#sair-da-conta-fr-020-research-r5)).

**Alternativas.** Mandar o id da conta: o mesmo efeito, com um identificador da pessoa
passando pelo Google. Uma função para `anon` esquecer o aparelho depois de sair: abre uma
porta sem sessão para pouco ganho, já que o descarte no celular e o `deleteToken` resolvem.

## R6. Quais envios nascem, e a conferência antes de mandar

**Decisão.** `private.deliver_notification` (recriada) cria o envio de push só quando o
canal está ligado, o aviso é de cliente, o tipo está na lista da Q1, `push_enabled` e o tipo
estão ligados nas preferências. Sem aparelho, o envio já nasce `skipped` com `no_device`
(sem acordar a função à toa). O e-mail passa a respeitar `email_enabled` e o tipo (Q4).
`claim_notification_deliveries` confere de novo na hora de pegar: conta excluída,
preferência desligada depois, horário que mudou de situação, vaga que não vale mais,
prazo vencido ([data-model.md](data-model.md#o-que-o-envio-confere-antes-de-mandar)). E
devolve `attempts`, para a função saber quando é a última tentativa (Sentry, R12).

**Por quê.** O FR-001 pede três condições ao mesmo tempo e o FR-005 pede a conferência logo
antes de mandar. Decidir no banco segue a constitution II e o ADR-0030 (a função só envia).
A conferência na hora de pegar cobre o que mudou entre a entrega na lista e o envio, que
pode levar minutos quando há repetição.

**Uma linha por aviso, não por aparelho.** O registro de envio continua com a chave única
`(notification_id, channel)`. A função manda para todos os aparelhos e resume o resultado
([contracts/envio-push-e-sentry.md](contracts/envio-push-e-sentry.md)). Uma tabela por
aparelho daria mais detalhe sem uso no beta.

## R7. Firebase Cloud Messaging pela API HTTP v1, sem SDK

**Decisão.** A função pede o token de acesso com um JWT RS256 assinado pela WebCrypto do
Deno e chama `messages:send` uma vez por aparelho. Token guardado em memória por 55 min.
`ttl` até `expires_at`, `priority` alta, `collapse_key` igual ao id do aviso.

**Por quê.** É uma chamada HTTP e uma assinatura, como o Resend sem SDK no ADR-0030. O
`firebase-admin` puxa dezenas de pacotes do Node, pesa no tempo de partida da Edge Function
e tem histórico de incompatibilidade com o runtime do Supabase. A API antiga (chave do
servidor) foi desligada pelo Google.

**Repetição sem duplicar.** O FCM não tem chave de idempotência. Se uma repetição reenviar
para um aparelho que já recebeu, o app mostra com a mesma identidade (tirada do id do aviso),
e a segunda troca a primeira, sem somar.

## R8. Preferências: três colunas e uma chave por chamada

**Decisão.** `waitlist_opening`, `push_enabled` e `email_enabled` em
`profile_notification_preferences`, com os padrões da Q3. Nova função
`set_notification_preference(p_key, p_value)`; `get_notification_preferences` recriada com
as quatro escolhas; `save_notification_preferences` (antecedência) continua para a CLI-46.
No app, `NotificationPreferences` perde `careReminders`, `marketing` e `whatsapp`.

**Por quê.** Cada chave salva sozinha (FR-034). Com uma chave por chamada, dois aparelhos
mudando chaves diferentes ao mesmo tempo não apagam a escolha um do outro. Os campos sem uso
saem pelo princípio IX: voltam com as specs deles ("Hora de voltar", marketing, WhatsApp),
cada uma com o seu consentimento.

**Alternativas.** Uma função com as quatro escolhas juntas: a última gravação apagaria a
mudança feita no outro aparelho. Tabela chave e valor: flexível demais para três chaves.

## R9. A oferta das notificações (Q2) fica no celular, por conta

**Decisão.** O estado da oferta (`never`, `laterAtSignUp`, `laterTwice`, `granted`,
`deniedBySystem`) fica no `shared_preferences`, com a conta na chave. A permissão do Android
é lida do sistema a cada vez (`areNotificationsEnabled`). Pedir ao sistema só no Android 13
ou mais novo; no 12 ou mais antigo, a permissão já vem dada e o celular registra ao entrar.
A chave antiga da spec 002 é trocada, e as respostas antigas não valem.

**Por quê.** A permissão é de cada celular, e a oferta existe por causa dela. Guardar no
servidor faria o segundo celular herdar um "Agora não" que nunca foi dito ali. O "negou no
Android" não precisa ser descoberto pelo sistema: o app só pede uma vez por oferta e grava
`deniedBySystem` quando a resposta é não.

**Momentos (Q2 e P1).** `signUp` (fluxo de entrada de uma conta nova), `signIn` (logo depois
de entrar pelo Entrar numa conta que já existe) e `booked` (CLI-35). Em `signUp` e `signIn`,
a oferta aparece se o estado é `never`; em `booked`, se é `never` ou `laterAtSignUp`. "Agora
não" em `signUp` ou `signIn` grava `laterAtSignUp`; em `booked`, `laterTwice`. Um celular novo
começa sem estado para a conta (`never`), por isso a P1 cabe sem estado novo. O fluxo de
entrada aberto sobre outra tela (regra 16) não mostra a oferta, como já não mostra as telas de
permissão da conta criada no meio do caminho (`entry_flow.dart`).

## R10. Toque na notificação: rotas tipadas com a origem

**Decisão.** O toque vira uma rota tipada com `from=push`. A saída sem tela embaixo vai para
Agendamentos (avisos de horário) ou Notificações (vaga). O app marca o aviso como lido sem
esperar. Com o app fechado, o toque chega por `getNotificationAppLaunchDetails` do
`flutter_local_notifications` e é lido no `bootstrap` antes da primeira rota.

**Por quê.** As telas de destino já existem e já tratam os estados (spec 005): o plano só
liga o toque a elas, com as regras 15 e 16. Como a mensagem é só de dados (R2),
`FirebaseMessaging.getInitialMessage` não traz o toque.

## R11. Abrir os ajustes do Android sem pacote novo

**Decisão.** Um canal de plataforma de um método só no `MainActivity.kt`, que abre
`Settings.ACTION_APP_NOTIFICATION_SETTINGS` da Horélia.

**Por quê.** São poucas linhas de Kotlin. Um pacote como `app_settings` traria código para
iPhone e outras telas de ajustes sem uso (princípio IX e regra de dependência do `CLAUDE.md`,
seção 3).

## R12. Sentry nas Edge Functions com `@sentry/deno` e lista branca

**Decisão.** `@sentry/deno` num módulo só (`_shared/sentry.ts`), ligado pelo `SENTRY_DSN`,
com `defaultIntegrations: false`, `sendDefaultPii: false`, sem rastreio de desempenho,
`beforeSend` com lista branca de campos, `fingerprint = [fn, step, code]` e `flush` antes de
responder. Vai só a falha final de um passo de fora e a exceção não esperada. Projeto
próprio no Sentry ("horelia-functions").

**Por quê.** A decisão de 26/11/2026 põe o Sentry nas funções nesta spec. O SDK oficial é o
caminho documentado pelo Supabase e dá agrupamento, pilha e versões. A lista branca (e não
uma lista negra) garante o FR-041 mesmo quando um erro novo traz um campo que ninguém previu.
`defaultIntegrations: false` porque o runtime do Supabase não tem os ganchos globais do Deno.
Projeto próprio para que os alertas e as versões das funções não se misturem com os do app.

**Alternativas.** Mandar o evento à mão pela API de envelopes do Sentry (sem pacote): menos
código de fora, mas refaz pilha, agrupamento e envio, que o SDK já resolve. Ficar sem Sentry:
contra a decisão do dono.

## R13. Aparelho esquecido depois de 90 dias sem abrir o app

**Decisão.** `register_push_device` a cada abertura atualiza `last_seen_at`; a tarefa diária
`push-purge-devices` apaga os parados há mais de 90 dias. O Firebase dizendo que o código
não existe mais esquece na hora (`forget_push_device`).

**Por quê.** É o prazo da spec (premissas: mais longo que o horizonte de 60 dias da agenda).
O SC-007 pede 24 horas para o código que não existe mais: na hora do envio já cumpre.

## R14. Exclusão da conta

**Decisão.** Um trigger novo, `profiles_erase_push_devices`, em `profiles` (o mesmo momento
do `profiles_erase_agenda` da spec 005), apaga os aparelhos. `get_account_deletion_summary`
ganha `push_devices`; `private.export_agenda_data` troca `reminder_lead` por
`notification_preferences` (as quatro escolhas) e ganha `push_devices` sem o código. No
celular, a exclusão faz os passos locais da saída.

**Por quê.** Regra 12 da seção 7 e FR-040. Um trigger próprio evita recriar a função da
spec 005 só para somar uma linha. A conferência de conta excluída em
`claim_notification_deliveries` cobre o envio que já estava na fila.

## R15. Canal desligado pela Horélia e build sem Firebase

**Decisão.** O canal `push` em `private.notification_channels` começa desligado e o dono
liga com `private.set_notification_channel('push', true)` depois da primeira prova no
celular. O app esconde a oferta e a chave do push quando o canal está desligado ou o build
não tem Firebase. Desligar o canal no meio do beta para tudo na hora: nenhum envio novo nasce
e a função recusa o que está na fila (`not_configured`).

**Por quê.** FR-010, FR-011 e o princípio VIII (recurso incompleto entra desligado).

## R16. O manifesto do Android sob controle

**Decisão.** `POST_NOTIFICATIONS` declarada; `AD_ID` removida com `tools:node="remove"`;
início automático do Firebase desligado; nenhum receptor de lembrete agendado nem permissão
de alarme exato. Uma checagem no CI lê o manifesto final do `stg` e falha se aparecer
permissão fora da lista.

**Por quê.** FR-012 e SC-008. Os pacotes do Google podem somar permissões no manifesto
final sem aviso numa atualização; a checagem pega isso no CI.

## R17. Testes

| Nível | Onde | Prova |
|---|---|---|
| pgTAP | `140_push_devices` | registrar, mover, limite de 10, desregistrar só o próprio, conta excluída, acesso de cada papel |
| pgTAP | `141_notification_preferences` | padrões, uma chave por vez, chave errada, conta excluída, isolamento entre contas |
| pgTAP | `142_push_deliveries` | quais envios nascem (cada linha da tabela do data-model), `no_device`, cada conferência do pegar, códigos finais, dados curtos sem serviço nem recado, `expires_at` no fuso do salão (com horário de verão) |
| pgTAP | `143_push_account_effects` | exclusão apaga aparelhos, resumo conta, cópia sem código; tarefa dos 90 dias |
| pgTAP | ampliados: `000_foundation` (guarda da tabela nova), `128_notifications` (o e-mail respeita a preferência), `131_account_and_closing` (cópia com as quatro escolhas) | |
| function | `deno test` | [contracts/envio-push-e-sentry.md](contracts/envio-push-e-sentry.md#testes-deno-test) |
| app | `test`, `bloc_test`, `flutter_test` | [contracts/app.md](contracts/app.md#testes) |
| E2E | Patrol, cenários E30 a E33 | [quickstart.md](quickstart.md#6-ponta-a-ponta) |
| aparelho | roteiro do dono | [quickstart.md](quickstart.md#5-no-celular-android) |

## R18. A bandeja do Android: cancelamento no lugar do lembrete e notificação que vence (P2 e P3)

**Decisão.** A identidade da notificação no `flutter_local_notifications` (o par `tag` e
`id`) sai do `appointment_id` nos avisos de horário (lembrete e cancelamento) e do
`notification_id` na vaga. Assim, o cancelamento de um horário troca o lembrete dele na
bandeja (P2), e a repetição de um mesmo aviso troca a primeira, sem somar (R7). Toda
notificação é mostrada com `timeoutAfter` igual ao tempo até o `expires_at` (o início do
horário; para a vaga, o fim do dia dela no fuso do salão), e o Android a tira sozinho, mesmo
sem internet (P3). O `collapse_key` no Firebase continua sendo o id do aviso.

**Por quê.** As duas respostas do dono são só da bandeja de cada celular: nada muda no banco
nem na função. O `timeoutAfter` é do próprio Android (a partir do 8, o `minSdk` atual) e não
precisa de alarme exato nem de tarefa agendada no celular (FR-012).

**Alternativas.** Apagar o lembrete com `cancel(id)` ao receber o cancelamento: o mesmo
efeito com duas chamadas e uma corrida quando os dois chegam juntos. Tarefa agendada no
celular para tirar a notificação vencida: precisaria de alarme, contra o FR-012.

## Casos de borda de fluxo (WORKFLOW 4.5), por ação

"sim" = tem teste; "n/a" = não se aplica (motivo na nota).

| Ação (tela) | Voltar durante | Toque duplo | Controles | Falha | Trocar escolha | Por link | Parâmetro ruim | Convidada | Disputa | Fuso |
|---|---|---|---|---|---|---|---|---|---|---|
| "Ativar notificações" (CLI-06) | sim | sim | sim | sim¹ | n/a² | n/a³ | n/a³ | n/a⁴ | n/a⁵ | n/a⁶ |
| chave da CLI-62 | sim | sim | sim | sim | n/a² | sim | n/a⁷ | sim | n/a⁵ | n/a⁶ |
| "Abrir ajustes" (CLI-62) | n/a⁸ | sim | n/a⁸ | sim | n/a² | sim | n/a⁷ | sim | n/a⁵ | n/a⁶ |
| tocar na notificação | n/a⁸ | sim | n/a⁸ | sim | n/a² | sim | sim | sim | sim⁹ | sim |
| sair da conta (perfil) | sim | sim | sim | sim | n/a² | n/a³ | n/a³ | n/a⁴ | n/a⁵ | n/a⁶ |

Notas: ¹ o pedido do Android não falha, mas o registro no servidor pode: a permissão fica e o
registro tenta na próxima abertura; ² nenhuma escolha anterior depende desta; ³ não abre por
link; ⁴ só existe com conta; ⁵ não ocupa a agenda; ⁶ não lê nem grava data; ⁷ a rota não tem
parâmetro; ⁸ abre outra tela ou app, sem ação em andamento; ⁹ "Abriu uma vaga" depois que
outra cliente ficou com ela (regra da spec 005).

## Dependências novas (cada uma com ADR)

| Dependência | Onde | Para quê | ADR |
|---|---|---|---|
| `firebase_core` | `apps/cliente` | ligar o Firebase pelo Dart (R1) | ADR-0033 |
| `firebase_messaging` | `apps/cliente` | receber as mensagens e o código do aparelho | ADR-0033 |
| `flutter_local_notifications` | `apps/cliente` | mostrar, categorias, bandeja, toque com o app fechado (R2) | ADR-0033 |
| `@sentry/deno` (npm) | `supabase/functions` | erros das funções (R12) | ADR-0034 |

Versões: a estável mais nova de cada uma na implementação, conferida contra o Flutter
3.47.9 e o Deno 2 do CI, fixada no `pubspec.lock` e no `deno.lock`. Os pacotes do Firebase
saem da mesma família de versões (o `firebase_core` manda na compatibilidade). Nenhuma
dependência nova para o envio (API HTTP v1 com WebCrypto, R7) nem para abrir os ajustes
(R11).

## Rascunho do ADR-0033: Push no Android pelo Firebase, mostrado pelo app

- Status: aceito (plano aprovado pelo dono em 01/12/2026); escrito na implementação
- Origem: plano da spec 006; atualiza o ADR-0023 (projeto do Firebase e flavors)

**Contexto.** O lembrete só protege contra a falta se chegar com o app fechado (REA L2). No
Android, o único caminho é o Firebase Cloud Messaging (ADR-0023). A spec 006 pede descarte
da mensagem de outra conta, texto curto com o dia certo, duas categorias e bandeja limpa ao
sair.

**Decisão.**
- `firebase_core` e `firebase_messaging` só para o push: sem Analytics, Crashlytics ou
  outro produto do Firebase; `AD_ID` removido; início automático desligado.
- Firebase ligado pelo Dart com quatro valores do `config/<flavor>.json`; sem o plugin
  `google-services` (vazio desliga, como o ADR-0023).
- Um projeto do Firebase agora, com os apps Android `dev` e `stg`; a produção ganha um
  projeto próprio com o projeto de produção do Supabase (Q8 da spec 006).
- Mensagens só de dados, mostradas pelo `flutter_local_notifications`, que também cria as
  categorias, limpa a bandeja e traz o toque com o app fechado.
- Envio pela API HTTP v1 do FCM na `dispatch-notifications`, sem SDK, com JWT assinado pela
  WebCrypto.

**Alternativas.** OneSignal e parecidos (no Android também passam pelo FCM, com outro painel
e outro processador de dados); bloco `notification` mostrado pelo sistema (não permite o
descarte por conta nem o dia certo); `firebase-admin` na função (pesado no runtime do
Supabase).

**Consequências.** O dono cria o projeto e a conta de serviço; a chave de envio fica nos
segredos das functions; o iPhone entra depois com o APNs pela mesma função; uma checagem no
CI vigia as permissões do manifesto final.

## Rascunho do ADR-0034: Sentry nas Edge Functions

- Status: aceito (plano aprovado pelo dono em 01/12/2026); escrito na implementação
- Origem: decisão do dono de 26/11/2026 (`decisions.md`, 6.2 "Sentry nas funções do
  servidor"); plano da spec 006, R12

**Contexto.** Com o push, as funções falam com três serviços de fora (Resend, Google e
PostHog). Hoje uma falha só aparece no registro de cada envio e nos logs da função.

**Decisão.** `@sentry/deno` num módulo compartilhado, ligado pelo `SENTRY_DSN` (vazio
desliga), sem integrações padrão, sem dado pessoal (`beforeSend` com lista branca), sem
rastreio de desempenho, agrupado por função, passo e código, com `flush` antes de responder.
Projeto próprio ("horelia-functions"). Vai só a falha final de um passo de fora e a exceção
não esperada.

**Alternativas.** Envio à mão pela API de envelopes; ficar só com os logs.

**Consequências.** Toda função nova usa o módulo; o `deno test` prova a lista branca; o dono
cria o projeto e guarda o DSN nos segredos das functions.
