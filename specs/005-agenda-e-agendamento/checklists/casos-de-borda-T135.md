# T135: tabela 4.5 do plano da 005 contra os testes (frente docs-005, 30/11/2026)

Só leitura, ramo `claude/docs-005-docs-generator-e40e41`. Conferido abrindo os testes; duas
amostras rechecadas à mão (cancelar não tem toque duplo; nenhum teste do Negócios prova o
voltar durante a ação).

Siglas. Cliente, em `apps/cliente/test/`: BV=features/booking/ui/views/booking_view_test.dart;
BVM=features/booking/ui/view_models/booking_view_model_test.dart;
BVR=features/booking/ui/view_models/booking_view_model_refusals_test.dart;
BRV=features/booking/ui/views/booking_result_views_test.dart;
WV=features/booking/ui/views/waitlist_view_test.dart;
WVM=features/booking/ui/view_models/waitlist_view_model_test.dart;
CV/CVM=features/appointments/ui/{views/cancel_view_test,view_models/cancel_view_model_test}.dart;
RV/RVM=features/appointments/ui/{views/reschedule_view_test,view_models/reschedule_view_model_test}.dart;
ADV/ADVM=features/appointments/ui/{views,view_models}/appointment_detail_view{,_model}_test.dart;
AV/AVM=features/appointments/ui/{views,view_models}/appointments_view{,_model}_test.dart;
LV/LVM=features/appointments/ui/{views,view_models}/reminder_view{,_model}_test.dart;
ARV=features/appointments/ui/view_models/agenda_refusals_view_models_test.dart;
NV/NVM=features/notifications/ui/{views,view_models}/notifications_view{,_model}_test.dart;
OBL=app/opened_by_link_test.dart; FD/FE=app/flow_d_test.dart e app/flow_e_test.dart;
BDR=app/router/booking_day_route_test.dart.
Negócios, em `apps/negocios/test/`: NR=app/router_test.dart;
NAV/NAVM=features/access/ui/{views/access_views_test,view_models/access_view_models_test}.dart;
NGV/NGVM=features/agenda/ui/{views/agenda_view_test,view_models/agenda_view_model_test}.dart;
NACT=features/agenda/ui/view_models/agenda_actions_view_models_test.dart;
NSD=features/agenda/domain/salon_date_test.dart;
NHOLD=features/agenda/ui/views/agenda_actions_hold_test.dart (T142; cada teste roda no celular,
com a folha arrastada para baixo também, e na tela larga).

T142 (01/12/2026, ramo `test/005-t142-edge-cases`) fechou os buracos abaixo; cada linha cita o
teste novo. "(corrigido)" marca onde o teste achou um defeito de verdade e o código mudou.

## Marcar (CLI-33)
- Voltar: BV "holds the screen and the choices while it books"; BVM "holds back, "Trocar" and the note while the booking is on its way"
- Toque duplo: BVM "books once when Confirmar is tapped twice"
- Controles: BV "holds the screen and the choices while it books"
- Falha: BVM "shows why booking did not work"; BVR "a note too long keeps the text and clears when she writes again"
- Trocar: BVM "drops the day and the time of someone else and loads her calendar"; "changes month within what can be booked"
- Por link: BV "closes on back when there is no step before"
- Parâmetro ruim: BV "sends to Descobrir when the place is gone"; BVM "asks for a service when the link brings $codes"; BDR "\"$day\" opens the booking with no day"
- Convidada: FD "a guest signs in at the review and comes back to it"
- Disputa: BVM "shows the closest times when someone took the time first"; FD "a booked time leaves the agenda of the professional, and cancelling gives it back"
- Fuso: BVR "the calendar opens on the day, with its times"; BDR "a day with its offset is read in UTC"

