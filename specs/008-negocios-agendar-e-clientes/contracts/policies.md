# Contrato: RLS, GRANT e o que o pgTAP prova (spec 008)

## Tabelas

| Tabela | RLS | Políticas | GRANT para `authenticated` | `anon` |
|---|---|---|---|---|
| `clients` (mudada) | ligada (005) | `clients_select_managers`, `clients_select_staff` (005), sem mudança | `select` (005), sem mudança; nenhuma escrita | nada |
| `appointments` (mudada) | ligada (005) | as três de `select` da 005, sem mudança | `select` (005); nenhuma escrita | nada |
| `client_notes` (nova) | ligada | nenhuma | nada | nada |
| `client_merge_requests` (nova) | ligada | nenhuma | nada | nada |

As colunas novas de `clients` (`full_name`, `phone_e164`) ficam legíveis por `select` para quem
já lê a linha: dona e gerência do salão e a profissional das clientes dela, que é exatamente a
escolha 4. A observação, que a escolha 4 também abre à profissional, fica fora da leitura direta
(só por função), para não depender da política de `select` e para não vazar pela Data API se a
política mudar. `staff_note` em `appointments` segue a política de `select` da 005: só quem vê o
horário (dona, gerência, profissional do horário) e a própria cliente pela política
`appointments_select_own`. **Atenção**: essa política deixaria a cliente ler `staff_note` pela
Data API; a M2 tira o `select` de `appointments` da cliente nessa coluna com um GRANT por
colunas: `revoke select on public.appointments from authenticated` seguido de
`grant select (<todas as colunas menos staff_note, booked_by e fit_in>) on
public.appointments to authenticated`, e a equipe lê o recado só pelas funções. `fit_in` também
fica de fora porque a marca de encaixe não vai para a cliente (rpc-cliente.md). O pgTAP prova
que `select staff_note`, `booked_by` e `fit_in` falham para qualquer papel da API. Uma coluna
nova em `appointments` só aparece para a API se uma migration der o GRANT dela.

## Funções

Toda função nova: `security definer`, `set search_path = ''`, nomes qualificados, `revoke
execute ... from public, anon` e `grant execute ... to authenticated` explícitos (as `private.*`
sem GRANT para a API). Recriadas com `create or replace` mantêm dono, assinatura e GRANT; o
`000_foundation` confere.

| Função | Quem chama | Confere |
|---|---|---|
| `list_salon_clients`, `get_salon_client` | dona, gerência, profissional | `client_record_access`; profissional só as dela |
| `create_salon_client` | dona, gerência, profissional | papel no salão |
| `update_salon_client`, `request_client_merge` | dona, gerência | papel; ficha sem conta; par sugerido |
| `save_client_note` | dona, gerência, profissional (as dela) | `client_record_access`; `updated_at` esperado |
| `erase_salon_client` | dona | ficha sem conta |
| `book_appointment_by_establishment`, `fit_in_appointment` | dona, gerência, profissional (a própria agenda) | papel; ficha viva do mesmo salão; linhas da profissional |
| `get_salon_reschedule_month`, `get_salon_reschedule_slots`, `reschedule_appointment_by_establishment` | dona, gerência, profissional (horários dela, para ela) | `assert_staff_action` da 005 e as profissionais novas |
| `get_merge_request`, `answer_merge_request` | a conta do pedido | `auth.uid()`; conta não excluída (guarda da 003) |

## O que o pgTAP prova

| Arquivo (numeração do orquestrador: a 008 usa 171 a 179) | Prova |
|---|---|
| `171_clients_without_account` | `clients_kind`, celular único por salão, `appointments_source_shape`, `appointments_match_client`, o congelamento com `is distinct from` (uma coluna nula não muda), a chave do pedido do salão; cada leitura da cliente da 005 e da 007 ignora o agendamento sem conta; a agenda mostra o horário sem conta com nome e WhatsApp da ficha; nenhum aviso de cliente nasce sem conta (o lembrete e o "cancelado pelo salão" não viram aviso do salão); o sinal sem conta não derruba a marcação |
| `172_client_records` | lista, busca com e sem acento e por pedaço do celular, ordem, cursor; a profissional só vê as dela, com o histórico dela; ficha de outro salão e fora do alcance respondem `not_found`; criar com celular existente leva à ficha; celular de conta que nunca marcou no salão responde igual a um celular qualquer (SC-006) |
| `173_client_notes` | gravar, apagar, limite, `note_changed`, quem pode; o texto nunca no `audit_log`; isolamento (FR-034) |
| `174_salon_booking` | marcar por cada papel, horário livre igual ao do app, sem limite por cliente, pedido repetido, recado interno (fora da leitura da cliente e dos avisos), salão suspenso e encerrado, profissional desativada, serviço fora do ar |
| `175_fit_in` | cada linha da tabela do [R6](../research.md#r6-o-que-o-encaixe-pula-e-o-que-nunca-pula); horário de verão (hora que não existe e hora repetida) com o relógio de teste; conflito com atendimento, limpeza, bloqueio, folga e outro salão (este só "ocupado"); `client_overlap` só no mesmo salão |
| `176_salon_reschedule` | trocar dia, hora e profissional; os serviços não mudam; os dois ou nada; volta a confirmado; lembrete refeito; não gasta a remarcação da cliente; profissional só os dela; já começou, fechado e cancelado recusados; um registro no histórico por remarcação (SC-007) |
| `177_salon_notices` | quem recebe o quê ([avisos.md](avisos.md)): marcação e remarcação pelo salão avisam a cliente com conta e nunca o salão; sem conta, nada; silêncio com a exceção do mesmo dia; push e e-mail pelas chaves; textos sem recado, observação ou motivo |
| `178_client_account_effects` | exclusão da conta: observação, recado interno e pedidos apagados, ficha sem nome nem contato, futuros marcados pelo salão cancelados e contados no resumo; cópia dos dados com `salon_records` e a origem, sem ficha sem conta e sem recado interno; apagar dados pela dona (só sem conta, cancela futuros, mantém os feitos sem nome) (SC-008) |
| `179_client_merge` | só o par sugerido; um pedido aberto; 7 dias; 30 dias depois de recusado ou vencido; aceite move agendamentos, junta observações, deixa a ficha antiga apontando para a nova e liga os lembretes; recusa não muda nada; celular que mudou recusa; profissional não pede; exclusão da conta no meio |
| `070_isolation` (ampliado) | ficha, observação, pedido de junção e agendamento de outro salão: nem ler nem mudar, por função e pela Data API |
| `000_foundation` (ampliado) | RLS e GRANT das tabelas novas; `search_path` e GRANT das funções novas; `staff_note` fora do `select` da API |
| `121`, `126`, `128`, `129`, `131`, `158` (ampliados) | conflitos com nome da ficha; agenda e detalhe com as chaves novas e `outside_schedule` em dia fechado; avisos da 005 com origem `establishment`; sinal sem conta; encerramento com horários sem conta; nenhum "Como foi?" sem conta |
