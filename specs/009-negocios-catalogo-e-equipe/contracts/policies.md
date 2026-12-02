# Contrato: acesso, GRANT e o que o pgTAP prova

**Plano**: [../plan.md](../plan.md) · **Modelo de dados**: [../data-model.md](../data-model.md)

## 1. Quem faz o quê (escolha 1A)

| Ação | Dona | Gerência e recepção | Profissional com login (depois da 010) | Suporte com acesso | Admin | Cliente, visitante |
|---|---|---|---|---|---|---|
| Ler serviços, equipe, horários, regras, identidade e fotos (leituras novas) | sim | sim | sim (sem motivos de folga e sem portfólio das colegas) | sim | sim | não (usa as leituras públicas da 004) |
| Serviços: criar, editar, pausar, excluir, ordenar, quem faz | sim | não | não | não | não | não |
| Equipe: criar, editar, desativar, reativar, ordenar, "Eu também atendo" | sim | não | não | não | não | não |
| Perfil público da profissional (foto, especialidades, apresentação, portfólio) | sim | não | só o próprio | não | moderação (004) | não |
| Horário do salão, jornadas, fechamentos, feriados | sim | não | não | não | não | não |
| Folgas e ausências | de todas | de todas | só as próprias | não | não | não |
| Regras de agendamento | sim | não | não | não | sim (005, no beta) | não |
| Identidade e fotos do salão | sim | não | não | não | moderação (004) | não |
| Apagar dados de quem saiu | sim | não | não | não | não | não |
| Prévia | todas as do `kind` que pode gravar | só `time_off` | só `time_off` própria | não | não | não |
| Importar catálogo | não | não | não | não | sim (com a trava) | não |

O banco decide cada linha (FR-008); a tela só esconde o que a leitura diz que não pode
(`can_edit`, `can_manage_time_off`).

## 2. Situações do salão

| Situação | Ler | Gravar | Público |
|---|---|---|---|
| rascunho, em análise | sim | sim | nada (spec 001) |
| aprovado | sim | sim | sim, na próxima abertura, em até 60 s |
| suspenso (escolha 7A) | sim | sim | nada até voltar |
| encerrado | sim | não (`establishment_closed`) | nada |

## 3. GRANT

| Objeto | `anon` | `authenticated` | `service_role` |
|---|---|---|---|
| `private.salon_catalog_edits` | não | não | não |
| `staff_members.data_erased_at` | não | sem `GRANT update`; lida só pelas funções | n/a |
| funções `get_salon_*`, `get_booking_rules`, `suggest_accent_color`, `preview_salon_change`, `update_business_hours`, `set_service_staff`, `reorder_staff_members`, `add_me_as_staff_member`, `erase_staff_member_data` | `revoke` | `execute` | `revoke` |
| `admin_import_salon_catalog` (nova), `admin_get_import_state` | `revoke` | `execute` (confere admin dentro) | `revoke` |
| `admin_import_catalog` (004) | `revoke` | **`revoke`** (só a nova a chama) | `revoke` |
| `private.*` novas e recriadas | `revoke` | `revoke` | `revoke` |

As guardas de `000_foundation` (RLS em toda tabela, `search_path = ''` nas `security
definer`, nenhum `insert`/`update`/`delete` novo para os papéis da API, GRANT explícito)
passam sem exceção nova.

## 4. O que o pgTAP prova

| Arquivo | Prova | Requisitos |
|---|---|---|
| `160_salon_catalog_reads.test.sql` | cada leitura por papel (dona, gerência, profissional, suporte, admin, sem vínculo, outro salão, visitante); `can_edit`; motivos de folga só para quem pode; avisos `no_staff` e `no_schedule`; plano "4 de 3"; salão encerrado e suspenso; `suggest_accent_color` devolve tom que passa em `is_valid_accent_color` | FR-005 a FR-009, FR-018, FR-019, FR-031, FR-033, FR-035, FR-040, FR-041, FR-047 |
| `161_change_preview.test.sql` | cada `kind`; o número da prévia igual ao efeito depois de gravar (SC-005); só horários futuros válidos; nome da cliente por papel; nada de outro salão, nem da mesma profissional em outro salão; `blocking` e `refusal`; `invalid_change`; limite de 50 com total exato | FR-003, FR-012, FR-020, FR-023, FR-027, FR-030, FR-047, FR-049 |
| `162_staff_service_removed_flag.test.sql` | a marca nova aparece só para horário confirmado da profissional que deixou o serviço; as marcas antigas não mudam; nenhum horário muda de serviço, preço, duração ou profissional (SC-004) | FR-002, FR-013, FR-023 |
| `163_business_hours_trim.test.sql` | sem ajuste, a recusa de sempre; com ajuste, a interseção (faixa que some, dia vazio), na mesma transação, com `work_schedule.trimmed`; ampliar não amplia jornada; horário marcado fora continua e fica "fora da jornada"; fuso fora do Paraná | FR-025 a FR-027, FR-048 |
| `164_staff_erasure.test.sql` | só desativado; só a dona; apaga especialidades, apresentação, foto e portfólio (inclusive tirado do ar) e os textos das fotos; nome e horários passados ficam; histórico sem conteúdo; reativar volta sem dados; repetir não falha; nenhum texto apagado sobra em `staff_members`, `catalog_photos` e `audit_log` (SC-009) | FR-042, FR-043, US-098 |
| `165_import_lock.test.sql` | a marca nasce por edição da dona, da gerência e da profissional; não nasce por importação, admin, suporte nem tarefa; importação sem confirmação recusa antes de gravar; com confirmação grava e registra; o resumo conta folgas e bloqueios liberados; `admin_get_import_state` devolve a data | FR-045, FR-046, SC-010 |
| `166_team_actions.test.sql` | `set_service_staff` (desativada, outro salão, excluído); `reorder_staff_members`; `add_me_as_staff_member` (limite, já ligada, plano Botão); limite disputado (com o cenário 16) | FR-010, FR-017, FR-018, FR-024, SC-007 |
| `167_salon_states_and_roles.test.sql` | matriz papel × situação × função (existentes usadas pelo Negócios e novas): suspenso grava e nada fica público; encerrado só lê; suporte só lê; vínculo desativado no meio é recusado | FR-005 a FR-008, FR-040, FR-041, US-096 |
| `070_isolation` (ampliado) | as funções novas na varredura de isolamento entre Salão A e Salão B | FR-047, SC-003 |
| `116_import` (ampliado) | pela função nova, a importação de salão nunca editado continua igual à 004; a antiga não é mais chamável por `authenticated` | US-099, cenário 1 |
| `131_account_and_closing` (ampliado) | resumo da exclusão e cópia dos dados com `staff_profiles`; a conta excluída solta o cadastro e ele fica no salão | FR-044, regra 7.12 |
