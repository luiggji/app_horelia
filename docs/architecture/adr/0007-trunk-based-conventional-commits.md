# ADR-0007: Trunk-based development, Conventional Commits e release-please

- Status: aceito (12/11/2026); falta só confirmar se PR é obrigatório desde o início
- Data: 12/11/2026

## Contexto

O objetivo é chegar ao MVP rápido, mas com histórico limpo, rastreável até a spec e
capaz de gerar changelog e versão sozinho.

## Decisão

- Uma branch longa: `main`, sempre pronta para build.
- Branches curtas por história (`feat/US-012-booking-flow`), PR pequeno, CI obrigatório,
  squash merge. Sem `develop`, `release/*` ou `hotfix/*`.
- Conventional Commits em inglês, com escopo e rodapé `Refs:` apontando para a história.
- `commitlint` + `lefthook` (hooks locais) e checagem do título do PR no CI.
- `release-please` em modo manifest (componentes `cliente`, `negocios`, `supabase`) gera
  CHANGELOG, versão SemVer e tag; a tag dispara o pipeline de loja.
- Recursos incompletos entram na `main` desligados por feature flag (PostHog).

## Alternativas

- GitFlow: mais cerimônia e branches longas, o que atrasa um time de uma pessoa.
- Commit direto na `main` sem PR: mais rápido ainda, mas sem gate de CI antes do merge e
  sem registro de revisão. Aceitável só enquanto o repositório remoto não existir.

## Consequências

- Histórico linear, um commit por história na `main`.
- Hotfix é uma branch `fix/...` como qualquer outra, seguida de release.
- Disciplina de PR pequeno é obrigatória; PR grande é dividido.
