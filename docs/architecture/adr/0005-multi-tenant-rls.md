# ADR-0005: Multi-tenant em banco único com establishment_id, RLS e GRANT explícito

- Status: aceito (23/11/2026, implementado na spec 001, tenancy)
- Data: 12/11/2026; revisto em 23/11/2026

## Contexto

Cada estabelecimento é um tenant. Uma cliente pode ter ficha em vários estabelecimentos.
Uma profissional pode trabalhar em mais de um. O admin da Horélia precisa de visão
agregada. Projetos Supabase novos não expõem tabelas automaticamente na Data API: cada
tabela precisa de GRANT explícito, e GRANT sem RLS vaza dados.

## Decisão

- Banco único; toda tabela de negócio tem `establishment_id not null`.
- **Três papéis de estabelecimento** (`membership_role`): `owner` (dona), `manager`
  (gerência e recepção, um papel só) e `professional`. Uma pessoa tem no máximo um papel
  por estabelecimento. Papéis da plataforma (`admin`, `support`) ficam em
  `platform_roles`, nunca em `memberships`.
- **Helpers no schema `private`**, fora dos schemas que a API expõe, todos `stable`,
  `security definer`, `search_path = ''`, com `EXECUTE` só para `authenticated`:
  `private.has_role(establishment_id, roles[])`,
  `private.establishment_ids_for(roles[])`, `private.has_support_access(establishment_id)`,
  `private.is_platform_admin()` e `private.is_platform_support()`. Funções de trigger,
  validadores e a gravação do histórico também ficam no `private`, sem `EXECUTE` para a
  API.
- **Forma em conjunto nas políticas**:
  `establishment_id in (select private.establishment_ids_for('{owner}'))`, resolvida uma
  vez por consulta. O papel é lido da tabela a cada consulta, não do token: desativar um
  vínculo vale na consulta seguinte.
- Toda migration que cria tabela também habilita RLS, cria as políticas (sempre com o
  papel declarado, `to authenticated`) e faz os GRANTs. Nenhum `insert` nem `delete`
  direto nas tabelas de tenancy: criar e remover só por função. Edição direta só nas
  colunas liberadas por `grant update (...)`.
- Teste pgTAP de isolamento por tabela (`supabase/tests/database/070_isolation`):
  usuário do estabelecimento A não lê nem escreve linhas do B, e toda função chamada com
  um id do B é recusada. É requisito de merge.
- Dados sensíveis em tabelas `*_private` com políticas mais restritas
  (`establishments_private`: só a dona; admin e suporte leem por função que registra a
  leitura, ADR-0025).
- Visitante e cliente não leem a tabela do tenant: leem por funções de leitura pública
  que devolvem só as colunas públicas (spec 001, Q2).
- Multiunidade: `organizations` acima de `establishments` já no schema; telas depois.

## Alternativas

- Schema por estabelecimento: isolamento físico, mas migrations multiplicadas e consultas
  agregadas difíceis.
- Banco por estabelecimento: caro e inviável no Supabase para centenas de tenants.
- Helpers em `public` (a primeira versão deste ADR): cada helper viraria um endpoint
  `/rpc/...` e apareceria nos tipos gerados.
- Papéis dentro do token (claims): mais rápido, mas a mudança só valeria quando o token
  renovasse.

## Consequências

- Performance depende de índices começando por `establishment_id`.
- Políticas usam `(select auth.uid())` para o Postgres cachear o valor por consulta.
- O `private` não pode entrar nos "Exposed schemas" do projeto na nuvem; o lint do CI e
  as guardas de `000_foundation` cobrem `public` e `private`.
- A skill `supabase-security` roda antes de cada release para achar tabelas expostas.
