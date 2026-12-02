# Contrato: o que esta spec usa da spec 004

A interface que a spec 004 expõe ("Interface com a spec 005", na spec dela) e que esta spec
assume, item por item, para a frente do plano da 004 confirmar ou recusar. Os nomes são os
da arquitetura (seção 6) e da spec 004; onde o plano da 004 escolher outro, esta spec troca
o nome, sem mudar o desenho. Uma mudança de **forma** (não de nome) volta como pergunta ao
dono.

## O que esta spec lê

| # | Dado (nome assumido) | O que esta spec precisa | Usado em |
|---|---|---|---|
| 1 | `establishments` (spec 001) | `status`, `timezone`; a marca "vai até a cliente" (Q7 da 004) só para o texto do aviso | horários livres, avisos |
| 2 | `services` | `id`, `establishment_id`, situação (ativo, pausado, excluído), `duration_minutes`, `price_mode` (`fixed`, `from`, `on_evaluation`), `price_cents`, `buffer_after_minutes` (0 a 120), nome, a foto ou a imagem do nicho, a regra de visibilidade da 004 (FR-041: ativo com uma profissional ativa) | `resolve_booking_lines`, congelar, próximo horário |
| 3 | `service_variants` | `id`, `service_id`, nome, `duration_minutes`, `price_cents`; serviço com opções exige exatamente uma | `resolve_booking_lines` |
| 4 | `service_addons` | `id`, `service_id`, nome, `duration_minutes`, `price_cents` | `resolve_booking_lines` |
| 5 | `staff_members` | `id`, `establishment_id`, `display_name`, situação ativa, ordem da equipe, `profile_id` (nulo sem login; um registro por conta por salão), foto | quem atende, "sem preferência", dono da agenda, leitura do salão |
| 6 | `staff_services` | profissional × serviço, sem preço nem duração próprios (Q3 da 004) | elegíveis de cada linha |
| 7 | `business_hours` | salão × dia da semana × faixas (`starts_at time`, `ends_at time`), sem passar da meia-noite | dia aberto, interseção |
| 8 | `work_schedules` | profissional × dia da semana × faixas, dentro do horário do salão | candidatos |
| 9 | fechamentos do salão (`establishment_closures`) | salão × período de dias (início e fim, datas locais) | dia fechado |
| 10 | feriados (`holidays` e a escolha do salão) | data, e se o salão escolheu abrir | dia fechado |
| 11 | ausências (`staff_time_off`) | `id`, profissional, início e fim em UTC, tipo (folga, férias, ausência), motivo interno | espelho `time_off` na agenda |
| 12 | endereço completo de quem atende em casa | guardado em `establishments`, nunca público | detalhe do agendamento da cliente |
| 13 | funções de leitura pública da 004 (cartão do lugar, perfil, equipe, profissional, busca e sugestões) | os campos `next_free_slot`, `free_cancel_hours` e `late_tolerance_minutes`, vazios; os filtros "Horário hoje" e "Quando" aceitos e ignorados | recriadas pela migration 13 desta spec, com a mesma forma |
| 14 | ligação da conta a uma profissional (convite da spec 001 que aponta para o registro, Q5a da 004) | o `profile_id` muda por uma função ou trigger da 004 | trigger de re-chaveamento (R1) |
| 15 | chave da Q12 da 004 | uma chave só para "dados reais", lida na subida do app | DI do app da cliente |

Resposta da frente do banco da 004 (24/11/2026): o helper `private.my_staff_member_ids()`
nasce na migration C5 da 004 e devolve só os registros **ativos** (`staff_members.active`)
ligados à conta de quem chama, em salões onde ela tem vínculo ativo. Uma profissional
desativada não age mais por si (perfil, fotos, ausências, jornada como dela; revisão de
segurança da 004, achado 9b). A spec 005 reaproveita o helper com esse sentido; para ver os
registros de uma conta, ativos ou não, ela lê `staff_members` direto.

## O que esta spec acrescenta às tabelas e funções da 004

A 004 diz: "Se a 005 precisar recusar ou avisar a desativação de uma profissional ou de um
serviço com agendamento futuro, acrescenta essa regra à ação desta spec." Esta spec
acrescenta, por migration própria e sem mudar o que a 004 já aceita:

| Onde | O que entra | Por quê |
|---|---|---|
| ausências (`staff_time_off`) | trigger que mantém o bloco `time_off` e **recusa** a ausência por cima de agendamento (`agenda_conflict`, com a lista) e em cadastro desativado (`staff_inactive`, também em `create_time_off`) | Q5, FR-058 |
| `staff_members.active` | ao desativar, as ausências e os bloqueios que não aconteceram deixam de valer (os começados terminam agora); reativar não traz de volta | FR-058 |
| `staff_members.profile_id` | trigger que re-chaveia os blocos futuros e recusa a ligação com conflito em outro salão | R1, caso de borda da spec |
| `work_schedules`, `business_hours`, fechamentos, feriados, `staff_members.active`, situação de `services`, `staff_services` | trigger que põe a vaga possivelmente aberta na fila `agenda_openings` | R16 |
| fechamentos do salão | a recusa por cima de agendamento, **se** a P1 for respondida como recomendado | P1 |
| funções de leitura pública | recriadas com `next_free_slot`, combinados, `accepts_no_preference` e os filtros por disponibilidade | R19 |

Jornada diminuída, profissional desativada e serviço fora do ar continuam aceitos (Q5):
esta spec só marca os horários afetados na agenda do salão.

## Perguntas que dependem da 004

- **P2** (o "Bloquear horário" é bloco da agenda ou ausência da 004 do tipo "bloqueio").
- **P7** (a importação da 004 aceita o e-mail de cada pessoa da equipe e cria o convite da
  spec 001, para a agenda do salão ter quem entre no beta).
- A numeração dos arquivos pgTAP (esta spec propõe 120 a 139) e das migrations (esta spec
  vem depois da última da 004).
