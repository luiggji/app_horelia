# Contrato: o que muda no app da cliente

Só o `apps/cliente`. O Horélia Negócios não muda (push para o salão está fora, spec). Telas
sem redesenho: CLI-06, CLI-35, CLI-36, CLI-46, CLI-51 e CLI-62 da V2, com os avisos do DS-06.
Arquitetura do `CLAUDE.md`, seção 6 (MVVM, Cubit, get_it, `Result`).

## Feature nova `push` (`lib/features/push/`)

Criada com `tools/create_feature.sh cliente push`. Fica no app: o Negócios não precisa dela
(regra de extração).

```text
lib/features/push/
├── domain/
│   ├── entities/        # PushPermission, PushMessage, NotificationOffer
│   ├── repositories/    # PushRepository, NotificationOfferRepository
│   └── use_cases/       # ShouldOfferNotifications, SignOutAndForgetDevice, GetActiveChannels
├── data/
│   ├── services/        # FirebaseMessagingService, LocalNotificationsService, PushDevicesService, SystemSettingsService
│   ├── repositories/    # FirebasePushRepository, DisabledPushRepository, LocalNotificationOfferRepository
│   ├── models/          # PushMessageDto (freezed), DeviceRegistrationDto
│   ├── mappers/         # PushMessageMapper
│   ├── push_text.dart   # texto curto da Q7, a partir do ARB
│   └── push_background.dart  # handler de segundo plano (função de topo, @pragma('vm:entry-point'))
└── push_di.dart
```

### Entidades (Dart puro)

| Entidade | Conteúdo |
|---|---|
| `PushPermission` | `granted`, `denied`, `notAsked`, `unsupported` (iPhone, web, Android sem Firebase no build ou canal desligado) |
| `PushMessage` | `notificationId`, `kind`, `deviceId`, `establishmentName`, `timezone`, `startsAt?`, `appointmentId?`, `askAttendance`, `localDate?`, `periodLabel?`, `expiresAt` |
| `NotificationOffer` | o que a cliente já respondeu neste celular: `never`, `laterAtSignUp`, `laterTwice`, `granted`, `deniedBySystem` |

### `PushRepository`

| Método | Faz |
|---|---|
| `Future<Result<PushPermission>> permission()` | estado atual da permissão neste celular |
| `Future<Result<PushPermission>> requestPermission()` | pede ao Android (só no 13 ou mais novo); uma chamada em andamento por vez |
| `Future<Result<void>> syncDevice()` | com conta e permissão: pega o código no Firebase, chama `register_push_device`, guarda o `device_id`; sem permissão: `unregister_push_device` e apaga o `device_id` |
| `Future<Result<void>> forgetDevice()` | o passo de "Sair da conta" (abaixo) |
| `Stream<PushTap> taps()` | toques em notificações (app fechado, em segundo plano ou aberto) |
| `Future<Result<void>> openSystemSettings()` | abre os ajustes de notificação da Horélia no Android |

`DisabledPushRepository` responde `unsupported` e não faz nada: é a do iPhone, da prévia web
e do build sem as chaves do Firebase (FR-011, FR-018).

### Casos de uso (juntam mais de um repositório)

| Caso de uso | Regra |
|---|---|
| `ShouldOfferNotifications(moment)` | decide se a CLI-06 aparece no cadastro (`signUp`), logo depois de entrar numa conta antiga (`signIn`, P1) ou no "Horário marcado" (`booked`): Android 13+, Firebase no build, canal push ligado, permissão `notAsked`, fluxo de entrada sem tela embaixo (em `signUp` e `signIn`), e o estado da oferta (Q2 e P1: em `signUp` e `signIn` se `never`; em `booked` se `never` ou `laterAtSignUp`). "Agora não" em `signUp` ou `signIn` grava `laterAtSignUp`; em `booked`, `laterTwice` (research R9) |
| `SignOutAndForgetDevice` | o "Sair da conta" do perfil passa a chamar este caso de uso em vez do `AuthRepository` direto |
| `GetActiveChannels` | os canais por onde ela recebe de verdade (FR-037): lista do app sempre; push se ligado pela Horélia, `push` nas preferências e permissão dada neste celular; e-mail se ligado pela Horélia e `email` nas preferências |

## "Sair da conta" (FR-020, research R5)

Em ordem, sem esperar a rede para os passos 1 e 2:

1. apaga o `device_id` guardado (o handler de segundo plano passa a descartar tudo);
2. tira da bandeja as notificações da Horélia (`cancelAll`);
3. com internet, `unregister_push_device(device_id)` com até 2 s de espera (sem resposta,
   segue);
4. sai da conta no Supabase (spec 003, sem confirmação);
5. apaga o código no Firebase (`deleteToken`); sem internet, guarda
   `push.pending_token_delete` e tenta de novo na próxima abertura, **antes** de registrar
   qualquer conta.

