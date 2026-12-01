# Contrato: acesso, RLS, GRANT e testes de acesso

Regras do `CLAUDE.md`, seção 7, e do princípio I da constitution. As tabelas desta spec são
da conta, não de um salão: não há `establishment_id` e o teste de isolamento é entre contas
(spec, FR-046), como `profile_notification_preferences` na spec 005.

## Tabelas

| Tabela | RLS | Políticas | GRANT | Por quê |
|---|---|---|---|---|
| `public.push_devices` | ligada na mesma migration | **nenhuma** | **nenhum** para `anon`, `authenticated` nem `service_role` (a migration `require_explicit_grants` tira o acesso automático); o código só sai pelo `claim_notification_deliveries` | o código do aparelho é segredo: nem a própria conta lê depois de registrar (FR-023); tudo passa por `register_push_device`, `unregister_push_device` e `claim_notification_deliveries` |
| `public.profile_notification_preferences` | já ligada | `notification_preferences_select_own` (já existe) | `select` para `authenticated` (já existe); nenhuma escrita direta | as colunas novas seguem a mesma regra; escrita só por função |
| `public.notification_deliveries` | já ligada | nenhuma | nenhum | sem mudança; agora com linhas de push |

A guarda de `000_foundation` (toda tabela de `public` com RLS; nenhuma com GRANT para
`anon`) passa a incluir `push_devices`, com a exceção documentada de "RLS sem política"
igual à de `notification_deliveries`.

## Funções

| Função | `anon` | `authenticated` | `service_role` |
|---|---|---|---|
| `register_push_device` | não | sim | não |
| `unregister_push_device` | não | sim | não |
| `get_notification_preferences` (recriada) | não | sim | não |
| `set_notification_preference` | não | sim | não |
| `claim_notification_deliveries` (recriada) | não | não | sim |
| `finish_notification_delivery` (recriada) | não | não | sim |
| `forget_push_device` | não | não | sim |
| `get_account_deletion_summary` (recriada) | não | sim | não |
| `private.*` desta spec | não | não | não (schema fora da API) |

Toda função nova ou recriada começa com `revoke execute ... from public, anon` e dá o
`grant` explícito da tabela acima. Recriar com `create or replace` mantém os GRANT antigos,
mas a migration repete o `revoke` e o `grant` para não depender disso.

## O que o pgTAP prova (arquivo `140_push_devices` e as ampliações)

- `authenticated` e `anon` não leem `push_devices` (nem `token`, nem contagem): `select`
  recusado por falta de GRANT.
- A conta A registra um aparelho; a conta B não consegue apagá-lo com
  `unregister_push_device` (a linha continua) e não descobre se ele existe.
- O mesmo código registrado por B sai de A (uma linha, `profile_id` de B, `id` novo).
- Conta excluída recebe `account_deleted` em `register_push_device` e em
  `set_notification_preference`.
- A conta A não lê nem muda as preferências de B (política e funções).
- `claim_notification_deliveries` e `forget_push_device` recusados para `authenticated`.
- `get_account_deletion_summary` de A conta só os aparelhos de A.
- Nenhuma função `security definer` nova sem `search_path = ''` (guarda existente).

## Privacidade (FR-045)

- O código do aparelho sai do banco só para a `service_role`, dentro da resposta de
  `claim_notification_deliveries`. Nunca em log, aviso, sinal do tempo real, análise de uso,
  Sentry ou cópia dos dados.
- O registro de envio do push não guarda código, texto nem endereço; só a situação, as
  tentativas e o código curto (spec 005, FR-050).
- O que passa pelo Google em cada push: o nome do salão, o fuso, o início do horário (ou o
  dia e o período da vaga), ids sem significado fora da Horélia e o tipo do aviso. Nada de
  serviço, profissional, endereço, recado, nome ou celular da cliente (Q7).
