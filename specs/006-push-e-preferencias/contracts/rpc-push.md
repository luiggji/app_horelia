# Contrato: funções do banco da spec 006

Todas `security definer`, `set search_path = ''`, nomes qualificados e recusa como código
`snake_case` (ADR-0019). O app recebe a recusa como `ConflictFailure(code)`.
Tabelas em [data-model.md](../data-model.md).

## Para o app da cliente (`authenticated`)

### `public.register_push_device(p_token text, p_flavor text, p_app_version text default null) returns jsonb`

Chamada a cada abertura do app com conta logada e notificações permitidas, e logo depois de
entrar (FR-019, FR-022).

- Exige conta (`private.require_signed_in()`); conta excluída: `account_deleted`
  (`private.assert_profile_active`, FR-024).
- `p_token` vazio ou com mais de 4096 caracteres: `invalid_push_token`.
- `p_flavor` fora de `dev`, `stg`, `prod`: `invalid_push_flavor`.
- Grava com `insert ... on conflict (token) do update`:
  - mesmo código, mesma conta: atualiza `last_seen_at`, `app_version`, `app_flavor`; o `id`
    não muda;
  - mesmo código, outra conta: troca `profile_id` e gera `id` novo (o celular da conta
    anterior deixa de casar com o push dela, research R5).
  - **Desde a migration `20261205122710`** (auditoria antes do beta): mesmo código de outra
    conta **ativa** é recusado com `push_token_taken`; o app apaga o código no Firebase, pede
    um novo e registra de novo uma vez, e assim o celular sai da conta anterior (FR-019). Se a
    conta anterior foi excluída, o código passa para a nova conta como antes.
- Limite de 10 aparelhos por conta: passou, apaga o de `last_seen_at` mais antigo.
- Devolve `{ "device_id": "<uuid>" }`. Nunca devolve o código.

### `public.unregister_push_device(p_device_id uuid) returns void`

Chamada antes de "Sair da conta", quando a permissão some do celular e quando ela desliga
tudo no próprio aparelho.

- Exige conta. Apaga só se `profile_id` for o da conta; de outra conta ou inexistente: não
  faz nada e não diz nada (sem `not_found`, para não revelar aparelhos de outra conta).
- Conta excluída pode chamar (não devolve acesso a nada).

### `public.get_notification_preferences() returns jsonb` (recriada)

```json
{ "reminder_lead": "hours_24", "waitlist_opening": true, "push": true, "email": true }
```

Conta sem linha: os padrões da Q3.

### `public.set_notification_preference(p_key text, p_value boolean) returns jsonb`

Uma chave por chamada, para que dois aparelhos mudando chaves diferentes não apaguem a
escolha um do outro (FR-034).

- Exige conta ativa (`account_deleted`).
- `p_key` em `waitlist_opening`, `push`, `email`; outra: `invalid_preference_key`.
- `p_value` nulo: `invalid_preference_value`.
- Grava com `insert ... on conflict (profile_id) do update` só da coluna da chave.
- Devolve o mesmo objeto de `get_notification_preferences()`.
- Repetir o mesmo valor devolve o mesmo resultado (toque duplo seguro).

`public.save_notification_preferences(p_reminder_lead)` continua como está (CLI-46).

### `public.get_notification_channels()` (sem mudança)

Já devolve `push` (canal ligado pela Horélia). O app mostra "Notificação do app" só com
`push = true`, no Android e com o Firebase configurado no build (FR-030).

## Para a função de envio (`service_role`)

### `public.claim_notification_deliveries(p_limit int default 20) returns jsonb` (recriada)

Mesma assinatura e mesma ordem sorteada com `for update skip locked`. Mudanças:

- Para o push, confere a conta, as preferências, o aviso e o prazo antes de devolver
  ([data-model.md](../data-model.md#o-que-o-envio-confere-antes-de-mandar)).
- Item de push: `delivery_id`, `channel`, `kind`, `audience`, `attempts`, `timezone`,
  `devices` (`device_id` e `token`) e `push` (os dados curtos); `to`, `payload` e `title`
  nulos.
- Item de e-mail: como hoje, mais `attempts`, e a conferência de preferência.

### `public.finish_notification_delivery(p_delivery_id, p_status, p_provider_message_id, p_error_code)` (recriada)

Mesma assinatura; `fcm_unregistered` e `fcm_invalid` passam a ser finais na hora, como
`resend_4xx`. No push, `p_provider_message_id` guarda o nome da mensagem do Firebase do
primeiro aparelho que recebeu (até 200 caracteres).

### `public.forget_push_device(p_device_id uuid) returns void`

- Só `service_role`. Apaga o aparelho. Inexistente: não faz nada.
- Chamada quando o Firebase responde que o código não existe mais (FR-022).

## Internas (`private`, sem acesso pela API)

| Função | Faz |
|---|---|
| `push_kinds()` | os três tipos da Q1 |
| `push_data(p_notification public.notifications)` | os dados curtos do push (Q7), com `expires_at` |
| `notification_preferences_of(p_profile_id)` | as quatro escolhas com os padrões; usada pela entrega, pelo pegar e pela leitura |
| `purge_stale_push_devices(p_now)` | apaga aparelhos sem abrir o app há 90 dias; devolve quantos |
| `erase_push_devices_of_profile()` | trigger em `profiles` na exclusão da conta |

## Códigos de recusa novos

| Código | Quando | O que a tela faz |
|---|---|---|
| `invalid_push_token` | código do aparelho vazio ou grande demais | nada aparece; o registro tenta na próxima abertura (erro técnico no Sentry do app) |
| `invalid_push_flavor` | build com flavor desconhecido | idem |
| `invalid_preference_key` | chave desconhecida | a chave volta ao valor anterior com o aviso de erro (FR-034) |
| `invalid_preference_value` | valor nulo | idem |

Os códigos entram em `ConflictCodes` do `horelia_core`.
