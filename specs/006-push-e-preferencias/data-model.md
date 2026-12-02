# Data model: push no Android e preferências

Tabelas, colunas, funções internas e tarefas que a spec 006 acrescenta ou muda. As decisões
estão em [research.md](research.md); o acesso, em [contracts/policies.md](contracts/policies.md).
Nada aqui tem `establishment_id`: aparelhos e preferências são da conta, como `profiles` e
`profile_notification_preferences` (spec, FR-046).

## Visão geral

| Peça | Nova ou mudada | Para que serve |
|---|---|---|
| `public.push_devices` | nova | cada instalação do app que recebe push, com o código do aparelho (segredo) |
| `public.profile_notification_preferences` | 3 colunas novas | "Vagas da lista de espera", "Notificação do app" e "E-mail" |
| `public.notification_deliveries` | sem coluna nova | o canal `push` (já existe no tipo `delivery_channel`) passa a ter linhas |
| `private.notification_channels` | sem mudança | a linha `push` já existe, desligada; o dono liga por comando |
| `private.push_kinds()` | nova | os tipos de aviso que vão por push (Q1) |
| `private.deliver_notification` | recriada | cria os envios de fora respeitando o tipo, as preferências e os aparelhos |
| `public.claim_notification_deliveries` | recriada | devolve os aparelhos do push, as tentativas e confere o aviso antes de mandar |
| `public.finish_notification_delivery` | recriada | códigos finais do push (`fcm_*`) |
| tarefa `push-purge-devices` | nova | esquece aparelhos sem abrir o app há 90 dias |

## `public.push_devices`

Uma linha por instalação do app com conta logada e notificações permitidas.

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK, `gen_random_uuid()` | vai no push para o celular conferir a conta (research R5) |
| `profile_id` | `uuid` not null → `profiles(id)` | a conta dona do aparelho agora |
| `token` | `text` not null, **único** | o código que o Firebase dá à instalação; 1 a 4096 caracteres |
| `platform` | `text` not null, `check (platform = 'android')` | só Android nesta fatia; o iPhone entra com a spec dele |
| `app_flavor` | `text` not null, `check in ('dev','stg','prod')` | qual app registrou |
| `app_version` | `text` | versão do app (`0.1.0+1`), até 32 caracteres |
| `created_at` | `timestamptz` not null default `now()` | quando entrou |
| `updated_at` | `timestamptz` not null default `now()` | trigger `set_updated_at` |
| `last_seen_at` | `timestamptz` not null default `now()` | atualizado a cada abertura do app (FR-022) |

- **Sem `deleted_at`:** esquecer um aparelho é apagar a linha. Não há o que guardar de um
  código que não serve mais (research R4).
- Índices: `push_devices_token_key` (único), `push_devices_profile_idx (profile_id)`,
  `push_devices_last_seen_idx (last_seen_at)`.
- Um código pertence a uma conta por vez: registrar o mesmo código com outra conta **move**
  a linha (troca `profile_id`, gera `id` novo), na mesma instrução (FR-019).
- RLS ligada, **sem política e sem GRANT** para `anon` e `authenticated`, como
  `notification_deliveries`: tudo passa por funções (FR-023).

## `public.profile_notification_preferences` (colunas novas)

| Coluna | Tipo | Padrão (Q3) | Chave da CLI-62 |
|---|---|---|---|
| `waitlist_opening` | `boolean` not null | `true` | "Vagas da lista de espera" |
| `push_enabled` | `boolean` not null | `true` | "Notificação do app" |
| `email_enabled` | `boolean` not null | `true` | "E-mail" |

- Conta sem linha usa os padrões (as funções leem com `coalesce`).
- "Confirmações e lembretes" não têm coluna: não desligam (FR-032).
- `reminder_lead` continua como na spec 005.

## Que envios nascem quando um aviso é entregue

`private.deliver_notification` (recriada) segue gravando o aviso como entregue, com o título
e o texto completos da spec 005. Para os canais de fora, passa a decidir por canal:

| Canal | Cria o envio quando | Senão |
|---|---|---|
| `email` | canal ligado **e** (aviso do salão **ou** (`email_enabled` **e** o tipo ligado)) | nenhum envio |
| `push` | canal ligado **e** aviso de cliente **e** tipo em `push_kinds()` **e** `push_enabled` **e** o tipo ligado | nenhum envio |
| `push`, mas a conta não tem aparelho | (as condições acima) | envio criado já `skipped` com `no_device` (US-060, cenário 9) |
| `whatsapp` | nunca nesta fatia | nenhum envio |

"O tipo ligado" é `waitlist_opening` para o aviso de vaga e sempre verdadeiro para os outros.

`private.push_kinds()` devolve `appointment_reminder`, `appointment_cancelled_by_establishment`
e `waitlist_opening` (Q1). "Horário confirmado" fica fora.

## O que o envio confere antes de mandar

`public.claim_notification_deliveries` (recriada, mesma assinatura) confere cada envio de
push na hora em que pega, nesta ordem, e marca `skipped` com o código quando algo não vale
mais (FR-004, FR-005, FR-035):

| Conferência | Código |
|---|---|
| o canal push foi desligado pela Horélia depois da entrega (research R15) | `not_configured` |
| a conta foi excluída (`profiles.deleted_at`) | `account_deleted` |
| `push_enabled` ou o tipo foi desligado depois da entrega | `preference_off` |
| lembrete de um horário que não está mais `confirmed` nem `attendance_confirmed` | `stale` |
| vaga de uma entrada que não está mais ativa ou já venceu | `stale` |
| o horário já começou (ou o dia da vaga acabou) | `expired` |
| a conta não tem aparelho agora | `no_device` |

O e-mail ganha só a conferência de preferência (`preference_off`) e a de conta excluída.

