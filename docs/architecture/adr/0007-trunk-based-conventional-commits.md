# ADR-0007: Trunk-based development, Conventional Commits e release-please

- Status: aceito (12/11/2026; atualizado em 13/11/2026: commits diretos na `main` até o beta aberto)
- Data: 12/11/2026

## Contexto

O objetivo é chegar ao MVP rápido, mas com histórico limpo, rastreável até a spec e
capaz de gerar changelog e versão sozinho.

## Decisão

- Uma branch longa: `main`, sempre pronta para build.
- Sem `develop`, `release/*` ou `hotfix/*`.
- **Etapa 1 (MVP e beta fechado, uma pessoa no código):** commits pequenos direto na
  `main`, protegidos por hooks locais e por CI a cada push. Tag antes de cada build de beta.
- **Etapa 2 (segunda pessoa no código ou beta aberto para salões reais):** branch curta
  por história (`feat/US-012-booking-flow`), PR pequeno, CI obrigatório, squash merge.
- Todo commit sai no nome do dono, sem trailers de coautoria nem menção a IA.
- Conventional Commits em inglês, com escopo e rodapé `Refs:` apontando para a história.
- `commitlint` + `lefthook` (hooks locais) e checagem do título do PR no CI.
- `release-please` em modo manifest (componentes `cliente`, `negocios`, `supabase`) gera
  CHANGELOG, versão SemVer e tag; a tag dispara o pipeline de loja.
- Recursos incompletos entram na `main` desligados por feature flag (PostHog).

## Alternativas

- GitFlow: mais cerimônia e branches longas, o que atrasa um time de uma pessoa.
- PR obrigatório desde o primeiro dia: dá gate de CI antes do merge, mas custa tempo
  para quem trabalha sozinho e revisa o próprio código. Fica para a etapa 2.

## Consequências

- Histórico linear, um commit por história na `main`.
- Hotfix é uma branch `fix/...` como qualquer outra, seguida de release.
- Na etapa 1, um erro pode chegar à `main`: o CI avisa logo depois e a correção vem em seguida.
- Na etapa 2, disciplina de PR pequeno é obrigatória; PR grande é dividido.
