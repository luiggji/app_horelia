# Contrato: telas, features, rotas, estados e textos (spec 008)

Arquitetura do `CLAUDE.md`, seção 6 (MVVM por feature, Cubit, get_it, `Result<T>`, rotas
tipadas, textos no ARB, tokens do `horelia_ui`). Nenhuma tela vira código antes de a prancha
ser aprovada pelo dono ([plan.md](../plan.md#dependências-de-design)).

## Horélia Negócios (web)

### Navegação

A barra do topo (`NegociosTopBar`, hoje "Agenda" e "Avaliações") ganha **"Clientes"**
(`NegociosSection.clients`), para os três papéis. "Marcar" é um botão primário na barra de
ferramentas da agenda (NGW-03) e na ficha (NGW-25); não é uma seção. As specs 009 e 010 também
acrescentam seções; a ordem final da barra é do orquestrador
([plan.md](../plan.md#o-que-esta-spec-divide-com-as-specs-009-e-010)).

### Rotas novas (`apps/negocios/lib/app/router/app_router.dart`)

| Rota | Tela | Parâmetros conferidos (regra 15) |
|---|---|---|
| `/e/:establishmentId/book?client=&date=&staff=` | NGW-20 a NGW-23 | `client` (ficha viva do salão, a que a pessoa vê), `date` (`YYYY-MM-DD` no calendário do salão; ruim abre hoje), `staff` (ativa, e a própria quando é profissional); inválido mostra o estado com saída para a agenda |
| `/e/:establishmentId/clients?q=` | NGW-24 | `q` vira a busca |
| `/e/:establishmentId/clients/:clientId` | NGW-25 | juntada leva à nova; apagada, de outro salão ou inexistente: "Não encontramos esta cliente" com saída para a lista |
| `/e/:establishmentId/appointments/:appointmentId/reschedule` | NGW-26 sobre a agenda | já começou, fechado ou cancelado: estado com a situação e saída para o detalhe |

Toda rota tem saída sem tela embaixo (a agenda, ou a lista de clientes), como a NGW-05.

### Telas novas e mudadas

| Código | Nome | Para quê | Estados obrigatórios | Prancha antes do código |
|---|---|---|---|---|
| **NGW-20** | Marcar: cliente | buscar a cliente entre as fichas do salão (nome ou celular) ou "Cliente nova" com nome e celular (com "outro país") | buscando (esqueleto), sem resultado com "Cliente nova", sem internet, erro no campo, celular já existente ("Já existe uma ficha com este celular: Dona Cida" com "Usar esta ficha"), enviando (travado) | **sim** |
| **NGW-21** | Marcar: serviços e profissional | até 5 serviços, opção e adicionais; a profissional de cada um ou "Sem preferência" (dona e gerência); a profissional só se vê | carregando, salão sem serviço no ar, profissional desativada, erro | **sim** |
| **NGW-22** | Marcar: dia e horário | calendário e horários livres como no app; **"Encaixe"**: campo de hora livre, aviso "Fora da jornada da Juliana. Marcar mesmo assim?" e o que atrapalha | carregando, dia sem horário com "Encaixe" ao lado, horário indisponível com os 3 mais próximos, conflito do encaixe (lista do que atrapalha, de outro salão só "Ocupado"), início no passado, hora que não existe, sem internet | **sim** |
| **NGW-23** | Marcar: revisão | cliente ("sem app" quando for), serviços, profissionais, início e fim no fuso do salão ("horário de Brasília"), "Encaixe" e "Fora da jornada" quando houver, recado interno (300, "Só a equipe vê"), "Marcar" | enviando (travado, voltar desligado), recusas do FR-032 com o motivo, sucesso: fecha e abre o horário na agenda | **sim** |
| **NGW-24** | Clientes | lista com nome, celular, "Tem o app" ou "Sem app", última visita; busca; selo "Pode ser a mesma cliente" (dona e gerência) | esqueleto, vazio ("Marcar para uma cliente"), busca sem resultado, sem internet com "Tentar de novo", fim da lista | **sim** |
| **NGW-25** | Ficha da cliente | dados, WhatsApp do salão, "Tem o app" ou "Sem app", desde quando, números, histórico paginado, observação (500, aviso "A cliente pode pedir uma cópia do que você escrever aqui. Não escreva dado de saúde: a ficha de saúde não é aqui."), "Marcar", "Corrigir nome e celular" (sem conta, dona e gerência), "Juntar" (par sugerido), "Apagar dados da cliente" (dona) | carregando, erro, ficha da profissional (sem os botões que ela não tem), observação salvando, `note_changed` (versão nova ao lado do texto dela), conta excluída ("Cliente que excluiu a conta", sem contato), juntada (vai para a nova) | **sim** |
| **NGW-26** | Remarcar | trocar o dia, a hora e a profissional de cada serviço; os serviços aparecem fixos ("Para trocar o serviço, cancele e marque de novo"); livres ou encaixe como na NGW-22 | os da NGW-22, mais "Este horário já começou" e "Este horário foi cancelado" | **sim** |
| **NGW-27** | Diálogos da ficha | "Juntar" ("A Aparecida Souza vai receber no app um pedido para juntar 6 atendimentos e 1 horário marcado. Nada muda até ela aceitar.") e "Apagar dados da cliente" (quantos horários futuros serão cancelados, o que fica sem nome) | enviando, erro, "aguardando a cliente", "a cliente não aceitou" com a data do próximo pedido | **sim** |
| NGW-03 (mudada) | Agenda | botão "Marcar"; no cartão do horário, "sem app" e as marcas "Pelo salão" e "Encaixe"; a legenda ganha as duas | os da 005 | ajuste pequeno, sem bloquear (vai junto da NGW-23) |
| NGW-04 (mudada) | Detalhe do horário | "Remarcar"; o nome da cliente leva à ficha; origem, quem marcou, recado interno; link de WhatsApp também para quem não tem o app | os da 005 | ajuste pequeno, sem bloquear |

Larguras: 1280 × 800 e 390 × 844 (o Negócios no navegador do celular), como as NGW-01 a 05.

### Features

| Feature | Camadas |
|---|---|
| `features/clients/` (nova) | `domain`: `SalonClient`, `SalonClientRecord`, `ClientStats`, `ClientNote`, `MergeState`, `ClientsRepository`; use cases `CreateOrFindClient` (devolve a ficha existente) e `SaveClientNote` (conflito); `data`: `SupabaseClientsRepository`, `ClientsService`, DTOs freezed, mappers lidos das respostas de exemplo; `ui`: `ClientsViewModel`, `ClientRecordViewModel`, `ClientNoteViewModel`, `EditClientViewModel`, `MergeViewModel`, `EraseClientViewModel` |
| `features/salon_booking/` (nova) | `domain`: `BookingDraft`, `FitInRequest`, `RescheduleDraft`, `SalonBookingRepository`; use case `SubmitSalonBooking` (livre ou encaixe; pede a confirmação de fora da jornada e reenvia); `data`: `SupabaseSalonBookingRepository` (as funções da 005 para os livres e as novas para gravar), leitura do catálogo do salão ([R17](../research.md#r17-negócios-duas-features-novas-sem-pacote-compartilhado)); `ui`: `SalonBookingViewModel` (passos), `FitInViewModel`, `SalonRescheduleViewModel` |
| `features/agenda/` (mudada) | `SalonAppointment` ganha `clientId`, `source`, `fitIn`, `bookedByName`, `staffNote`, `canReschedule`, `canOpenRecord`; `AgendaEntry` ganha `hasApp`, `source`, `fitIn` |

Estados de cada ViewModel: `initial`, `loading`, `success`, `empty`, `failure` (selados,
freezed); os de ação têm `submitting`, `done` e `failure` com o que foi digitado preservado
(regra 13). Os códigos de recusa novos entram em `horelia_core` (`AppFailure`) e em
`failure_messages.dart` do Negócios.

### Textos (ARB pt-BR do Negócios, rascunho)

| Chave | Texto |
|---|---|
| `navClients` | Clientes |
| `bookAction` | Marcar |
| `bookNewClient` | Cliente nova |
| `bookPhoneExists` | Já existe uma ficha com este celular: {name} |
| `bookUseExisting` | Usar esta ficha |
| `bookFitIn` | Encaixe |
| `bookFitInHint` | Escolha qualquer hora livre. As regras do app não valem para o encaixe. |
| `bookOutsideHours` | Fora da jornada de {names}. Marcar mesmo assim? |
| `bookClosedDay` | O salão não abre neste dia. Marcar mesmo assim? |
| `bookConflict` | Este horário cruza com: |
| `bookBusyElsewhere` | Ocupado |
| `bookStartInPast` | Este horário já passou. |
| `bookInvalidLocalTime` | Este horário não existe por causa do horário de verão. |
| `bookClientOverlap` | {name} já tem um horário neste salão às {time}. |
| `bookStaffNote` | Recado para a equipe |
| `bookStaffNoteHint` | Só a equipe vê. Não vai para a cliente. |
| `bookTimezone` | horário de Brasília |
| `clientHasApp` / `clientNoApp` | Tem o app / Sem app |
| `clientPossibleDuplicate` | Pode ser a mesma cliente |
| `clientNoteNotice` | A cliente pode pedir uma cópia do que você escrever aqui. Não escreva dado de saúde: a ficha de saúde não é aqui. |
| `clientNoteChanged` | {name} mudou esta observação enquanto você escrevia. |
| `clientMergeAction` | Juntar |
| `clientMergeConfirm` | {name} vai receber no app um pedido para juntar {visits} e {upcoming}. Nada muda até ela aceitar. |
| `clientMergePending` | Aguardando a cliente até {date} |
| `clientMergeDeclined` | A cliente não aceitou. Você pode pedir de novo a partir de {date}. |
| `clientErase` | Apagar dados da cliente |
| `clientEraseConfirm` | O nome, o celular e a observação serão apagados. {upcoming} Os atendimentos feitos continuam nos números do salão, sem nome. |
| `clientAccountClosed` | Cliente que excluiu a conta |
| `rescheduleServicesFixed` | Para trocar o serviço, cancele e marque de novo. |
| `agendaBySalon` / `agendaFitIn` | Pelo salão / Encaixe |

Os textos dos avisos para a cliente estão em [avisos.md](avisos.md); os textos finais dependem
das pranchas e da aprovação do dono.

## App da cliente

| Código | O que muda | Prancha |
|---|---|---|
| CLI-40 Agendamentos | etiqueta discreta "Marcado pelo salão" no cartão (Próximos e Anteriores), com o componente `HTag` | ajuste pequeno, sem bloquear |
| CLI-41 Detalhe do agendamento | a mesma etiqueta; o resto igual (cancelar, remarcar, lembrete, calendário, WhatsApp discreto) | ajuste pequeno, sem bloquear |
| CLI-51 Notificações | os três tipos novos, com ícone e destino (o horário, ou a CLI-47) | ajuste pequeno, sem bloquear |
| CLI-62 Preferências | a descrição de "Confirmações e lembretes" passa a citar "horários marcados ou mudados pelo salão" | ajuste de texto |
| **CLI-47 Juntar histórico** (nova) | o pedido: nome do salão, "6 atendimentos e 1 horário marcado", o prazo, "Aceitar" e "Agora não"; explica que depois do aceite os horários aparecem em Agendamentos e o salão continua com a observação dele | **sim** (folha no padrão do DS-06) |

Estados da CLI-47: carregando, pendente, enviando (travado), aceito ("Pronto. O seu histórico do
Studio Bela Flor está em Agendamentos."), recusado, vencido ("Este pedido venceu"), já
respondido em outro aparelho, não encontrado, sem internet. Aberta sem login: convida a entrar e
volta para ela (regra 16). Rota `/merge-requests/:requestId`, também por push e e-mail.

| Feature | Mudança |
|---|---|
| `features/appointments/` | `Appointment.bookedByEstablishment`; mapper; etiqueta |
| `features/notifications/` | três tipos; destino da CLI-47 |
| `features/push/` | destino dos três tipos no toque da notificação |
| `features/salon_merge/` (nova, pequena) | `MergeRequest`, `MergeRequestRepository`, `MergeRequestViewModel`, `MergeRequestView` (CLI-47) |

Textos novos no ARB da cliente: `appointmentBySalon` ("Marcado pelo salão"),
`mergeRequestTitle` ("Juntar o seu histórico"), `mergeRequestBody` ("O {salon} quer juntar o
seu histórico de lá à sua conta: {visits} e {upcoming}."), `mergeRequestDeadline` ("Você decide
até {date}."), `mergeRequestAccept` ("Aceitar"), `mergeRequestDecline` ("Agora não"),
`mergeRequestAccepted`, `mergeRequestExpired`, `mergeRequestAnswered`.

## Medição (PostHog, ADR-0023)

Eventos sem dado pessoal (nunca nome, celular, recado ou observação): `salon_booking_started`
(`entry`: agenda, ficha), `salon_booking_done` (`fit_in`, `new_client`, `duration_ms`, para o
SC-001), `salon_booking_refused` (`code`), `salon_reschedule_done` (`staff_changed`),
`client_record_opened`, `client_note_saved`, `client_merge_requested`; no app da cliente,
`merge_request_answered` (`accepted`).

## Testes do app

| Nível | O que prova |
|---|---|
| unitário | mappers lidos das respostas de exemplo; `SubmitSalonBooking` (confirmação e reenvio); `CreateOrFindClient`; validação do celular com "outro país" |
| ViewModel (`bloc_test`) | todos os estados de cada ViewModel; trocar serviço ou profissional limpa o horário; trocar o dia recarrega; trocar a cliente mantém o resto; falha mantém o que foi digitado |
| widget | NGW-20 a 27 e as mudanças da NGW-03 e 04 em carregando, vazio, erro e sucesso; teclado (ordem de foco, foco visível, pular para o conteúdo), leitor de tela, zoom de 200%, toque de 48; CLI-47 e as etiquetas no app da cliente com fonte 2,0 |
| E2E | E50 a E53 ([quickstart.md](../quickstart.md#5-ponta-a-ponta)) |