## Entrar na lista (CLI-36)
- Voltar: WV "holds the screen and the choices while she joins"
- Toque duplo: WVM "keeps the choices as they were while it joins and after a failure"
- Controles: WV "holds the screen and the choices while she joins"
- Falha: WVM "shows why joining did not work"
- Trocar: n/a (nota 2): a tela só marca dias e partes do dia, uma independente da outra; serviço e profissional vêm do link e não mudam aqui. A tabela 4.5 do plano ainda diz "sim" nesta célula
- Por link: BRV "goes back to the place when opened by a link"
- Parâmetro ruim: WVM grupo "a link that does not fit"; OBL "a day that is gone leads to the calendar instead"
- Convidada: BRV "sends a guest to sign in over the list", WVM "tells the screen to sign a guest in and keeps the choices"; FD "a guest signs in at the waitlist and comes back to her choices" (volta logada, mesmas escolhas, e entra)
- Disputa: n/a (nota 1)
- Fuso: OBL "reads $day as the 25th in the zone of the place"; "takes a day with no zone as no day: the booking opens"

## Cancelar (CLI-42)
- Voltar: CV "holds the sheet while it cancels"; "stays while it cancels"
- Toque duplo: CVM "cancels once when Cancelar is tapped twice"
- Controles: CV "shows the ring while it cancels and why it failed" ("Prefiro remarcar"); CV "holds the reasons and "Manter" while it cancels" (corrigido: os chips de motivo ficavam ligados)
- Falha: CVM "keeps the sheet and says why it failed"; CVM "holds the reason meanwhile and keeps it after a failure"
- Trocar: n/a (nota 2)
- Por link: CV "the main action keeps the appointment"; "offers a retry, or to keep the appointment, when it fails"
- Parâmetro ruim: CV "one that started cannot be cancelled anymore", "one that is not hers is not found"; OBL "$name of a visit already done opens the visit itself"
- Convidada: OBL "the sheet of $name invites her to sign in"; OBL "$name comes back to itself once she signs in (rule 16)"
- Disputa: ARV "the place cancelled first: the sheet shows what became of it"; CV "cancelled by the place first opens the appointment"
- Fuso: CVM "warns when the notice the place asks for is over"

## Remarcar (CLI-43)
- Voltar: RV "holds the screen while it moves"
- Toque duplo: RVM "moves once when Confirmar is tapped twice"
- Controles: RVM "holds the day, the time and the month until it answers"
- Falha: RVM "keeps the choices and says why it failed"
- Trocar: RVM "another day forgets the time of the first", "drops the times of a day she already left"
- Por link: RV "back goes to the appointment when there is nothing behind"
- Parâmetro ruim: RV "an appointment that cannot move leads back to the list"; RVM "has nothing to move for a visit that is done or cancelled"
- Convidada: OBL "$name invites her to sign in, with no useless retry"; OBL "$name comes back to itself once she signs in (rule 16)"
- Disputa: RVM "shows what is still free when someone takes the time first"; ARV "a time taken stays on the old one and loads what is free"
- Fuso: RVM "says it is the one time she can move it"

## Presença (CLI-41)
- Voltar: ADV "back, the gesture and the top arrow stay" (corrigido: a tela não segurava o voltar)
- Toque duplo: AVM "keeps the card marked while she looks at the other tab" (cartão); ADVM "confirms once when "Confirmar" is tapped twice (rule 13)" (detalhe)
- Controles: ADV "cancel, reschedule and the reminder are off" (corrigido: ficavam ligados)
- Falha: ADVM "says why confirming failed and lets her try again"
- Trocar: n/a (nota 2)
- Por link: ADV "back goes to the list when there is nothing behind"
- Parâmetro ruim: ADV "an appointment that is gone leads back to the list"; ARV "\"Você vem?\" before the request opens keeps the screen with why", "presence already confirmed is not an error"
- Convidada: OBL "the appointment invites her to sign in and then shows it"
- Disputa: n/a (nota 1)
- Fuso: ADVM "says when the notice to cancel is over"