Cada item de push devolvido traz:

| Campo | Conteúdo |
|---|---|
| `delivery_id`, `channel`, `kind`, `audience`, `attempts` | como hoje, mais `attempts` (research R6) |
| `devices` | `[{ "device_id", "token" }]` dos aparelhos da conta |
| `push` | os dados curtos da notificação (abaixo) |
| `timezone` | o fuso do salão |

`to`, `payload` e `title` continuam para o e-mail e vêm nulos no push: o push nunca leva o
texto completo (Q7).

### Dados curtos do push (`private.push_data`)

Montados no banco a partir do aviso, sem serviço, profissional, endereço ou recado (Q7,
FR-003). Todos os instantes em UTC (FR-028).

| Campo | Exemplo | Tipos |
|---|---|---|
| `notification_id` | `"6f1c…"` | todos |
| `kind` | `"appointment_reminder"` | todos |
| `establishment_name` | `"Studio Bela Flor"` | todos |
| `timezone` | `"America/Sao_Paulo"` | todos |
| `starts_at` | `"2026-12-05T12:00:00Z"` | lembrete, cancelamento |
| `appointment_id` | `"9a2e…"` | lembrete, cancelamento |
| `ask_attendance` | `true` | lembrete |
| `local_date`, `period_label` | `"2026-12-05"`, `"de manhã"` | vaga |
| `expires_at` | o início do horário; para a vaga, o fim do dia dela no fuso do salão | todos |

A função de envio soma o `device_id` de cada aparelho (research R5).

## `public.finish_notification_delivery` (recriada)

Mesma assinatura. Códigos novos do push:

| Código | Situação |
|---|---|
| `fcm_unregistered` | final; a função de envio já esqueceu o aparelho; o envio conta como `sent` se outro aparelho recebeu |
| `fcm_invalid` | final (pedido recusado pelo Firebase por formato) |
| `fcm_auth` | repete com a espera crescente (chave errada ou vencida); vai ao Sentry |
| `fcm_429`, `fcm_5xx`, `timeout` | repete com a espera crescente |

`resend_4xx`, `fcm_unregistered` e `fcm_invalid` são finais na hora.

## Funções para os apps e para a função de envio

Contratos completos em [contracts/rpc-push.md](contracts/rpc-push.md).

| Função | Quem chama | Faz |
|---|---|---|
| `register_push_device(p_token, p_flavor, p_app_version)` | `authenticated` | grava ou move o aparelho, atualiza `last_seen_at`, devolve `device_id` |
| `unregister_push_device(p_device_id)` | `authenticated` | esquece o aparelho, só se for da conta |
| `get_notification_preferences()` | `authenticated` | recriada: devolve as quatro escolhas |
| `set_notification_preference(p_key, p_value)` | `authenticated` | muda uma chave (`waitlist_opening`, `push`, `email`) |
| `forget_push_device(p_device_id)` | `service_role` | esquece o aparelho que o Firebase disse não existir |

## Tarefas do `pg_cron`

| Nome | Agenda (UTC) | Chama |
|---|---|---|
| `push-purge-devices` | `41 4 * * *` | `private.purge_stale_push_devices()`: apaga aparelhos com `last_seen_at` há mais de 90 dias |

A guarda de 90 dias dos avisos e dos envios (spec 005) já cobre os envios de push (FR-039).

## Exclusão da conta (regra 12 da seção 7)

| Dado | Na exclusão | No resumo (`get_account_deletion_summary`) | Na cópia (`account_data_export`) |
|---|---|---|---|
| `push_devices` | apagados no trigger `profiles_erase_push_devices`, na mesma transação | `push_devices`: quantos recebem hoje | `push_devices`: `platform`, `app_flavor`, `created_at`, `last_seen_at`; **sem** `token` e sem `id` |
| preferências novas | apagadas com a linha (a spec 005 já apaga) | não entra | `notification_preferences` com as quatro escolhas |
| envios de push | apagados com os avisos dela (spec 005, em cascata) | não entra | não entra |

- `private.export_agenda_data` é recriada: a chave `reminder_lead` vira
  `notification_preferences` (com as quatro escolhas) e entra `push_devices`.
- `get_account_deletion_summary` é recriada com o campo `push_devices` (inteiro).
- O pgTAP prova as três coisas (FR-040) e que o `token` nunca sai na cópia (FR-045).

## O que fica no celular

| Dado | Onde | Some quando |
|---|---|---|
| `device_id` da conta logada | `shared_preferences` (`push.device_id`) | sair da conta, trocar de conta, excluir a conta, permissão retirada |
| estado da oferta (Q2) por conta | `shared_preferences` (`push.offer.<conta>`) | excluir a conta (spec 003, FR-030) |
| saída pendente | `shared_preferences` (`push.pending_token_delete`) | quando o app consegue apagar o código no Firebase |

Nenhum desses é segredo: o código do aparelho fica com o Firebase, no próprio celular.

## Nota da spec 007 (favoritos e avaliações, 01/12/2026)

- `profile_notification_preferences` ganha a coluna `review_invitation` (`boolean`, padrão
  `true`; "Como foi o atendimento" na CLI-62), depois das três desta spec e com as mesmas
  regras; `set_notification_preference` aceita a chave nova.
- `private.push_kinds()` passa a devolver também `review_invitation`, e "o tipo ligado"
  desse aviso é a chave `review_invitation`. Os dados curtos do push levam
  `expires_at = review_deadline`.
- A checagem do manifesto final (`tools/quality/check_android_permissions.sh`) aceita
  também `CAMERA`, para as fotos das avaliações (ADR-0035); continua recusando alarme exato
  e o id de anúncio, e a leitura de fotos do aparelho continua fora da lista.
