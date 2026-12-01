# Specification Quality Checklist: Notificações no celular Android e preferências de verdade

**Purpose**: Validate specification completeness and quality before proceeding to planning
**Created**: 30/11/2026
**Feature**: [spec.md](../spec.md)

## Content Quality

- [x] No implementation details (languages, frameworks, APIs)
- [x] Focused on user value and business needs
- [x] Written for non-technical stakeholders
- [x] All mandatory sections completed

## Requirement Completeness

- [x] No [NEEDS CLARIFICATION] markers remain
- [x] Requirements are testable and unambiguous
- [x] Success criteria are measurable
- [x] Success criteria are technology-agnostic (no implementation details)
- [x] All acceptance scenarios are defined
- [x] Edge cases are identified
- [x] Scope is clearly bounded
- [x] Dependencies and assumptions identified

## Feature Readiness

- [x] All functional requirements have clear acceptance criteria
- [x] User scenarios cover primary flows
- [x] Feature meets measurable outcomes defined in Success Criteria
- [x] No implementation details leak into specification

## Notes

- Validação de 30/11/2026, duas rodadas. A primeira achou e corrigiu: um cenário da US-064
  com "Then" em inglês; o FR-012 e o SC-008 prometiam "nenhuma permissão de iniciar com o
  celular", o que depende do que o pacote de push declara sozinho e não é visível para a
  cliente; ficou "a única permissão que o Android pede à cliente é a de notificações".
- Termos técnicos que ficam de propósito, como nas specs 003 e 005: Firebase, Sentry e
  `google-services.json` aparecem no contexto, nas perguntas, em "O que o dono configura" e
  em "Dependências", porque são escolhas já registradas (ADR-0023, decisão de 26/11/2026) e
  é o dono quem mexe neles. `account_deleted`, pgTAP, "transação" e `establishment_id`
  (FR-024, FR-040 e FR-046) vêm da regra 12 e da regra 2 da seção 7 do `CLAUDE.md` e da
  constitution (princípios I e III), não de escolha desta spec. CLI-xx, DS-06 e as regras
  13 a 17 são referências de tela e de regra já aprovadas.
- Sem marcadores [NEEDS CLARIFICATION]: as nove perguntas abertas (Q1 a Q9, no fim da spec)
  têm cada uma um padrão recomendado com o custo de cada opção, e a spec está escrita com a
  recomendação, como nas specs 003 e 005. O dono responde antes do `/speckit-plan`.
- A guarda de 90 dias das notificações lidas já existe desde a spec 005 (rotina
  `purge_old_notifications`); o FR-039 só confirma a regra e a estende aos envios por push.
- IDs de história: US-060 a US-065, deixando US-052 a US-059 livres depois da spec 005.
- Casos da `WORKFLOW.md` 4.5: todos têm onde se aplicar, menos "Trocar uma escolha
  anterior", que nesta spec só existe na antecedência do lembrete (já testada na 005).