## Lembrete (CLI-46)
- Voltar: LV "holds the sheet while it saves (rule 13)", "dragged down, as the sheet of its route stays while it saves" (corrigido: a folha fechava no voltar e no arrasto)
- Toque duplo: LVM "saves once when Salvar is tapped twice (rule 13)"
- Controles: LV "shows the ring while it saves and why it failed"; LVM "saves once when Salvar is tapped twice (rule 13)"
- Falha: LVM "keeps the choice and says why saving failed"
- Trocar: n/a (nota 2)
- Por link: LV "once saved, goes back to the appointment"; LV "back without saving closes it and saves nothing" (sobre outra tela). Aberta sozinha por link, a folha não tem botão de fechar: a saída é "Salvar", que vale sem mudar nada (pergunta ao dono, abaixo)
- Parâmetro ruim: LVM "shows why the appointment could not load", "one that is over or was cancelled has no reminder (rule 15)"
- Convidada: OBL "the sheet of $name invites her to sign in"; OBL "$name comes back to itself once she signs in (rule 16)"
- Disputa: n/a (nota 1)
- Fuso: LV "says the day and the time in the zone of the place" (23:30 de sexta no salão, já sábado em UTC). Clock: n/a, o ViewModel não decide nada pelo "agora" (vale a situação do agendamento; o banco recusa o resto, regra 17)

## Sair da lista (CLI-40)
- Voltar: AV "back does not leave the screen" (corrigido: não havia estado de "saindo")
- Toque duplo: AVM "holds the list and leaves once on a double tap (rule 13)" (corrigido)
- Controles: AV ""Sair da lista" does not ask again" (corrigido)
- Falha: AVM "answers with the failure and keeps the list"; AV "says when leaving the waitlist did not work"
- Trocar: n/a (nota 2); Por link e Parâmetro ruim: n/a (nota 4)
- Convidada: FE "a guest is invited to sign in, and sees hers after it"
- Disputa: n/a (nota 1); Fuso: n/a (nota 5)

## "Quero a vaga" (CLI-51)
- Voltar: NV "back, the gesture and the top arrow stay" (corrigido)
- Toque duplo: NVM "answers the time and holds a second tap meanwhile"
- Controles: NV ""Quero a vaga" and the other rows are off" (corrigido: as outras linhas abriam outra tela por cima)
- Falha: NVM "without connection it says why"; NV "a time that did not load says so"
- Trocar: n/a (nota 2)
- Por link: NV "back goes to Início when there is nothing under it"; BDR "a day in UTC opens the calendar on it"
- Parâmetro ruim: NVM "a time $name says it is no longer hers"; BDR "\"$day\" opens the booking with no day"; BVR "a day the agenda says is closed opens with no day"
- Convidada: NV "a guest is invited to sign in"; NV "back signed in, the guest gets the list again (rule 16)" (corrigido: a tela ficava no convite ao voltar logada)
- Disputa: NVM "a time $name says it is no longer hers" (vencida) + disputa de BVM
- Fuso: NV "\"Quero a vaga\" opens the booking on the day of the time"

## Entrar no Negócios (NEG-01)
- Voltar: NAV "back waits while the code is on its way (rule 13)"; NAV "back and the arrow wait while the code is checked (rule 13)"
- Toque duplo: NAVM "sends the code once, even with a double tap"; "ignores anything but six digits, checks once and succeeds"
- Controles e Falha: NAV "on a phone only the form; sending locks the field"
- Trocar: n/a (nota 2)
- Por link: NR "the code without the e-mail goes back to the e-mail"
- Parâmetro ruim: n/a (nota 6); o `from` tem NR "only paths of the app are followed back"
- Convidada: n/a (nota 7); Disputa: n/a (nota 1); Fuso: n/a (nota 5)

