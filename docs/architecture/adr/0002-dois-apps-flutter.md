# ADR-0002: Dois apps Flutter (Cliente e Negócios) com pacotes compartilhados

- Status: aceito (12/11/2026; em 16/11/2026 o ADR-0013 mudou a distribuição do Negócios no beta: só na web, lojas depois)
- Data: 12/11/2026

## Contexto

A cliente quer um app leve, focado em descobrir e agendar. A dona e a equipe precisam de
agenda densa, caixa e gestão. O AppBarber, referência do produto, usa dois apps
("AppBarber: Cliente" e "AppBarber PRO"); Booksy e Fresha também.

## Decisão

Dois apps em `apps/cliente` e `apps/negocios`, cada um com flavors `dev`, `stg` e `prod`,
ficha própria nas lojas e bundle ID próprio. O que é comum (design system, core, acesso
ao Supabase, e depois features compartilhadas como `auth`) fica em `packages/`.
A mesma conta funciona nos dois apps (uma pessoa pode ser cliente e profissional).

## Alternativas

- Um app com troca de perfil (como o BIG-Z): uma ficha só nas lojas, mas o app da cliente
  carrega telas, permissões e dependências do negócio, e as notas das lojas se misturam.
- Um app agora e separar depois: adia o custo, mas a separação futura mexe em rotas,
  deep links e fichas das lojas já publicadas.

## Consequências

- Duas fichas de loja, dois conjuntos de screenshots e de revisão.
- Feature nasce no app e sobe para `packages/` quando o segundo app precisar dela.
- O app Cliente pode ser lançado e evoluir em ritmo próprio.
