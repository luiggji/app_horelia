# Contrato: Horélia Negócios (telas, features, rotas, estados e textos)

**Plano**: [../plan.md](../plan.md) · **Decisões**: [../research.md](../research.md#r13-organização-do-negócios)

Tudo no `apps/negocios` (web, no computador e no navegador do celular; ADR-0013), no padrão
MVVM do ADR-0024: View → ViewModel (`Cubit`, estado selado `freezed`) → repositório
(`Result<T>`, `guardSupabase`) → service do Supabase. Textos só no ARB pt-BR, tokens só do
`horelia_ui`, toque de 48 × 48, regras 13 a 17 em toda ação.

**O app da cliente não muda.** O que a cliente vê depois de cada mudança já sai das leituras
públicas da spec 004 (próxima abertura, até 60 s; link de serviço pausado ou profissional
desativada com o estado da 004, FR-062). A spec só confere isso nos testes de ponta a ponta.

## 1. Telas novas e mudadas

Os códigos continuam depois da NGW-05 (spec 007). Todas precisam de prancha aprovada pelo
dono antes do código (FR-054), no padrão das NGW-01 a NGW-05, nas larguras de computador e de
celular.

| Código | Tela | Para quê | Estados que a prancha mostra | Prancha antes do código |
|---|---|---|---|---|
| **NGW-06** | Casca do salão (menu) | o menu com o grupo "Salão" (Serviços, Equipe, Horários, Folgas, Regras, Identidade e fotos) ao lado de Agenda e Avaliações; o aviso de salão suspenso ("Seu salão está suspenso. As mudanças aparecem quando ele voltar") e encerrado ("Salão encerrado: só consulta"); o selo "Só consulta" para gerência e profissional | computador e celular; suspenso; encerrado; só consulta; menu com contador ("Para decidir", se P1-B) | **sim** (muda NGW-03 e NGW-05) |
| **NGW-07** | Serviços | lista por categoria na ordem da cliente; situação (ativo, pausado, tirado do ar com motivo); avisos "Ninguém faz este serviço: a cliente não vê" e "Sem horário para agendar"; mudar ordem (arrastar, e "Mover para cima" e "Mover para baixo" pelo teclado e leitor); pausar, reativar | carregando (esqueleto), vazio ("Seu salão ainda não tem serviços" + "Criar serviço"), erro, sem internet, só consulta, tirado do ar | **sim** |
| **NGW-08** | Serviço (criar e editar) | nicho, tipo, nome, modo de preço (fixo, a partir de, sob avaliação), preço, duração, opções, adicionais, descrição, "Antes de vir", foto, intervalo de limpeza, ciclo de manutenção, quem faz; pausar e excluir com a prévia | carregando, erro por campo, salvando (trava, regra 13), recusa (nome repetido, termo vetado), confirmando (prévia), serviço excluído por link, tirado do ar (motivo, sem reativar) | **sim** |
| **NGW-09** | Equipe | equipe na ordem, foto ou iniciais, situação, "sem acesso", "3 de 3 ativas no plano Flor"; adicionar, "Eu também atendo", desativar, reativar, ordenar | carregando, vazio ("Ninguém na equipe ainda"), erro, limite do plano (aviso com o plano seguinte e o contato da Horélia), "4 de 3" depois de plano menor, só consulta | **sim** |
| **NGW-10** | Profissional | perfil público (foto, especialidade curta e longa, apresentação), serviços que faz, jornada da semana ("Igual ao horário do salão"), portfólio; desativar e reativar com a prévia; "Apagar dados pessoais" (só desativada) | carregando, erro, salvando, confirmando desativação (prévia com horários, folgas e bloqueios que somem, serviços sem ninguém), confirmando apagar ("não dá para desfazer"), dados apagados ("Dados apagados em 12/01/2026"), desativada por link, de outro salão por link, visão da própria profissional (só perfil e folgas) | **sim** |
| **NGW-11** | Horários do salão | semana com faixas por dia e dia fechado, sempre com "horário de Brasília" (ou o fuso do salão) escrito; fechamentos (recesso, feriado municipal); feriados nacionais com "abrir neste dia"; a prévia do ajuste das jornadas (escolha 3B) | carregando, erro por faixa (invertida, sobreposta, depois da meia-noite), salvando, confirmando ajuste ("A jornada de Ana e de Paula passa a terminar às 14h no sábado; 5 horários marcados ficam fora da jornada e continuam valendo"), recusa de fechamento sobre horário marcado (lista), só consulta | **sim** |
| **NGW-12** | Folgas e ausências | folgas futuras e em curso por profissional; lançar (tipo, dia inteiro ou horas, motivo interno); cancelar (a que já começou encerra só o resto) | carregando, vazio ("Nenhuma folga marcada"), erro, salvando, recusa por horário marcado (lista, com saída para a agenda), profissional desativada ("Esta profissional está desativada"), visão da própria profissional | **sim** |
| **NGW-13** | Regras de agendamento | as sete regras, cada uma com a frase do que faz para a cliente, o padrão da Horélia e "Voltar ao padrão"; o aviso "Vale para os agendamentos novos" antes de salvar | carregando, erro por regra (limite escrito: "de 1 a 365 dias"), salvando, confirmando, só consulta | sim (tela simples; pode vir junto da NGW-11) |
| **NGW-14** | Identidade e perfil público | logo, capa, cor (com o código escrito e o tom sugerido), frase com contador de 80, iniciais, descrição, Instagram, comodidades, formas de pagamento; prévia do topo do perfil e do cartão como a cliente vê (DS-02: a cor só em detalhes) | carregando, erro por campo, cor sem leitura (tom sugerido), salvando, enviando foto (progresso, "Tentar de novo"), sem logo ou capa (iniciais), só consulta | **sim** |
| **NGW-15** | Fotos | galeria (até 12), foto de cada serviço, foto e portfólio de cada profissional (até 30, com título, rótulo e serviço); descrição para leitor de tela; ordenar; apagar; a declaração "Tenho autorização de quem aparece nesta foto" | carregando, vazio por tipo, enviando, recusa (formato, tamanho, limite, sem declaração), tirada do ar (marcada com o motivo; a cliente não vê) | **sim** |
| **NGW-16** | Folha "O que muda" (prévia) | o padrão único de confirmação com o que a mudança atinge, usado por NGW-08, 10, 11 e 12: números, a lista dos horários (dia, hora, cliente, profissional, serviço; "e mais 12" com saída para a agenda), o que deixa de valer, jornadas antes e depois; "Confirmar" ou, quando vai ser recusado, "Entendi"; depois de confirmar, os horários atingidos com "Cancelar com aviso" em cada um | carregando a prévia, erro da prévia, nada atingido (confirma direto, sem folha), lista longa, recusa com lista nova ("Um horário acabou de ser marcado"), confirmando (trava) | **sim** (componente comum) |
| **NGW-17** | Horários para decidir | só se o dono escolher P1-B: os horários futuros marcados com "fora da jornada", "profissional desativada", "serviço indisponível" ou "não faz mais este serviço", com "Cancelar com aviso" e "Manter" (some da lista) | carregando, vazio ("Nada para decidir"), erro, cancelando | sim, se P1-B |
| NGW-03 e NGW-04 (mudadas) | Agenda e detalhe do horário | o texto da marca nova `staff_service_removed` ("Não faz mais este serviço") ao lado das que existem; nada mais | n/a (só texto) | não (ajuste levado à prancha existente) |

## 2. Features, repositórios e ViewModels

| Feature | Repositório (domain) | Service (data) | ViewModels |
|---|---|---|---|
| `services` | `SalonServicesRepository`: `load`, `loadService`, `save`, `setStatus`, `reorder`, `reorderCategories`, `setStaff` | `SupabaseSalonServicesService` | `ServicesViewModel` (NGW-07), `ServiceFormViewModel` (NGW-08) |
| `team` | `SalonTeamRepository`: `load`, `loadMember`, `save`, `updateProfile`, `setActive`, `setServices`, `reorder`, `addMe`, `eraseData` | `SupabaseSalonTeamService` | `TeamViewModel` (NGW-09), `StaffMemberViewModel` (NGW-10) |
| `schedule` | `SalonScheduleRepository`: `load`, `saveBusinessHours(trim)`, `saveWorkSchedule`, `addClosure`, `removeClosure`, `setHolidayOpening`, `createTimeOff`, `cancelTimeOff` | `SupabaseSalonScheduleService` | `BusinessHoursViewModel` (NGW-11), `TimeOffViewModel` (NGW-12) |
| `booking_rules` | `BookingRulesRepository`: `load`, `save` | `SupabaseBookingRulesService` | `BookingRulesViewModel` (NGW-13) |
| `identity` | `SalonIdentityRepository`: `load`, `save`, `suggestColor`; `CatalogPhotosRepository`: `add`, `update`, `delete`, `reorder` | `SupabaseSalonIdentityService`, `CatalogPhotoUploader` (`image_picker` + `image`, R11) | `IdentityViewModel` (NGW-14), `PhotosViewModel` (NGW-15) |
| `salon_changes` | `ChangePreviewRepository`: `preview(change)` | `SupabaseChangePreviewService` | `ChangePreviewViewModel` (NGW-16), `ToDecideViewModel` (NGW-17, se P1-B) |

Peças em `lib/app/`: `SalonShell` (NGW-06, recebe `can_edit` e a situação do salão das
leituras), `UnsavedChangesGuard` (R14), o item de menu e as rotas. Os cancelamentos da folha
usam o `AgendaRepository` que já existe (`cancel_appointment_by_establishment`).

Entidades (domain, Dart puro): `SalonService`, `ServiceCategory`, `ServiceDraft`,
`StaffMember`, `PlanUsage`, `WeekHours`, `HourRange`, `Closure`, `HolidayOpening`, `TimeOff`,
`BookingRules`, `SalonIdentity`, `CatalogPhoto`, `ChangePreview`, `AffectedAppointment`,
`ScheduleChange`. `Money` para preço, `Duration` para duração; datas pelo `ZonedDateTime` e
pelo `EstablishmentTimeZone` do `horelia_core`; as horas do salão ("08:00", sem data) ganham um
tipo pequeno `WallClockTime` no `horelia_core` (Dart puro, com teste), porque nenhum dos dois
tipos que existem representa hora sem dia.

Use cases, só onde há regra que junta repositórios (ADR-0024, regra 2):
`SaveServiceWithStaff` (serviço e quem faz, em ordem, com a prévia quando muda preço ou
duração), `DeactivateStaffMember` (prévia → confirmar → cancelar os escolhidos),
`EraseStaffMemberData` (apagar → apagar os arquivos devolvidos; falha no Storage não desfaz,
só registra no Sentry sem caminho de arquivo), `UploadCatalogPhoto` (escolher → reduzir →
subir as duas versões → `add_photo`; falha em qualquer passo apaga o que subiu).

## 3. Estados (todo ViewModel)

`initial`, `loading`, `success`, `empty`, `failure` (com `offline` separado de erro, FR-050),
mais, nas telas com ação: `saving` (trava), `confirming` (prévia aberta), `refused(code)`
(recusa traduzida, com o formulário intacto). Recusa nunca vira "não existe"; sem internet
nunca vira "não existe".

## 4. Rotas (tipadas, `go_router_builder`)

| Rota | Tela | Parâmetro conferido |
|---|---|---|
| `/e/:establishmentId/services` | NGW-07 | vínculo no salão |
| `/e/:establishmentId/services/new` | NGW-08 | `can_edit` (senão volta à lista com "Só a dona muda os serviços") |
| `/e/:establishmentId/services/:serviceId` | NGW-08 | serviço do salão, não excluído |
| `/e/:establishmentId/team` | NGW-09 | vínculo |
| `/e/:establishmentId/team/new` | NGW-10 (novo) | `can_edit` |
| `/e/:establishmentId/team/:staffMemberId` | NGW-10 | cadastro do salão |
| `/e/:establishmentId/hours` | NGW-11 | vínculo |
| `/e/:establishmentId/time-off` | NGW-12 (`?staff=<id>` opcional) | profissional do salão; a própria para a profissional |
| `/e/:establishmentId/rules` | NGW-13 | vínculo |
| `/e/:establishmentId/identity` | NGW-14 | vínculo |
| `/e/:establishmentId/photos` | NGW-15 (`?kind=gallery\|portfolio&staff=<id>`) | tipo e cadastro conferidos |
| `/e/:establishmentId/to-decide` | NGW-17 (se P1-B) | vínculo, dona ou gerência |

Toda rota abre sozinha pelo endereço, tem saída para a lista ou para a agenda (`canPop` ou a
rota de origem), recarrega ao trocar de salão e, com sessão vencida, passa pela entrada e
volta para a mesma rota (regras 15 e 16). Estas rotas são o que a lista de primeiros passos
da spec 010 abre.

## 5. Textos principais (ARB pt-BR, tom da marca)

| Chave | Texto |
|---|---|
| `servicesNoStaffWarning` | Ninguém faz este serviço: a cliente não vê |
| `servicesNoScheduleWarning` | Sem horário para agendar |
| `servicePriceChangePreview` | {count, plural, one{1 horário já marcado continua com o preço de quando foi marcado} other{{count} horários já marcados continuam com o preço de quando foram marcados}} |
| `servicePausePreviewTitle` | Estes horários continuam valendo |
| `staffLimitReached` | Seu plano {plan} permite {max} profissionais ativas. Para ativar mais uma, o plano {next} permite {nextMax}. Fale com a Horélia para mudar de plano. |
| `staffPlanUsage` | {active} de {max} ativas no plano {plan} |
| `staffDeactivatePreview` | Os horários marcados continuam valendo e ficam marcados na agenda para você decidir. As folgas e os bloqueios futuros deixam de valer e não voltam se ela for reativada. |
| `staffNobodyElse` | Ninguém mais faz {service}: a cliente deixa de ver este serviço |
| `staffEraseConfirm` | Apagar a foto, as especialidades, a apresentação e o portfólio de {name}? Isso não dá para desfazer. O nome continua só nos horários passados. |
| `staffInactiveRefusal` | Esta profissional está desativada |
| `hoursTimeZone` | Horários no {zoneName} |
| `hoursTrimPreview` | A jornada de {names} passa a terminar às {time} no {weekday} |
| `hoursOutsidePreview` | {count, plural, one{1 horário marcado fica fora da jornada e continua valendo} other{{count} horários marcados ficam fora da jornada e continuam valendo}} |
| `scheduleMustFit` | A jornada precisa caber no horário do salão: no {weekday} o salão fecha às {time} |
| `agendaConflictRefusal` | Há horários marcados nesse período. Remarque ou cancele antes. |
| `agendaConflictChanged` | Um horário acabou de ser marcado. Confira a lista de novo. |
| `rulesNewOnly` | Vale para os agendamentos novos. Os já marcados seguem a regra de quando foram marcados. |
| `rulesRange` | De {min} a {max} {unit} |
| `identityColorSuggested` | Esta cor não dá leitura. Sugerimos {hex}, um tom mais escuro. |
| `photoAuthorization` | Tenho autorização de quem aparece nesta foto |
| `photoTakenDown` | Tirada do ar pela Horélia: {reason} |
| `salonSuspendedBanner` | Seu salão está suspenso. As mudanças aparecem quando ele voltar. |
| `salonClosedBanner` | Salão encerrado: só consulta |
| `readOnlyBadge` | Só consulta |
| `unsavedChanges` | Você tem mudanças não salvas. Sair mesmo assim? |

## 6. Medição (ADR-0023)

Eventos no PostHog, sem nome, preço, texto nem id de cliente: `catalog_service_saved`
(`action`: `created` ou `updated`), `catalog_service_status_changed` (`status`: `active`,
`paused` ou `deleted`), `team_member_saved`,
`team_member_active_changed`, `team_member_data_erased`, `schedule_hours_saved`
(`trimmed: bool`, número de jornadas), `time_off_saved`, `booking_rules_saved` (nomes das
regras mudadas), `identity_saved`, `photo_added` (`kind`), `change_preview_shown` (`kind`,
`appointments_count`, `blocking`), `change_preview_confirmed` (`kind`). Servem ao SC-001 e
ao SC-002 no beta.

## 7. Testes do app

| Nível | O que prova |
|---|---|
| unitário | mappers com as respostas de exemplo; validações que só antecipam a recusa (faixa invertida, contador da frase); texto da prévia por `kind`; `WallClockTime` e `ZonedDateTime` no fuso do salão com o fuso do navegador trocado |
| ViewModel (`bloc_test`) | cada ViewModel em todos os estados; trava e toque duplo (regra 13); trocar nicho limpa o tipo, trocar profissional recarrega a jornada (regra 14); `agenda_conflict` na confirmação refaz a prévia (regra 17); sessão vencida |
| widget | cada tela em carregando, vazio, erro, sem internet, sucesso, só consulta, suspenso; fonte 2,0; leitor de tela (rótulos, ordem); "Mover para cima" pelo teclado; zoom de 200% (largura de 640 px); a cor sempre com o código |
| E2E no Chrome | E50 a E53 ([../quickstart.md](../quickstart.md#5-ponta-a-ponta-no-chrome)) |
