# Contrato: o que a spec 004 entrega à spec 005

A tabela "Interface com a spec 005" da spec, com os nomes confirmados, conferida item por
item com o que o plano da 005 assumiu (`specs/005-agenda-e-agendamento/contracts/entradas-da-004.md`).
A spec 005 lê tudo isto pelas funções do banco dela (nunca a cliente direto) e **não
grava** em nenhuma tabela desta spec, a não ser pelos triggers que ela mesma acrescenta
(abaixo). Nenhuma diferença de forma ficou aberta: onde a 005 assumiu um nome, este plano
usa o mesmo; as poucas diferenças de nome estão na última tabela.

## Dados

| # da 005 | Dado | Onde está | O que a 004 garante |
|---|---|---|---|
| 1, 12 | Salão | `establishments` (spec 001) | `status`, `timezone` (IANA válido), `kind`, `goes_to_client` (coluna nova, Q7) e o endereço completo, também no `home_service`, nunca público |
| 2 | Serviço | `services` | `id`, `establishment_id`, `name`, `status` (`active`, `paused`, `deleted`) com `deleted_at`, `taken_down_at`, `price_mode` (`fixed`, `from`, `on_evaluation`), `price_cents` e `duration_minutes` (nulos quando há opções), `buffer_after_minutes` (0 a 120); a foto ou a imagem do nicho por `private.service_image_path(id)`; agendável = `private.is_bookable_service(id)` (a visibilidade do FR-041) |
| 3 | Opção | `service_variants` | `id`, `service_id`, `name`, `duration_minutes`, `price_cents`; viva com `deleted_at` nulo (nunca apagada de verdade, o agendamento aponta para ela); serviço com opções tem pelo menos duas vivas, e a cliente escolhe exatamente uma |
| 4 | Adicional | `service_addons` | `id`, `service_id`, `name`, `duration_minutes` e `price_cents` (o que acrescenta); vivo com `deleted_at` nulo |
| 5 | Profissional | `staff_members` | `id`, `establishment_id`, `display_name`, `active` (`boolean`), `position` (ordem da equipe), `profile_id` (nulo sem login; no máximo um registro por conta em cada salão e uma conta por registro); foto por `private.staff_photo_path(id)` |
| 6 | Quem faz o quê | `staff_services` | profissional × serviço do mesmo salão, sem preço nem duração próprios (Q3) |
| 7 | Horário do salão | `business_hours` | `establishment_id`, `weekday` (1 a 7, ISO), `starts_at` e `ends_at` (`time`, hora local, `ends_at` até 24:00), sem sobreposição, sem passar da meia-noite |
| 8 | Jornada | `work_schedules` | `staff_member_id`, `weekday`, `starts_at`, `ends_at`, as mesmas regras, sempre dentro do horário do salão |
| 9 | Fechamentos | `establishment_closures` | `starts_on` e `ends_on` (datas locais, inclusivas), vivos com `deleted_at` nulo |
| 10 | Feriados e a escolha do salão | `holidays` (`holiday_date`, `active`) e `establishment_holiday_openings` (o salão abre) | `private.closed_days(establishment_id, from_date, to_date)` devolve os dias fechados já resolvidos (fechamento, ou feriado em que o salão não abre) |
| 11 | Ausências | `staff_time_off` | `id`, `staff_member_id`, `starts_at` e `ends_at` (`timestamptz`, UTC, lançadas no fuso do salão), `kind` (`day_off`, `vacation`, `block`, `other`: folga, férias, bloqueio e outra, os quatro do FR-027), `reason` interno, `deleted_at`; nunca duas vivas se cruzando para a mesma profissional |
| 13 | Leituras públicas | [public-read.md](public-read.md) | `next_free_slot` nulo no resumo do lugar, na profissional pública e na página dela; `free_cancel_hours` e `late_tolerance_minutes` nulos; `p_when` (`any`, `today`, `tomorrow`) aceito e ignorado; o teste `115_public_shape` com as chaves |
| 14 | Ligação da conta | `staff_members.profile_id` | muda só por `link_staff_member`, `unlink_staff_member`, o trigger do aceite do convite (Q5a), a importação com o e-mail da dona (P8) e o trigger da exclusão da conta (C12) |
| 15 | Chave da Q12 | `HORELIA_REAL_DATA` | uma chave só para os dados reais, catálogo **e** agenda, lida na subida do app ([app.md](app.md#chave-dos-dados-reais-e-em-breve-q12-fr-050)) |

O helper de política `private.my_staff_member_ids()` (os registros **ativos** ligados à
conta de quem chama, em salões com vínculo ativo; a profissional desativada perde o que
faz por si, revisão de segurança, achado 9b) nasce na C5 desta spec, com o mesmo nome e o
mesmo sentido que o plano da 005 descreve: a 005 o reaproveita em vez de criar de novo.
`private.agenda_owner_of` fica com a 005.

Helpers internos que a 005 pode chamar das funções dela (todos no `private`, sem
`EXECUTE` para a API): `is_bookable_service(service_id)`,
`staff_does_service(staff_member_id, service_id)`, `visible_staff_ids(establishment_id)`,
`closed_days(establishment_id, from_date, to_date)`, `is_open_at(establishment_id,
instante)`, `service_image_path(service_id)`, `staff_photo_path(staff_member_id)`.

## O que a 005 acrescenta às tabelas e funções da 004

Aceito como a 005 propôs, cada coisa por migration dela, depois da última da 004 (C11, ou
C12 quando já estiver na `main`):

| Onde | O que a 005 acrescenta | O que a 004 deixa pronto |
|---|---|---|
| `staff_time_off` | trigger que mantém o bloco `time_off` na agenda e recusa a ausência por cima de agendamento (Q5 dela, `agenda_conflict`) | a ausência já chega validada (intervalo, sem cruzar outra da mesma profissional); `create_time_off` e `cancel_time_off` não mudam de forma |
| `staff_members.profile_id` | trigger que re-chaveia os blocos futuros e recusa a ligação com conflito em outro salão | toda mudança de `profile_id` passa por `update` na linha (nenhum caminho escreve por fora) |
| `business_hours`, `work_schedules`, `establishment_closures`, `establishment_holiday_openings`, `holidays`, `staff_members.active`, `services.status`, `staff_services` | triggers que põem a vaga que pode ter aberto na fila `agenda_openings` da lista de espera | as funções gravam a semana inteira de uma vez (`set_business_hours`, `set_work_schedule`), então o trigger por comando basta |
| `establishment_closures` | a recusa por cima de agendamento, se a P1 da 005 for respondida como recomendado | `add_establishment_closure` não muda de forma |
| leituras públicas | recriadas com `next_free_slot`, os combinados, `accepts_no_preference` e os filtros por disponibilidade | mesma assinatura, mesmas chaves; a 005 acrescenta as chaves novas ao `115_public_shape` |

Desativar profissional, pausar ou tirar serviço do ar e diminuir jornada continuam aceitos
(Q5 da 005): a 004 aceita sempre, e a 005 só marca os horários afetados.

## Respostas às perguntas da 005 que dependem da 004

- **P2 da 005** ("Bloquear horário" é bloco da agenda ou ausência do tipo bloqueio): a 004
  concorda com a recomendação da 005 (bloco da agenda, com o recado). O tipo `block` da
  004 continua para o bloqueio da própria profissional que o FR-027 lista (ela tira uma
  tarde), lançado como ausência.
- **P7 da 005** (a importação cria o convite da spec 001 para quem atende): planejado
  aqui, como pergunta **P8** do plano da 004, porque muda o texto da Q1 ("no beta, todas
  entram sem login"). A planilha ganha `email`, `papel` e `e_a_dona` na aba "Equipe"
  ([import.md](import.md#aba-equipe)); a importação cria o convite por e-mail apontando
  para o registro, em nome da dona, e liga direto o registro da própria dona. A tela
  "escolher o salão" da 005 mostra o convite para quem entra com aquele e-mail; o aceite é
  o `accept_invitation` da spec 001, e o trigger da 004 liga o registro.
- **Numeração**: pgTAP da 004 de 100 a 116; os da 005, de 120 a 132. As migrations da 005
  vêm depois da C11 (e da C12, se já integrada).

## Diferenças com o texto da spec 005

| Spec 005 diz | A 004 decidiu | Efeito na 005 |
|---|---|---|
| Premissa 2: "duração e preço próprios da profissional quando o salão definir" | não no MVP (Q3) | a duração e o preço vêm só do serviço, da opção e dos adicionais (o plano da 005 já assume isso, item 6) |
| Premissa 4: "escala de semanas alternadas, se a 004 trouxer" | sem escala A e B (Q6a) | uma jornada semanal |
| Item 11 do plano: tipos "folga, férias, ausência" | `day_off`, `vacation`, `block`, `other` (FR-027) | o espelho trata os quatro como `time_off` |
| Item 5: "situação ativa" | coluna `active` (`boolean`) | nenhum |
| Item 13: "filtros aceitos e ignorados" | `p_when` aceito e ignorado; o app esconde o chip até a 005 (P2 da 004) | a 005 liga o chip junto com o filtro |

## O que muda quando a 005 fica pronta (Q12a)

- Sob a mesma chave, a 005 registra os repositórios reais da agenda e tira o estado "Em
  breve" do agendamento ([app.md](app.md#chave-dos-dados-reais-e-em-breve-q12-fr-050)); depois a
  chave liga para todos os builds.
- Os dados de demonstração do catálogo e da agenda saem do app, e o
  `tools/quality/check_no_demo.sh` deixa de barrar o build de loja por eles (os de
  favoritos e notificações saem com as specs deles).