## Escolher o salão e aceitar convite (NEG-02)
- Voltar: NAV "accepting locks back, the salons, the other invitation and leaving the account (rule 13)" (corrigido: não havia PopScope)
- Toque duplo: NAVM "accepting locks the list, then opens the salon joined"
- Controles: NAV "accepting locks back, the salons, the other invitation and leaving the account (rule 13)" (corrigido: "Sair" ficava ligado)
- Falha: NAVM "a failure to accept keeps the list with the reason"
- Trocar: n/a (nota 2)
- Por link: NAV "accepting the invitation opens the salon joined"
- Parâmetro ruim: NAVM "a failure to accept keeps the list with the reason"; NGV "not found"; convite vencido (T148 e T149): NAV "an invitation refused with $name says so" (tela larga), NAV "on a phone, an expired invitation says so and stays, with "Aceitar" back on (T149)", NAVM "an expired invitation keeps the list with why, and asks again on a new tap"
- Sem sessão: NR "without a session every route goes to the sign-in and back"; "with a session the sign-in goes to where she was going"
- Disputa: n/a (nota 1); Fuso: n/a (nota 5)

## Ver a agenda (NEG-03)
- Voltar, Toque duplo, Controles: n/a (nota 9)
- Falha: NGVM "retry after a failure opens again"; NGV "no connection with the agenda open keeps it, with the actions off"
- Trocar: NGVM "changing the professional, the view or the day fetches again (rule 14)", "an answer for a choice already left is dropped"
- Por link e Parâmetro ruim: NR "signed in, the salons; a bad date opens today"; NGVM "a link to a colleague, refused, opens her own instead", "no permission, not found and a failure to open"
- Sem sessão: NR "without a session the agenda link opens the sign-in"
- Disputa: n/a (nota 1)
- Fuso: NGVM "opens today in the salon zone, with the skeleton first"; NSD "the day of an instant is the salon day, not the UTC one"; NGVM grupo "around midnight of the salon" (T149): "at 23:50 of Friday, Saturday in UTC, today is Friday", "at 00:10 of Saturday "Hoje" goes to Saturday"

## Bloquear e liberar (NEG-03)
- Voltar e Controles: NHOLD "blocking holds back and every field of the form"; "releasing a block holds back and the button" (corrigido: no celular, arrastar a folha a fechava durante o envio); "on a phone, with nothing on its way, dragging the sheet down still closes it"
- Toque duplo: NACT "sends the wall times of the salon in UTC, once"; "releases once"
- Falha: NACT "another refusal keeps the form with the reason"; "a failure lets her try again" (o recado não vem preenchido)
- Trocar: NACT "a conflict shows the list and keeps the form; changing it clears it"
- Por link: a folha não tem link próprio (abre sobre a agenda, que tem). NGV "a block over an appointment shows what is in the way, and a free one goes in"; NHOLD "the block form closes by "Fechar" without sending, and the agenda stays (T149)"
- Parâmetro ruim: NACT "without a professional, or with the end before the start, nothing goes"; block_in_past; liberar bloqueio que não existe (T149, corrigido: o painel ficava aberto com o erro genérico): NACT "a block that no longer exists ends as gone, sent once"; NHOLD "releasing a block that is no longer there closes the panel, reads the agenda again and says so (T149)"
- Sem sessão: só o redirecionamento genérico de NR
- Disputa: NACT "a conflict shows the list…"; NGV "a block refused by a block and a time off says so, without speaking of an appointment"
- Fuso: NACT "sends the wall times of the salon in UTC, once"; NACT "the last hour of the day ends at midnight of the salon, sent in UTC", "the first hour of the day starts at midnight of the salon, sent in UTC"; NGVM "at $time the block form starts on a time still to come and ends at midnight at most" (T149, corrigido: depois das 23:00 a folha abria às 23:00, já passado); NGVM "at $time of Friday the block form opens on Saturday at 09:00" e NHOLD "after 23:45 of the salon the block form opens tomorrow, and says so (T149)" (decisão do dono, 03/12/2026: das 23:46 às 23:59 a folha abre amanhã às 09:00, com "Amanhã")

