# ADR-0006: Agenda modelada como blocos com exclusion constraint

- Status: aceito
- Data: 12/11/2026 (proposto); 24/11/2026 (aceito)
- Origem da aceitação: plano da spec 005 (agenda e agendamento), decisões R1 e R2 do
  `research.md`, aprovado pelo dono em 24/11/2026

## Contexto

Na beleza, um agendamento pode ter vários serviços em sequência, com profissionais
diferentes, intervalo de limpeza depois, tempo de pausa no meio (química agindo) e
profissional que trabalha em mais de um salão. O BIG-Z usava exclusion constraint
(`btree_gist`) direto no agendamento, o que não cobre pausa nem vários serviços.

## Decisão

Tudo que ocupa a agenda de uma profissional vira uma linha em `agenda_blocks`
(`agenda_owner_id`, `period tstzrange`, `kind`, `active`), com:

```sql
exclude using gist (agenda_owner_id with =, period with &&) where (active)
```

**Dono da agenda.** `agenda_owner_id` guarda `coalesce(staff_members.profile_id,
staff_members.id)`: a conta da profissional, quando ela tem login (uma agenda só em todos
os salões, PER-03), ou o registro dela naquele salão, quando não tem.

- O valor é **calculado por trigger** ao criar o bloco; não há coluna de dono em
  `staff_members` (é tabela da spec 004, e o valor sai de duas colunas que ela já tem).
- Quando a conta ligada muda (ligar, desligar, religar; spec 004, Q5), um trigger em
  `staff_members` **re-chaveia só os blocos ativos que ainda não terminaram**. Os passados
  ficam com o dono antigo: re-chavear o passado recusaria a ligação de quem tem histórico
  em dois salões.
- Se o re-chaveamento bater num bloco da mesma conta em outro salão, a exclusão recusa, o
  trigger traduz para `agenda_conflict` (com a lista do que atrapalha) e a ligação fica
  recusada até o salão resolver.

**Tipos de bloco** (`agenda_block_kind`), no MVP:

| Tipo | De onde vem | Some quando |
|---|---|---|
| `appointment` | cada serviço de um agendamento | cancelado, faltou, remarcado (o antigo) |
| `buffer` | limpeza depois do último serviço de cada profissional no agendamento | idem |
| `time_off` | folga, férias e ausência da spec 004 (por trigger na tabela de ausências) | a ausência é apagada ou encurtada |
| `block` | "Bloquear horário" da agenda do salão, com recado | o salão libera o bloqueio |

- **Sem `processing` (pausa) no MVP**, nem recursos físicos (salas, macas): ficam fora da
  spec 005. O tipo entra depois por `alter type ... add value`, sem migração destrutiva, e
  recursos seguem o mesmo padrão numa tabela `resource_blocks`.
- Fechamentos do salão e feriados **não** viram bloco: fecham o dia inteiro no cálculo dos
  horários livres e valem para todas as profissionais.
- Bloco nunca é apagado: `active = false` com `released_at` (exclusão lógica), e o
  horário volta a ficar livre.
- O trigger das ausências da 004 confere antes se há agendamento no intervalo e recusa com
  `agenda_conflict`; a constraint é a garantia final.

## Alternativas

- Constraint no `appointment_items`: não modela pausa nem bloqueio de folga.
- Checagem na aplicação: sujeita a condição de corrida entre app, web e encaixe.
- Tabela `agenda_owners` à parte: mais uma tabela e uma junção em toda consulta, sem ganho
  no beta.
- Coluna `agenda_owner_id` em `staff_members`: é tabela da 004, e o valor é calculável.
- "Bloquear horário" como ausência da 004 do tipo "bloqueio" (pergunta P2 do plano da
  005): recusado; a ausência fica para folga, férias e ausência da profissional.

## Consequências

- Conflito de horário é impossível por construção, em qualquer canal e em qualquer salão
  (`23P01`, que o app recebe como `ConflictFailure(slot_unavailable)`, ADR-0019).
- A função de horários livres lê só jornadas, fechamentos e `agenda_blocks`.
- Mudança de duração de serviço não afeta agendamentos existentes (o bloco guarda o
  período).
- O pgTAP prova a exclusão entre dois salões da mesma conta, o re-chaveamento só do futuro
  e a recusa traduzida para `agenda_conflict`.
