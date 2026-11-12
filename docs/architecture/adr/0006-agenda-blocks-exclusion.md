# ADR-0006: Agenda modelada como blocos com exclusion constraint

- Status: proposto (revisão junto com a spec do núcleo de agenda)
- Data: 12/11/2026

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

- `agenda_owner_id` é o `profile_id` da profissional com login (agenda unificada entre
  estabelecimentos) ou o `staff_members.id` de quem não tem login.
- Folgas, férias e bloqueios são blocos `time_off`; limpeza é `buffer`; pausa é o vão
  entre dois blocos do mesmo serviço.
- Cancelar, expirar ou marcar falta deixa `active = false`, e o horário volta a ficar livre.
- Recursos físicos (salas, macas) seguem o mesmo padrão em `resource_blocks`.

## Alternativas

- Constraint no `appointment_items`: não modela pausa nem bloqueio de folga.
- Checagem na aplicação: sujeita a condição de corrida entre app, web e encaixe.

## Consequências

- Conflito de horário é impossível por construção, em qualquer canal.
- A RPC de disponibilidade lê só `work_schedules` e `agenda_blocks`.
- Mudança de duração de serviço não afeta agendamentos existentes (o bloco guarda o período).
