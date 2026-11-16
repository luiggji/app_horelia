# ADR-0021: Base do Supabase: extensões, GRANT explícito, testes de guarda e um projeto na nuvem

- Status: aceito
- Data: 16/11/2026
- Altera: `docs/architecture/ARCHITECTURE.md` (seções 4.3 e 13) e o modelo de ambientes do
  `docs/engineering/WORKFLOW.md`, até o beta

## Contexto

O bloco 8 do Sprint 0 cria a pasta `supabase/`. O plano previa três ambientes (local,
staging e produção), cada um com um projeto. Na prática:

- A organização da Horélia no Supabase está no plano gratuito e o dono só pode ter um
  projeto. Ele já existe, em São Paulo (`sa-east-1`).
- O dono decidiu desenvolver contra o Supabase na nuvem, sem instalar Docker na máquina
  dele.
- A configuração local do Supabase expõe na Data API toda tabela nova, mesmo sem GRANT
  (`auto_expose_new_tables`, ligado por padrão, "como na nuvem"). Isso contradiz a regra
  2 da seção 7 do `CLAUDE.md`.

## Decisão

**CLI.** Supabase CLI 3.2.0, fixada como dependência de desenvolvimento no `package.json`
da raiz (`npx supabase ...`). Assim a máquina do dono, o CI e as sessões do Claude usam a
mesma versão.

**Extensões** (migration `enable_extensions`):
- `btree_gist`, `postgis`, `pg_trgm` e `unaccent` no schema `extensions`, fora do
  `public` que a API expõe;
- `pg_cron` no `pg_catalog`, como o Supabase pede;
- `pgmq` (Supabase Queues).

**GRANT explícito** (migration `require_explicit_grants`):
- tabela, view, sequência ou função que o `postgres` cria no `public` não fica acessível
  a `anon`, `authenticated` nem `service_role` até uma migration dar o GRANT;
- função nova também não tem mais `EXECUTE` para `PUBLIC`, o padrão do Postgres;
- `auto_expose_new_tables = false` no `config.toml` deixa a pilha local igual.

A migration vale para qualquer projeto, seja qual for a opção "expor tabelas novas" do
painel. Conferido: com a exposição ligada e a migration aplicada, nada aparece; sem a
migration, os testes de GRANT falham.

**Testes de guarda** (`supabase/tests/database/000_foundation.test.sql`, pgTAP). Rodam
em todo `supabase test db` e conferem:
- que as seis extensões estão instaladas;
- que toda tabela do `public` tem RLS;
- que toda função `SECURITY DEFINER` do `public` fixa `search_path` vazio;
- que uma tabela e uma função novas não ficam acessíveis sem GRANT.

Assim as regras 2 e 5 da seção 7 viram teste, e não só revisão.

**Lint.** `supabase db lint --schema public --fail-on error`. O lint do schema
`extensions` acusa funções do próprio PostGIS, que não são nossas.

**Ambientes até o beta.**
- **Um só projeto na nuvem**, o que já existe em São Paulo. Os flavors `dev` e `stg` do
  app apontam para ele.
- **Papel de staging:** a partir do bloco 9, o CI aplica nele as migrations a cada push
  na `main`.
- **Pilha local (Docker):** é opcional para o dono. Roda no CI e nas sessões do Claude,
  onde o Docker liga com `dockerd` e as imagens vêm do Docker Hub
  (`SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io`), porque o registro padrão (ECR) é
  bloqueado ali.
- **Quem aplica migrations na nuvem:** o CI (bloco 9) ou o dono. O Claude nunca aplica
  (`supabase db push --linked` está bloqueado nas permissões do repositório).
- **Antes de abrir para salões reais**, a produção ganha um projeto próprio (pergunta Q23
  em `docs/product/decisions.md`).

## Alternativas

- **Usar o único projeto como produção desde já:** os dados de teste do desenvolvimento
  ficariam no banco que vai receber salões reais.
- **Segunda organização gratuita só para o staging:** possível, mas vira mais uma conta
  para cuidar antes de haver o que testar com outras pessoas. Fica como saída na Q23.
- **Deixar a exposição automática e confiar na revisão:** a tabela sem GRANT funciona
  "por acaso" no local e quebra (ou vaza) num projeto configurado diferente.
- **REVOKE dentro de cada migration de tabela:** cada migration repetiria o mesmo
  cuidado; basta esquecer uma vez.

## Consequências

- Toda tabela nova precisa de `GRANT` para cada papel que a usa, inclusive `service_role`
  (Edge Functions). Toda RPC precisa de `GRANT EXECUTE` para quem pode chamá-la.
- Até o projeto de produção existir, não há deploy de produção. Os workflows do bloco 9
  tratam o projeto atual como staging.
- O plano gratuito pausa o projeto depois de uma semana sem uso e não faz backup. Para o
  desenvolvimento, isso basta; para produção, não (`ARCHITECTURE.md`, seção 13).
