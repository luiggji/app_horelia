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
NSD=features/agenda/domain/salon_date_test.dart.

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
- Trocar: BURACO (provável erro da matriz: nenhuma escolha depende de outra, nota 2)
- Por link: BRV "goes back to the place when opened by a link"
- Parâmetro ruim: WVM grupo "a link that does not fit"; OBL "a day that is gone leads to the calendar instead"
- Convidada: PARCIAL — BRV "sends a guest to sign in over the list", WVM "tells the screen to sign a guest in and keeps the choices"; falta a volta logada com as mesmas escolhas
- Disputa: n/a (nota 1)
- Fuso: OBL "reads $day as the 25th in the zone of the place"; "takes a day with no zone as no day: the booking opens"

## Cancelar (CLI-42)
- Voltar: CV "holds the sheet while it cancels"; "stays while it cancels"
- Toque duplo: BURACO
- Controles: PARCIAL — CV "shows the ring while it cancels and why it failed" só prova "Prefiro remarcar"; chips de motivo e "Manter" não conferidos
- Falha: PARCIAL — CVM "keeps the sheet and says why it failed" falha sem motivo escolhido
- Trocar: n/a (nota 2)
- Por link: CV "the main action keeps the appointment"; "offers a retry, or to keep the appointment, when it fails"
- Parâmetro ruim: CV "one that started cannot be cancelled anymore", "one that is not hers is not found"; OBL "$name of a visit already done opens the visit itself"
- Convidada: PARCIAL — OBL "the sheet of $name invites her to sign in" não confere que a folha voltou
- Disputa: ARV "the place cancelled first: the sheet shows what became of it"; CV "cancelled by the place first opens the appointment"
- Fuso: CVM "warns when the notice the place asks for is over"

## Remarcar (CLI-43)
- Voltar: RV "holds the screen while it moves"
- Toque duplo: BURACO
- Controles: BURACO
- Falha: RVM "keeps the choices and says why it failed"
- Trocar: RVM "another day forgets the time of the first", "drops the times of a day she already left"
- Por link: RV "back goes to the appointment when there is nothing behind"
- Parâmetro ruim: RV "an appointment that cannot move leads back to the list"; RVM "has nothing to move for a visit that is done or cancelled"
- Convidada: PARCIAL — OBL "$name invites her to sign in, with no useless retry" não confere a tela de destino
- Disputa: RVM "shows what is still free when someone takes the time first"; ARV "a time taken stays on the old one and loads what is free"
- Fuso: RVM "says it is the one time she can move it"

## Presença (CLI-41)
- Voltar: BURACO
- Toque duplo: PARCIAL — AVM "keeps the card marked while she looks at the other tab" só no cartão; no detalhe não há
- Controles: BURACO
- Falha: ADVM "says why confirming failed and lets her try again"
- Trocar: n/a (nota 2)
- Por link: ADV "back goes to the list when there is nothing behind"
- Parâmetro ruim: ADV "an appointment that is gone leads back to the list"; ARV "\"Você vem?\" before the request opens keeps the screen with why", "presence already confirmed is not an error"
- Convidada: OBL "the appointment invites her to sign in and then shows it"
- Disputa: n/a (nota 1)
- Fuso: ADVM "says when the notice to cancel is over"

## Lembrete (CLI-46)
- Voltar: BURACO; Toque duplo: BURACO
- Controles: LV "shows the ring while it saves and why it failed"
- Falha: LVM "keeps the choice and says why saving failed"
- Trocar: n/a (nota 2)
- Por link: PARCIAL — LV "once saved, goes back to the appointment"; falta fechar sem salvar
- Parâmetro ruim: LVM "shows why the appointment could not load", "one that is over or was cancelled has no reminder (rule 15)"
- Convidada: PARCIAL (mesmo limite do OBL)
- Disputa: n/a (nota 1)
- Fuso: PARCIAL — o ReminderViewModel não recebe Clock

## Sair da lista (CLI-40)
- Voltar, Toque duplo, Controles: BURACO
- Falha: AVM "answers with the failure and keeps the list"; AV "says when leaving the waitlist did not work"
- Trocar: n/a (nota 2); Por link e Parâmetro ruim: n/a (nota 4)
- Convidada: FE "a guest is invited to sign in, and sees hers after it"
- Disputa: n/a (nota 1); Fuso: n/a (nota 5)

## "Quero a vaga" (CLI-51)
- Voltar: BURACO
- Toque duplo: NVM "answers the time and holds a second tap meanwhile"
- Controles: BURACO
- Falha: NVM "without connection it says why"; NV "a time that did not load says so"
- Trocar: n/a (nota 2)
- Por link: NV "back goes to Início when there is nothing under it"; BDR "a day in UTC opens the calendar on it"
- Parâmetro ruim: NVM "a time $name says it is no longer hers"; BDR "\"$day\" opens the booking with no day"; BVR "a day the agenda says is closed opens with no day"
- Convidada: PARCIAL — NV "a guest is invited to sign in"; falta a volta logada
- Disputa: NVM "a time $name says it is no longer hers" (vencida) + disputa de BVM
- Fuso: NV "\"Quero a vaga\" opens the booking on the day of the time"