Trocar de conta passa pelos mesmos passos. Excluir a conta faz 1, 2 e 5 no celular; o banco
apaga os aparelhos na exclusão.

## Mostrar a notificação (research R2 e R3)

`push_background.dart` recebe a mensagem com o app fechado ou em segundo plano;
`FirebaseMessaging.onMessage` recebe com o app aberto. Os dois chamam o mesmo código:

1. lê o `device_id` guardado; diferente do da mensagem, ou nenhum: descarta (FR-021);
2. `expires_at` já passou: descarta (FR-004);
3. monta o título e o texto curtos com o ARB (`lookupAppLocalizations(pt_BR)`), o dia em
   relação a hoje no fuso do salão (`horelia_core`, ADR-0016) e a hora no fuso do salão;
4. mostra com `flutter_local_notifications`:
   - categoria "Seus horários" (lembrete e cancelamento) ou "Vagas da lista de espera"
     (FR-009), importância alta;
   - identidade da notificação (`tag` e `id`) tirada do `appointment_id` nos avisos de
     horário e do `notification_id` na vaga: a repetição troca, não soma, e o cancelamento
     toma o lugar do lembrete do mesmo horário (P2, research R18);
   - `timeoutAfter` = o tempo até o `expires_at`: a notificação some sozinha quando o
     horário começa (a de vaga, no fim do dia dela) (P3, research R18);
   - ícone pequeno da marca em uma cor (gerado por `tools/design/build_brand.cjs`) e a cor
     de destaque do token `raspberry`;
   - visibilidade privada: segue o ajuste do Android de esconder conteúdo na tela bloqueada;
   - o toque leva `notification_id`, `kind` e os ids.

Com o app aberto, a notificação aparece no sistema igual, e o ponto no sino atualiza pelo
sinal da spec 005 (FR-007).

## Tocar na notificação (FR-025 a FR-028)

`PushTap` vira uma rota tipada do `go_router`, com a origem marcada:

| Tipo | Rota | Saída sem tela embaixo |
|---|---|---|
| lembrete, cancelamento | detalhe do horário (CLI-41) com `appointmentId` e `from=push` | Agendamentos |
| vaga | o caminho do "Quero a vaga" da CLI-51 com `notificationId` e `from=push` | Notificações |

- Antes de abrir: `mark_notification_read(notification_id)` (sem esperar; falha não segura
  a tela).
- `device_id` da mensagem diferente do guardado: abre o Início e não mostra nada (FR-026).
- Sessão vencida: o convite para entrar, e a volta para a mesma rota (regra 16).
- As telas já conferem o id contra os dados e tratam cancelado, passado e vaga preenchida
  (CLI-37) desde a spec 005; o plano só acrescenta o parâmetro `from=push` às rotas.
- App fechado: `getInitialMessage` não serve (a mensagem é só de dados); o toque chega por
  `getNotificationAppLaunchDetails` do `flutter_local_notifications`.

## Telas tocadas

| Tela | Muda |
|---|---|
| CLI-06 (permissão) | "Ativar notificações" chama `requestPermission`; trava a tela até a resposta (regra 13); "Agora não" grava `laterAtSignUp`; aparece só quando `ShouldOfferNotifications` diz sim: no fim do fluxo de entrada de uma conta nova e, com a P1, no fim do fluxo de entrada de uma conta antiga (os dois só quando o fluxo foi aberto sem tela embaixo) |
| CLI-35 ("Horário marcado") | a oferta das notificações segue `ShouldOfferNotifications`, com o mesmo componente |
| CLI-62 (preferências) | chaves de verdade: "Vagas da lista de espera", "Notificação do app" (só se suportado), "E-mail" (só se ligado pela Horélia); cada chave salva sozinha, travada enquanto salva, volta e mostra o aviso se falhar (FR-034); aviso "As notificações estão desligadas no celular" com "Abrir ajustes" quando a permissão é `denied`; ao voltar ao primeiro plano, relê a permissão (FR-016); somem WhatsApp, "Hora de voltar" e "Novidades e ofertas" (Q5) |
| CLI-36, CLI-46 | o texto dos canais vem de `GetActiveChannels` (FR-037) |
| CLI-64 (excluir conta) | a linha "As notificações param em todos os seus aparelhos" quando `push_devices > 0` |

## Entidades e repositórios existentes

- `NotificationPreferences` (spec 002): ficam `reminderLead`, `waitlist`, `push`, `email`;
  saem `careReminders`, `marketing` e `whatsapp`, sem uso nesta fatia (princípio IX; voltam
  com as specs deles). O padrão de `email` vira `true` (Q3).
