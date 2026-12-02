# Specification Quality Checklist: Horélia Negócios: primeiros passos, acesso da equipe e publicação na web

**Purpose**: Validate specification completeness and quality before proceeding to planning
**Created**: 02/12/2026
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

- Validação de 02/12/2026, duas rodadas. A primeira achou e corrigiu: o cenário 4 da US-107 e o
  FR-044 diziam coisas diferentes sobre o nome da cliente no aviso do navegador; ficou "sem nome,
  telefone nem recado", porque o aviso aparece na tela bloqueada e no computador da recepção.
- Sem marcadores [NEEDS CLARIFICATION]: os pontos em que o produto precisa escolher viraram as
  8 escolhas de `escolhas-do-dono.md`, cada uma com exemplo, opções e recomendação; a spec está
  escrita com a recomendação e marca cada uso com "(a confirmar com o dono: escolha N)". O dono
  responde antes do `/speckit-plan`.
- Termos que ficam de propósito, como nas specs 003, 005 e 006: HTTPS, Cloudflare, Turnstile,
  Resend, Chrome, Edge, Safari e iOS 16.4 aparecem porque são escolhas já registradas (ADR-0013,
  ADR-0031, ADR-0011) ou limites reais dos navegadores que a dona precisa conhecer (FR-045), e
  porque é o dono quem cria essas contas ("O que o dono configura fora do código"). "App
  autenticador" é o que a pessoa usa, não um fornecedor. NGW-xx, T105, T132 e as regras 13 a 17
  são referências já aprovadas.
- Números da spec que não vêm de decisão anterior e por isso estão dentro das escolhas: 8 horas
  do computador do salão (escolha 4); 10 códigos de recuperação, novo segundo passo a cada 30
  dias e trava de 15 minutos depois de 5 erros (escolha 3); aviso com 7 dias de teste (escolha
  5); 30 dias para apagar o e-mail do convite não aceito (escolha 6). Os 7 dias do convite vêm da
  spec 001; os 5 minutos da conferência de acesso, da spec 005; os 2 dias úteis da análise
  repetem o prazo que o dono escolheu na spec 007.
- IDs de história: US-100 a US-109 (as specs 008 e 009 ficam com US-080 e US-090 em diante).
- Segunda rodada, 02/12/2026, depois da divisão entre as specs 008, 009 e 010 pedida pelo
  orquestrador: entraram a US-108 (dados de cadastro do salão e "aparecer na busca", FR-055 a
  FR-058) e a US-109 (ligação do cadastro de profissional à conta, FR-059 a FR-062), saídas da
  spec 009; a tabela do FR-016 passou a repetir a regra das fichas da spec 008 (escolha 4 de
  lá), e a escolha 2 diz o que muda nela se a recepção virar papel próprio. Os FR novos ficaram
  numerados depois do FR-054, agrupados no texto perto dos de equipe. Itens conferidos de novo:
  todos passam.
- O arquivo `.specify/feature.json` não foi gravado: o briefing desta frente proíbe mexer fora da
  pasta da spec. Quem rodar o `/speckit-plan` aponta para `specs/010-negocios-acesso-e-publicacao/`.
