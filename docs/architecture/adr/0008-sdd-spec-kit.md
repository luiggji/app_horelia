# ADR-0008: Spec-Driven Development com GitHub Spec Kit

- Status: aceito (12/11/2026)
- Data: 12/11/2026

## Contexto

O agente produz a maior parte do código. A qualidade depende de intenção clara antes da
implementação e de rastreabilidade entre requisito, tarefa, teste e commit.

## Decisão

- PRD mestre em `docs/product/` + uma pasta por feature em `specs/NNN-slug/` gerada pelo
  Spec Kit (`spec.md`, `plan.md`, `tasks.md`, `research.md`, `data-model.md`, `contracts/`).
- `constitution.md` em `.specify/memory/` com os princípios invioláveis.
- Fatias verticais (um fluxo de ponta a ponta por spec).
- Critérios de aceite em Dado/Quando/Então, em português, com casos de borda.
- O dono aprova `spec.md` e `plan.md` antes de qualquer código.
- IDs do BIG-Z (EP, FT, US, TK, RF) ligados aos `FR-xxx`/`SC-xxx` do Spec Kit.
- O backlog vive nas specs; ferramenta externa (Jira, Trello) só espelha.

## Consequências

- Cada feature tem um rastro: spec → plan → tasks → commits com `Refs:` → testes.
- Mudança de comportamento exige atualizar a spec no mesmo PR.
- `specify init` não pode sobrescrever a constitution existente. Na instalação (Spec Kit
  1.4.0, ADR-0014) ela foi preservada, e os comandos viraram skills `/speckit-*`.
