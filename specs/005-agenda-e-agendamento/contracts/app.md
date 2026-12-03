# Contrato: o que muda nos apps e nos pacotes

MVVM do guia oficial com Cubit no papel de ViewModel (ADR-0024). As telas do app da cliente
não mudam de desenho: trocam a demonstração pelas implementações reais atrás das mesmas
interfaces da spec 002 ([contrato da 002](../../002-telas-v2-demonstracao/contracts/repositories.md)),
com as mudanças pequenas listadas aqui. O Horélia Negócios nasce com as três telas da Q1.

## App da cliente: repositórios reais

| Interface (spec 002) | Implementação real | Serviço (só embrulha) | Funções do banco |
|---|---|---|---|
| `AvailabilityRepository` | `SupabaseAvailabilityRepository` | `AgendaService` | `get_availability_month`, `get_available_slots`, `get_nearest_slots` |
| `BookingRepository` | `SupabaseBookingRepository` | `AgendaService` | `book_appointment` (com o `request_id` guardado por rascunho até a resposta, research R6), `join_waitlist` |
| `AppointmentsRepository` | `SupabaseAppointmentsRepository` | `AgendaService`, `HoreliaRealtime` | `list_my_appointments`, `get_my_appointment`, `confirm_attendance`, `cancel_appointment`, `get_reschedule_month`, `get_reschedule_slots`, `reschedule_appointment`, `set_appointment_reminder`, `leave_waitlist`; `watchChanges()` = sinais de `client:<id>` + volta ao primeiro plano + reconexão |
| `NotificationsRepository` | `SupabaseNotificationsRepository` | `NotificationsService`, `HoreliaRealtime` | `list_my_notifications`, `mark_notification_read`, `mark_all_notifications_read`, `count_my_unread_notifications` (+ sinal `notifications_changed`), `get_notification_preferences`, `save_notification_preferences`, `get_notification_channels`, `get_waitlist_offer` |

- Toda chamada passa por `guardSupabase` (ADR-0019); `23P01` e `slot_unavailable` chegam
  como `ConflictFailure(slot_unavailable)`.
- DTOs `freezed` em `data/models/` e mapeadores em `data/mappers/`; o instante vem em UTC e
  vira `ZonedDateTime` com o `timezone` que a própria resposta traz.
- O `review()` real devolve `ConflictFailure(reviews_unavailable)`; o botão "Avaliar" leva
  ao "Em breve" até a spec de avaliações (research R21).
- O Início: use case `GetHomeFeed` junta o `HomeRepository` (catálogo, spec 004) com
  `AppointmentsRepository.upcoming()` (próximo horário) e `past()` (agendar de novo, do
  último concluído). O `HomeViewModel` passa a chamar o use case.

## App da cliente: mudanças de forma (aditivas)

| Peça | Muda | Por quê |
|---|---|---|
| `AppointmentStatus` | + `noShow`, `cancelledByEstablishment`, `awaitingClose` | FR-052, FR-055 ("Não compareceu", "Cancelado pelo salão", "a confirmar pelo salão"); `isUpcoming` e as etiquetas tratam os três (DS-06) |
| `Appointment` | + `placeAcceptsBookings` (padrão `true`) | salão suspenso: "Remarcar" some (research R20); `canReschedule` passa a considerar |
| `AppointmentsRepository.reschedule` | + `{bool acceptLate = false}` | aviso antes da remarcação fora do prazo (research R7) |
| `AppointmentConflicts` | + `rescheduleNoticePassed`, `attendanceNotOpen`, `reviewsUnavailable` | códigos da feature |
| `ConflictCodes` (`horelia_core`) | + `establishmentUnavailable`, `bookingLimitReached`, `clientOverlap`, `serviceUnavailable`, `professionalUnavailable`, `noPreferenceDisabled`, `noteTooLong`, `waitlistDateInvalid`, `agendaConflict` | usados pelos dois apps; `profileIncomplete` alinha com a spec 003 |
| `NotificationKind` | + `appointmentCancelledByEstablishment` | o aviso neutro do salão; ícone e destino (detalhe do agendamento) |
| `NotificationItem` | + `hasOffer` | "Quero a vaga" busca o pedido por `get_waitlist_offer` e abre o agendamento no dia |
| `NotificationsRepository` | + `activeChannels()`, `waitlistOffer(id)` | textos da CLI-36 e CLI-46 com os canais ligados (research R18); "Quero a vaga" |
| `BookingRoute` | + `day` opcional (ISO 8601 com `Z` ou fuso, regra 15) | abrir no dia da vaga; dia inválido abre sem dia |
| `Place` (leitura da 004) | `freeCancelHours`, `lateToleranceMinutes` preenchidos; + `acceptsNoPreference` | combinados na aba Sobre; esconder "sem preferência" quando o salão desligou |
| `PlaceSummary`, `Professional` | `nextFreeSlot` preenchido | FR-009 (sem mudança de forma) |

