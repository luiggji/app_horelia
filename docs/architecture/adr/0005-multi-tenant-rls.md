# ADR-0005: Multi-tenant em banco único com establishment_id, RLS e GRANT explícito

- Status: proposto (revisão junto com a spec do núcleo de agenda)
- Data: 12/11/2026

## Contexto

Cada estabelecimento é um tenant. Uma cliente pode ter ficha em vários estabelecimentos.
Uma profissional pode trabalhar em mais de um. O admin da Horélia precisa de visão
agregada. Projetos Supabase novos não expõem tabelas automaticamente na Data API: cada
tabela precisa de GRANT explícito, e GRANT sem RLS vaza dados.

## Decisão

- Banco único; toda tabela de negócio tem `establishment_id not null`.
- Autorização por `memberships` (perfil × estabelecimento × papel) e pelo helper
  `public.has_role(establishment_id, roles[])` (`security definer`, `search_path = ''`).
- Toda migration que cria tabela também habilita RLS, cria as políticas e faz os GRANTs.
- Teste pgTAP de isolamento por tabela: usuário do estabelecimento A não lê nem escreve
  linhas do B. É requisito de merge.
- Dados sensíveis em tabelas `*_private` com políticas mais restritas.
- Multiunidade: `organizations` acima de `establishments` já no schema; telas depois.

## Alternativas

- Schema por estabelecimento: isolamento físico, mas migrations multiplicadas e consultas
  agregadas difíceis.
- Banco por estabelecimento: caro e inviável no Supabase para centenas de tenants.

## Consequências

- Performance depende de índices começando por `establishment_id`.
- Políticas usam `(select auth.uid())` para o Postgres cachear o valor por consulta.
- A skill `supabase-security` roda antes de cada release para achar tabelas expostas.