- `NotificationsRepository.savePreferences` vira `setPreference(key, value)`, uma chave por
  vez, chamando `set_notification_preference`; a antecedência continua por
  `save_notification_preferences`.
- `DemoNotificationsRepository` acompanha a interface.
- `PermissionsRepository` (spec 002): `PermissionKind.notifications` passa a delegar ao
  `PushRepository`; a chave antiga das respostas guardadas é trocada (as respostas antigas
  não valem, spec, premissas).

## Bootstrap e configuração

- `bootstrap`: com as quatro chaves do Firebase no `config/<flavor>.json`, chama
  `Firebase.initializeApp(options: …)`, registra o handler de segundo plano, cria as duas
  categorias e liga os toques; sem elas, registra `DisabledPushRepository` (research R1).
- Chaves novas no `config/<flavor>.json` e no `*.example.json`: `FIREBASE_API_KEY`,
  `FIREBASE_APP_ID`, `FIREBASE_PROJECT_ID`, `FIREBASE_MESSAGING_SENDER_ID`. São públicas por
  natureza (vão dentro do app), como as do Supabase e do Sentry.
- A cada abertura com conta: tenta o `deleteToken` pendente, depois `syncDevice()`.

## Android

| Arquivo | Muda |
|---|---|
| `AndroidManifest.xml` | `POST_NOTIFICATIONS`; `firebase_messaging_auto_init_enabled = false` (nenhum código antes de entrar); remove `com.google.android.gms.permission.AD_ID` com `tools:node="remove"`; nenhuma permissão de alarme exato (FR-012) |
| `MainActivity.kt` | canal `br.com.horelia/settings` com um método: abre `Settings.ACTION_APP_NOTIFICATION_SETTINGS` da Horélia (research R11) |
| `res/drawable*/ic_stat_horelia` | ícone pequeno da notificação, gerado do símbolo |
| `build.gradle.kts` | sem o plugin `google-services` (research R1); `minSdk` confere com o exigido pelos pacotes novos |

Uma checagem nova no CI (`tools/quality/check_android_permissions.sh`) lê o manifesto
final do build `stg` e falha se aparecer permissão de alarme exato, `AD_ID` ou outra
permissão perigosa além de `POST_NOTIFICATIONS` e da localização da spec 004 (SC-008).

## Textos (ARB pt-BR)

Os títulos e textos da Q7 (spec, FR-003), as palavras do dia ("hoje", "amanhã", dia da
semana com a data), os nomes das duas categorias, o aviso de "desligadas no celular", o
botão "Abrir ajustes" e as frases de canais da CLI-36 e da CLI-46 por combinação.

Nos títulos, o nome do salão vem depois de um ponto no meio, sem preposição (decisão do
dono em 01/12/2026), e a hora sai como no resto do app: "Lembrete: amanhã às 09:00 ·
Studio Bela Flor", "Horário cancelado: hoje às 09:00 · Studio Bela Flor" e "Abriu uma
vaga: sexta, 5/12, de manhã · Studio Bela Flor".

## Medição (FR-044, ADR-0023)

| Evento | Propriedades |
|---|---|
| `notification_permission_answered` | `moment`: `sign_up`, `sign_in`, `booked`; `answer`: `granted`, `denied`, `later` |
| `push_opened` | `kind` |
| `push_preference_changed` | `key`, `value` |

Sem id do aviso, do aparelho, do salão ou da conta nas propriedades.

## Testes

| Nível | O que prova |
|---|---|
| unitário | `ShouldOfferNotifications` (cada linha da Q2 e da P1, fluxo aberto sobre outra tela, Android 12, permissão já dada, iPhone), `SignOutAndForgetDevice` (ordem dos passos, sem internet, pendência), `GetActiveChannels`, mapeador da mensagem, texto curto (hoje, amanhã, dia da semana, virada da meia-noite, outro fuso no celular, horário de verão), descarte por conta e por prazo, identidade na bandeja (cancelamento troca o lembrete do mesmo horário; vaga com a do aviso) e `timeoutAfter` até o `expires_at` |
| ViewModel | CLI-06 (pedido único, travado, resposta), CLI-62 (cada chave: salvando, sucesso, falha volta; permissão negada; volta dos ajustes), CLI-35 com e sem oferta |
| widget | CLI-62 com e sem push, com e sem e-mail, permissão negada, carregando, erro, convidada, fonte 2,0 e leitor de tela; CLI-06 travada; CLI-64 com aparelhos |
| E2E (Patrol) | permissão no cadastro e no "Horário marcado"; toque em notificação com o app fechado (lembrete e vaga); sair da conta e outra conta no mesmo emulador ([quickstart.md](../quickstart.md#6-ponta-a-ponta)) |
| aparelho de verdade | o roteiro da [quickstart.md](../quickstart.md#5-no-celular-android) (dois celulares, duas marcas) |
