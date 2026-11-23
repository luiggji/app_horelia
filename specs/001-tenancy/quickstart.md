# Quickstart: validar a spec 001 (tenancy)

Esta spec não tem tela. A prova é o conjunto de testes do banco, mais uma conferência
curta no painel do Supabase depois que o CI aplicar as migrations.

## 1. No banco local

Precisa de Node 22.12 ou mais novo, `npm install` na raiz e Docker. A máquina do dono não
precisa de Docker: isto roda no CI e na sessão do Claude (ADR-0021), onde o Docker liga
com `dockerd` e as imagens vêm do Docker Hub (`SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io`).

Subir o Postgres local com as migrations e o seed:

```bash
npx supabase db start
```

Recriar o banco do zero (prova que a cadeia de migrations aplica em ordem):

```bash
npx supabase db reset
```

Rodar todos os testes:

```bash
npx supabase test db
```

Lint dos dois schemas:

```bash
npx supabase db lint --schema public,private --fail-on error
```

Esperado: todos os arquivos de `supabase/tests/database` passam e o lint não aponta erro.

## 2. O que cada teste prova

| História | Arquivo | Prova |
|---|---|---|
| base | `000_foundation`, `010_validators` | RLS em toda tabela; `search_path` vazio em toda função `SECURITY DEFINER` de `public` e `private`; nada acessível sem `GRANT`; CPF, CNPJ (inclusive com letras), endereço na web e contraste da cor, com os mesmos exemplos do `horelia_core` |
| US-001 Dona cria o estabelecimento | `020_profiles`, `030_establishments`, `032_establishments_private` | o perfil nasce com a conta; o salão nasce em rascunho, com endereço único e a criadora como dona; CPF no lugar do CNPJ; envio recusado quando falta dado, dizendo o que falta; visitante não cria |
| US-002 Cada salão só vê o seu | `070_isolation` | por tabela: quem é do A não lê nem altera o B; a pessoa com vínculo nos dois não leva o papel de um para o outro; vínculo desativado perde o acesso |
| US-003 Equipe com papéis fixos | `040_team` | convite por e-mail (só aquele e-mail, acesso na hora); convite por link (uso único, espera a dona); vencido e cancelado recusados; só a dona gere a equipe; nunca zero donas; uma pessoa, um papel por salão |
| US-004 Só aprovados e dados públicos | `031_public_read` | com um salão em cada situação, o visitante só lista o aprovado e listado; o aprovado não listado abre pelo endereço; nenhum dado privado em nenhuma consulta |
| US-005 Aprovação, suspensão e suporte | `021_platform_roles`, `050_platform_review`, `051_support_access` | aprovar faz o salão aparecer na consulta seguinte; devolver e suspender exigem motivo; o suporte lê por até 60 minutos, não altera, e o acesso vence; quem não tem papel da plataforma é recusado |
| US-006 Histórico | `060_audit_log` | cada ação gera exatamente um registro do tipo dela, com autor, data, antes e depois; a dona lê só o do salão dela; ninguém altera, apaga nem trunca; CPF e CNPJ mascarados |

Cada arquivo monta o próprio cenário dentro de uma transação e desfaz no fim. Nenhum
depende do seed.

## 3. Na nuvem, depois do push

Quem aplica é o CI (`main.yml`, job `migrations`), só depois de os testes passarem. O
Claude nunca aplica.

1. No GitHub, aba Actions, a execução da `main` aparece verde, com o job `migrations`
   listando as 9 migrations no passo "Migrations that will be applied".
2. No painel do Supabase, em **Table Editor**, as 9 tabelas aparecem com RLS ligada.
3. Em **Project Settings → Data API → Exposed schemas**, a lista não tem `private`.
4. Em **Advisors → Security**, nenhum erro novo.

O seed não vai para a nuvem: as tabelas ficam vazias.

## 4. Primeiro admin (uma vez, fora do app)

Pode esperar até existir o painel do admin: antes dele, não há tela que use o papel.

1. A conta do dono precisa existir no Supabase. Enquanto o app está em modo de
   demonstração, crie em **Authentication → Users → Add user**, com o seu e-mail.
2. No **SQL Editor** do painel, rode, trocando o e-mail:

   ```sql
   select private.bootstrap_platform_admin('voce@exemplo.com');
   ```

3. Esperado: uma linha em `platform_roles` com o papel `admin` e um registro
   `platform_role.granted` no histórico. Se já existir um admin ativo, a função recusa.

Os próximos admins e o suporte são dados por um admin, com `grant_platform_role`.

## 5. O que ainda não dá para ver

- Nada muda no app: as telas continuam com os dados de demonstração da spec 002. Os
  dados reais entram nas specs de cada épico.
- Envio do e-mail de convite e aviso por push (Q6).
- As duas regras de concorrência (última dona e link de uso único) são testadas em
  sequência, não com duas conexões ao mesmo tempo.
