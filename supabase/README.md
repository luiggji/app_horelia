# Supabase da Horélia

Banco, autenticação e funções. As regras estão no `CLAUDE.md` (seção 7), e a base e os
ambientes no ADR-0021.

## Pastas

| Pasta | Conteúdo |
|---|---|
| `migrations/` | a única forma de mudar o banco; migration aplicada não se edita |
| `tests/database/` | testes pgTAP; `000_foundation` guarda as regras de RLS, `search_path` e GRANT |
| `functions/` | Edge Functions (Deno), a partir da primeira spec que precisar |
| `seed.sql` | dados fictícios para o banco local |

## Comandos

A CLI vem do `package.json` da raiz (`npm install`). Os comandos abaixo rodam na raiz
do repositório.

Nova migration (o nome descreve a mudança, em inglês):

```bash
npx supabase migration new add_establishments
```

Banco local, testes e lint (precisam de Docker):

```bash
npx supabase db start
```

```bash
npx supabase db reset
```

```bash
npx supabase test db
```

```bash
npx supabase db lint --schema public --fail-on error
```

Sem Docker na máquina, os testes rodam no CI (a partir do bloco 9 do Sprint 0).

## Nuvem

Até o beta há um só projeto, em São Paulo, usado pelo app em `dev`. As migrations chegam
a ele pelo CI. Para aplicar à mão (sem Docker), faça login, ligue o projeto e envie:

```bash
npx supabase login
```

```bash
npx supabase link --project-ref <id-do-projeto>
```

```bash
npx supabase db push
```

## Toda tabela nova

Na mesma migration: `enable row level security`, as políticas, e `grant` para cada
papel que usa a tabela (`anon`, `authenticated`, `service_role`). Sem o GRANT a tabela
não aparece na API; sem RLS ela vaza. Para cada tabela com `establishment_id`, um teste
pgTAP prova que um estabelecimento não lê nem escreve os dados de outro.