O `BookingDraft`, o `BookingOutcome`, o `WaitlistRequest`, o `MonthAvailability` e o
`WaitlistItem` não mudam.

## App da cliente: telas tocadas (sem prancha nova)

| Tela | Muda |
|---|---|
| CLI-33 revisão | recusas novas com os avisos DS-06: limite de horários, horário sobreposto (com link para o outro), salão indisponível, serviço ou profissional que saiu (volta ao passo, regra 14) |
| CLI-35 horário marcado | o nome de quem atende vem do servidor também no "sem preferência" |
| CLI-36 lista de espera | texto com os canais ligados |
| CLI-40 e CLI-41 | etiquetas "Cancelado pelo salão", "Não compareceu", "A confirmar pelo salão"; "Você vem?" pelo `attendanceRequested` do servidor; sem "Remarcar" com o salão suspenso |
| CLI-42 cancelar | sem mudança (o `acceptLate` já existe) |
| CLI-43 remarcar | o aviso de fora do prazo também quando o servidor responde `reschedule_notice_passed` |
| CLI-46 lembrete | texto com os canais ligados |
| CLI-51 notificações | "Quero a vaga" abre o agendamento no dia; o aviso de cancelamento abre o detalhe |
| CLI-62 preferências | só a antecedência grava de verdade; as chaves de canal viram a linha informativa (P8) |

## Demonstração até o fim (research R21)

- A chave da Q12 da spec 004 escolhe, na subida, catálogo **e** agenda reais juntos. Cada
  `<feature>_di.dart` registra a implementação real ou a de demonstração conforme a chave.
- Com a spec 005 pronta: a chave liga para todos os builds, e saem
  `lib/demo/demo_availability.dart`, `demo_appointments.dart`, `demo_notifications.dart` e
  os repositórios `Demo*` de `booking`, `appointments` e `notifications`, com os testes
  deles. O `check_no_demo.sh` continua bloqueando a loja enquanto sobrar demonstração de
  outras specs.

## Pacotes

| Pacote | Muda |
|---|---|
| `horelia_core` | códigos novos em `ConflictCodes` |
| `horelia_data` | `HoreliaRealtime`: assina um tópico privado, renova o token do canal quando a sessão renova, avisa reconexão como um sinal; testes unitários com canal falso |
| `horelia_auth` (novo) | domínio e dados da conta da spec 003 (`AuthRepository`, `AuthSession`, serviço do Supabase Auth), tirados de `apps/cliente/lib/features/auth` pela regra de extração; o app da cliente passa a importar daqui, sem mudar comportamento |
| `horelia_ui` | `HAgendaTimeline`, `HAgendaEntry` (atendimento, limpeza, bloqueio, ausência, ocupado em outro lugar, sem fechar), `HAgendaWeekCell`, `HSidePanel`, com golden em fonte 1,0 e 2,0 e foco pelo teclado; só depois das pranchas aprovadas (research R23) |

## Horélia Negócios na web

```
apps/negocios/
├── lib/
│   ├── main_dev.dart, main_stg.dart, main_prod.dart
│   ├── demo/           # ids da demonstração (T147)
│   ├── app/            # bootstrap, router (rotas tipadas), di, l10n, tema do horelia_ui
│   ├── features/
│   │   ├── access/     # NEG-01 entrar, NEG-02 escolher o salão e aceitar convite
│   │   └── agenda/     # NEG-03 agenda, NEG-04 detalhe e as folhas das ações
│   └── l10n/app_pt.arb
├── web/                # index.html, manifest.json, _headers (CSP), ícones
├── config/             # dev.example.json, stg.example.json, prod.example.json
└── test/
```