## Entrar no Negócios (NEG-01)
- Voltar: BURACO
- Toque duplo: NAVM "sends the code once, even with a double tap"; "ignores anything but six digits, checks once and succeeds"
- Controles e Falha: NAV "on a phone only the form; sending locks the field"
- Trocar: n/a (nota 2)
- Por link: NR "the code without the e-mail goes back to the e-mail"
- Parâmetro ruim: n/a (nota 6); o `from` tem NR "only paths of the app are followed back"
- Convidada: n/a (nota 7); Disputa: n/a (nota 1); Fuso: n/a (nota 5)

## Escolher o salão e aceitar convite (NEG-02)
- Voltar: BURACO
- Toque duplo: NAVM "accepting locks the list, then opens the salon joined"
- Controles: PARCIAL — só o estado `accepting` no ViewModel; nenhum teste de tela
- Falha: NAVM "a failure to accept keeps the list with the reason"
- Trocar: n/a (nota 2)
- Por link: NAV "accepting the invitation opens the salon joined"
- Parâmetro ruim: NAVM "a failure to accept keeps the list with the reason"; NGV "not found"; convite vencido sem teste
- Sem sessão: NR "without a session every route goes to the sign-in and back"; "with a session the sign-in goes to where she was going"
- Disputa: n/a (nota 1); Fuso: n/a (nota 5)

## Ver a agenda (NEG-03)
- Voltar, Toque duplo, Controles: n/a (nota 9)
- Falha: NGVM "retry after a failure opens again"; NGV "no connection with the agenda open keeps it, with the actions off"
- Trocar: NGVM "changing the professional, the view or the day fetches again (rule 14)", "an answer for a choice already left is dropped"
- Por link e Parâmetro ruim: NR "signed in, the salons; a bad date opens today"; NGVM "a link to a colleague, refused, opens her own instead", "no permission, not found and a failure to open"
- Sem sessão: NR "without a session the agenda link opens the sign-in"
- Disputa: n/a (nota 1)
- Fuso: NGVM "opens today in the salon zone, with the skeleton first"; NSD "the day of an instant is the salon day, not the UTC one"

## Bloquear e liberar (NEG-03)
- Voltar: BURACO; Controles: BURACO
- Toque duplo: NACT "sends the wall times of the salon in UTC, once"; "releases once"
- Falha: NACT "another refusal keeps the form with the reason"; "a failure lets her try again" (o recado não vem preenchido)
- Trocar: NACT "a conflict shows the list and keeps the form; changing it clears it"
- Por link: PARCIAL — NGV "a block over an appointment shows what is in the way, and a free one goes in"; nada fecha a folha sem enviar
- Parâmetro ruim: NACT "without a professional, or with the end before the start, nothing goes"; block_in_past; liberar bloqueio que não existe sem teste
- Sem sessão: só o redirecionamento genérico de NR
- Disputa: NACT "a conflict shows the list…"; NGV "a block refused by a block and a time off says so, without speaking of an appointment"
- Fuso: NACT "sends the wall times of the salon in UTC, once"

## Cancelar pelo salão (NEG-04)
- Voltar: BURACO; Controles: BURACO
- Toque duplo e Falha: NACT "sends once and keeps the reason after a failure (rule 13)"
- Trocar: n/a (nota 2)
- Por link: NGV "cancelling needs the reason and goes to the client"; NR "a detail opened alone closes to the agenda of that day"
- Parâmetro ruim: PARCIAL — NACT "another salon, not found or out of reach is \"não encontrado\""; falta o já cancelado ou concluído
- Sem sessão: genérico (NR)
- Disputa: PARCIAL — NACT "someone else of the salon acting first reloads the detail"; falta a recusa `invalid_appointment_status`
- Fuso: PARCIAL — só NR; o ViewModel não tem Clock

## Concluir e faltou (NEG-04)
- Voltar: BURACO; Controles: BURACO
- Toque duplo: NACT "closes once, then reads the detail again"
- Falha: NACT "a refusal to close stays on the panel with the reason"
- Trocar: n/a (nota 2)
- Por link: NGV "a link to a detail on a phone opens the sheet over the agenda, and closing goes to the agenda of that day"
- Parâmetro ruim: NACT "another salon, not found…" + no_show_too_early
- Sem sessão: genérico (NR)
- Disputa: PARCIAL — só o recarregamento pelo sinal; falta a recusa `invalid_status_transition`
- Fuso: PARCIAL — nenhum teste com Clock ou fuso na ação

## Buracos e parciais (resumo)
- Voltar durante: presença, lembrete, sair da lista, "Quero a vaga", NEG-01, NEG-02, bloquear, cancelar pelo salão, concluir/faltou. Nenhum no Negócios.
- Toque duplo: cancelar, remarcar, lembrete, sair da lista; parcial em presença (detalhe).
- Controles: remarcar, presença, sair da lista, "Quero a vaga", bloquear, cancelar pelo salão, concluir/faltou; parcial em cancelar e NEG-02.
- Falha: cancelar não prova que o motivo continua.
- Trocar: entrar na lista (provável erro da matriz; nota 2).
- Por link: parcial em lembrete e bloquear.
- Parâmetro ruim: parcial em cancelar pelo salão; convite vencido e liberar bloqueio inexistente sem teste.
- Convidada: parcial em entrar na lista e "Quero a vaga" (sem a volta logada); em cancelar, remarcar e lembrete o OBL não confere a tela de destino.
- Disputa: parcial em cancelar pelo salão e concluir/faltou (falta a recusa por outra pessoa ter agido antes).
- Fuso: parcial em lembrete, cancelar pelo salão e concluir/faltou; quase nenhum caso de fronteira de meia-noite nos ViewModels (só NSD).