## Cancelar pelo salão (NEG-04)
- Voltar e Controles: NHOLD "cancelling by the salon holds back, the reason and "Manter"; a refusal because someone acted first keeps the reason" (corrigido: arrasto no celular)
- Toque duplo e Falha: NACT "sends once and keeps the reason after a failure (rule 13)"
- Trocar: n/a (nota 2)
- Por link: NGV "cancelling needs the reason and goes to the client"; NR "a detail opened alone closes to the agenda of that day"
- Parâmetro ruim: NACT "another salon, not found or out of reach is \"não encontrado\""; já cancelado ou concluído (T150): NACT "$status meanwhile: …, with the fresh reading", NHOLD "$status first by someone else: back on the detail, with why; the agenda is read again"; aberto por link (T149): NHOLD "a link to one $status opens it with no action (T149)"
- Sem sessão: genérico (NR)
- Disputa: NACT "someone else of the salon acting first reloads the detail"; NACT "refused because someone of the salon acted first, it keeps the reason and lets her try again (T142)"; NHOLD (o mesmo teste de Voltar)
- Fuso: NR; Clock: n/a, o ViewModel não lê o "agora": os botões vêm das `actions` do servidor e os prazos (cancelar depois do início) são do RPC com `p_now` (regra 17)

## Concluir e faltou (NEG-04)
- Voltar e Controles: NHOLD ""Concluir" holds back and "Voltar"; "invalid_status_transition" because someone acted first stays on the panel with why"; o mesmo para "Marcar falta" com `invalid_appointment_status` (corrigido: arrasto no celular)
- Toque duplo: NACT "closes once, then reads the detail again"
- Falha: NACT "a refusal to close stays on the panel with the reason"
- Trocar: n/a (nota 2)
- Por link: NGV "a link to a detail on a phone opens the sheet over the agenda, and closing goes to the agenda of that day"
- Parâmetro ruim: NACT "another salon, not found…" + no_show_too_early
- Sem sessão: genérico (NR)
- Disputa: NACT "someone of the salon acting first while it closes: the signal waits for the answer, the refusal says why, and the next signal reads the detail again (T142)"; NHOLD (os testes de Voltar). Quem agiu antes devolve `invalid_appointment_status` (cancelou antes); `invalid_status_transition` só vem de resultado nulo ou do gatilho de remarcar; as duas mostram `closeInvalid`
- Fuso: Clock: n/a, o ViewModel não lê o "agora": `no_show_too_early`, `appointment_not_started` e `correction_window_passed` são do RPC com `p_now` (regra 17); a forma de mostrar essas recusas já tem teste (NACT)

## Buracos e parciais (resumo)
Fechados pela T142 (01/12/2026): voltar durante, toque duplo e controles em todas as ações da
lista; a falha de cancelar com o motivo; a convidada que volta logada (lista de espera, "Quero a
vaga", cancelar, remarcar e lembrete); a recusa por outra pessoa do salão; o Clock do lembrete e
do NEG-04 (n/a, com o motivo); a linha "trocar" de entrar na lista (n/a²).

Ficaram fora da T142 e foram fechados pela T149 (03/12/2026, ramo `test/negocios-edge-cases`),
no Negócios: cancelar pelo salão um horário já cancelado ou concluído (T150 e o link novo);
convite vencido; liberar bloqueio que não existe (corrigido); bloquear sem enviar (a folha não
tem link próprio); meia-noite no fuso da agenda e do bloqueio (corrigido). Cada linha acima
cita o teste. No app da cliente, a meia-noite nos outros ViewModels (além do lembrete) fica
com a frente da cliente.

Perguntas ao dono (T142):
- Lembrete aberto sozinho por link: só "Salvar" sai da folha. Basta, ou entra um "Fechar"?
- NEG-04: `invalid_appointment_status` ao cancelar vale para "já começou" e para "outra pessoa
  cancelou antes", e o painel sempre mostra `cancelAlreadyStarted` sem recarregar o detalhe.
  Precisa de texto novo ou de regra. Resolvida pela T150: o detalhe é lido de novo e cada
  situação tem o seu texto (NACT "$status meanwhile: …", NHOLD "$status first by someone else…").
- NEG-02: "Sair" desligado enquanto aceita o convite (leitura da regra 13).