### Demonstração do Negócios (T147)

- Enquanto as funções do banco não estavam na nuvem, o Negócios nasceu com uma demonstração
  moldada pelos mesmos contratos: `apps/negocios/lib/demo/` (ids) e os serviços `Demo*` de
  `access` (salões e convites), `agenda` e `reviews`. A chave `HORELIA_REAL_DATA` do
  `config/<flavor>.json` escolhe, na subida, o real ou a demonstração para as três juntas; a
  conta é sempre a real (spec 003).
- A chave vale `false` no `config.dart` e no `dev.example.json` (desenvolvimento e testes) e
  `true` no `stg.example.json` e no `prod.example.json`.
- Build publicado nunca mostra a demonstração: o `bootstrap` de `stg` e de `prod` para na
  partida sem `HORELIA_REAL_DATA=true` (`NegociosConfig.ensureFitFor`), e o job de publicação
  (T132, spec 010) roda `tools/quality/check_negocios_real_data.sh config/stg.json` antes do
  `flutter build web`.

### Rotas (`go_router_builder`)

| Rota | Tela | Regra 15 |
|---|---|---|
| `/sign-in` e `/sign-in/code` | NEG-01 | sem sessão, toda rota volta para cá e depois para a de origem (regra 16) |
| `/establishments` | NEG-02 | um salão só: vai direto para a agenda |
| `/e/:establishmentId/agenda?date=YYYY-MM-DD&view=day\|week&staff=` | NEG-03 | salão sem vínculo: "não encontrado"; data é o dia do calendário do salão; data inválida abre hoje; profissional de outra pessoa (para a profissional): a dela |
| `/e/:establishmentId/appointments/:appointmentId` | NEG-04 (painel ou folha sobre a agenda) | agendamento de outro salão ou fora do alcance: "não encontrado"; aberto sozinho: fechar leva à agenda daquele dia |

### Domínio, dados e ViewModels

| Feature | Entidades | Repositório (interface → real) | ViewModels |
|---|---|---|---|
| `access` | `MyEstablishment`, `PendingInvitation` | `EstablishmentsRepository` → `SupabaseEstablishmentsRepository` (`list_my_establishments`, `accept_invitation`); a conta pelo `horelia_auth` | `SignInViewModel`, `CodeViewModel`, `EstablishmentsViewModel` |
| `agenda` | `SalonAgenda`, `AgendaDay`, `AgendaEntry` (selada: atendimento, limpeza, bloqueio, ausência, ocupado), `SalonAppointment`, `AppointmentActions`, `AgendaHistoryItem` | `SalonAgendaRepository` → `SupabaseSalonAgendaRepository` (funções de [rpc-salao.md](rpc-salao.md); `watchChanges(salão, profissional?)` pelos tópicos `agenda:`) | `AgendaViewModel` (dia ou semana, profissional, ao vivo), `SalonAppointmentViewModel` (detalhe e ações), `BlockTimeViewModel`, `CancelBySalonViewModel` |

- Toda ação segue as regras 13 a 17: trava a tela enquanto envia, toque duplo faz uma só,
  falha mantém o que foi digitado (recado, motivo), e a ação disponível vem do servidor
  (`AppointmentActions`).
- Estados: carregando (esqueleto DS-01), vazio ("Nenhum horário neste dia"), sem internet
  e erro (DS-06), sem permissão.
- Tela larga a partir de 1024 px (colunas por profissional, detalhe em painel); estreita
  em lista com folha de baixo (ADR-0013).

## Textos (ARB)

- `apps/cliente/lib/l10n/app_pt.arb`: as etiquetas das situações novas, as recusas novas,
  as variantes de canal da CLI-36 e CLI-46 e a linha informativa da CLI-62, num bloco só
  (WORKFLOW 2.7), revisadas com `design:ux-copy`.
- `apps/negocios/lib/l10n/app_pt.arb`: tudo do Negócios.
- Os textos dos avisos não vêm do ARB: são do servidor (research R17).
