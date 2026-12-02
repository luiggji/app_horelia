# Contrato: funções do banco para o salão (Horélia Negócios) e para o admin

Mesmas regras de [rpc-cliente.md](rpc-cliente.md): `security definer`, `search_path = ''`,
GRANT explícito, recusas por código. Quem é do salão é conferido por
`private.require_salon_member` (spec 005), que responde `forbidden` para quem não tem o papel;
um id de avaliação de outro salão responde `not_found`, igual a um id que não existe, para não
deixar sondar (princípio I).

## Salão

### `public.list_salon_reviews(p_establishment_id uuid, p_filter text default 'all', p_cursor text default null, p_limit int default 20) → jsonb`

`authenticated`; dona, gerência e profissional (US-075, cenário 4). As avaliações do salão,
as mais novas primeiro (FR-029).

| Parâmetro | Valores |
|---|---|
| `p_filter` | `all` ou `unanswered` (no ar e sem resposta) |
| `p_cursor`, `p_limit` | como em `get_public_place_reviews` |

Mostra `published` e `taken_down` (com a decisão). Não mostra `replaced` nem
`cancelled_no_show` (fora da nota e da conversa).

Resposta (`list_salon_reviews.json`, `list_salon_reviews.professional.json`):

```json
{
  "role": "owner",
  "can_reply": true,
  "summary": { "average": 4.9, "count": 128, "unanswered": 3, "public_threshold": 3 },
  "reviews": [
    {
      "id": "…",
      "author_name": "Juliana M.",
      "initials": "JM",
      "published_at": "…",
      "service_names": ["Manicure em gel"],
      "rating": 5,
      "highlights": ["punctuality"],
      "body": "…",
      "photos": [ { "id": "…", "path": "<uuid>.jpg", "small_path": "<uuid>.sm.jpg", "width": 1536, "height": 2048, "taken_down": false } ],
      "status": "published",
      "taken_down_reason": null,
      "reply": { "body": "…", "updated_at": "…", "edited": false, "public": true, "not_public_reason": null },
      "author_account_deleted": false,
      "report": { "id": "…", "status": "open", "reason": "offensive", "decision_reason": null, "decided_at": null, "created_at": "…" }
    }
  ],
  "next_cursor": null
}
```

- `can_reply` é verdadeiro só para dona e gerência (resposta 6). A profissional recebe a lista
  sem `report` (o pedido é assunto da dona e da gerência).
- `reply.public` é falso, com `not_public_reason: "author_account_deleted"`, quando a conta da
  autora foi excluída: a resposta não sai em nenhuma leitura pública (decisão do dono,
  02/12/2026). `report` nunca é a entrada do sistema (`no_show_after_review`).
- `report.created_at` é a data do pedido do salão ("Pedido de <data>"; migration
  `20261202140000`); continua a mesma depois da decisão.
- `author_account_deleted` (dona, gerência e profissional; nunca nas leituras públicas nem na
  da autora) diz, antes da primeira resposta, que a conta da autora foi excluída: a resposta
  que o salão escrever não vai ao ar e ninguém é avisado (nota 5.6 da revisão da segunda
  leva). É o mesmo fato de `reply.not_public_reason: "author_account_deleted"`. O painel não
  promete "A cliente recebe um aviso" quando é `true`.
- `summary.average` segue a regra das 3 avaliações; `count` e `unanswered` vêm sempre, para a
  dona entender por que a nota ainda não aparece para as clientes.
- `path` e `small_path` são nomes no bucket privado `review-media`, não endereços: o app lê
  o arquivo em `/storage/v1/object/authenticated/review-media/<nome>` com a chave publicável e
  a sessão de quem entrou (nunca endereço assinado). `taken_down` marca a foto tirada do ar,
  que o salão ainda vê como marcada.
- Nunca traz `author_profile_id`, e-mail ou celular da autora (FR-009 vale para favoritos; aqui
  vale o mesmo cuidado do FR-023).

Recusas: `forbidden` (sem papel no salão), `invalid_filter`.

### `public.save_review_reply(p_review_id uuid, p_body text) → jsonb`

`authenticated`; dona e gerência (FR-030). Publica ou edita a resposta (uma por avaliação).
Idempotente: o mesmo texto de novo não muda nada (toque duplo, regra 13).

| Passo | Regra | Recusa |
|---|---|---|
| 1 | a avaliação existe e é do salão em que ela é dona ou gerente | `not_found`, `forbidden` |
| 2 | a avaliação está `published` | `review_not_published` |
| 3 | texto de 1 a 500 depois do `btrim` | `invalid_request` |
| 4 | `insert … on conflict (review_id) do update` com `written_by` | — |
| 5 | primeira publicação e autora com conta: aviso `review_replied` com `dedupe_key = 'review_replied:<review_id>'` (uma vez por avaliação; edição não avisa de novo, FR-032) | — |

Resposta (`save_review_reply.json`, `save_review_reply.refusal.review_not_published.json`): a
avaliação no formato do salão. Numa avaliação de autora com a conta excluída, a resposta é
salva com `reply.public: false` e `not_public_reason: "author_account_deleted"`, a avaliação
vem com `author_account_deleted: true`, e ninguém é avisado (nem na primeira publicação). Não
há recusa nesse caso: a equipe segue vendo a resposta, marcada como não pública.

### `public.delete_review_reply(p_review_id uuid) → jsonb`

`authenticated`; dona e gerência. Apaga a resposta; o `audit_log` guarda (US-075, cenário 3).
Sem resposta, não faz nada e responde igual. Recusas: `not_found`, `forbidden`.
Resposta (`delete_review_reply.json`).

### `public.request_review_analysis(p_review_id uuid, p_reason public.review_report_reason, p_note text default null) → jsonb`

`authenticated`; dona e gerência (FR-033). Cria o pedido; com um aberto, devolve o aberto
(US-076, cenário 5). A avaliação continua no ar.

| Passo | Regra | Recusa |
|---|---|---|
| 1 | a avaliação existe e é do salão | `not_found`, `forbidden` |
| 2 | a avaliação está `published` | `review_not_published` |
| 3 | `other` pede `p_note` de 10 a 300 caracteres; nos outros, nota opcional até 300; `no_show_after_review` é só do sistema | `invalid_request` |
| 4 | pedido aberto do salão já existe | devolve o aberto, sem erro |
| 5 | um pedido do salão sobre a mesma avaliação já foi recusado (`dismissed`); avaliação nova que a substituiu é outra e pode ser pedida | `report_already_decided` |

Resposta (`request_review_analysis.json`): `{ "report": { "id", "status", "reason", "created_at" } }`.

O salão vê a decisão pelo campo `report` de `list_salon_reviews` (US-076, cenários 2 e 4).

## Admin (linha de comando no beta)

`authenticated` com `private.is_platform_admin()`, como os `admin_*` da spec 004; recusa
`forbidden` para os outros. Chamadas pela ferramenta `tools/catalog_import` (spec 004), que
entra com código por e-mail e a chave publicável, nunca com chave secreta. Todo motivo passa
por `private.review_moderation_reason` (migration `20261202140000`): a regra de
`private.moderation_reason` da spec 004 (`reason_required`, `reason_too_short` abaixo de 10) e
mais o teto de 300 caracteres, contados como o banco conta (`char_length`; um emoji é um
caractere), com `reason_too_long`. O motivo é conferido antes do id, como já era. O catálogo
da spec 004 segue sem teto. A ferramenta deve contar caracteres (runes), não unidades UTF-16.

| Função | Faz |
|---|---|
| `admin_list_review_reports(p_status public.review_report_status default 'open')` | pedidos com o salão, o motivo, `source` (`salon` ou `system`: a entrada `no_show_after_review`, sem nota, que o sistema abre quando o salão marca "faltou" depois da avaliação publicada e fecha sozinho na correção), a nota, a avaliação (texto e fotos) e a data |
| `admin_take_down_review(p_review_id uuid, p_reason text)` | `published → taken_down`; fecha o pedido aberto como `upheld` com o mesmo motivo; nota recalculada |
| `admin_restore_review(p_review_id uuid)` | `taken_down → published` (ou `replaced`, se ela já tiver outra no ar); a decisão do pedido fica |
| `admin_take_down_review_photo(p_photo_id uuid, p_reason text)` | marca a foto; fecha o pedido aberto do salão como `upheld` (a entrada do sistema não); a regra de leitura do bucket privado fecha as duas versões na hora, nada se move |
| `admin_restore_review_photo(p_photo_id uuid)` | desmarca; a leitura volta |
| `admin_dismiss_review_report(p_report_id uuid, p_reason text)` | pedido ou entrada do sistema `open → dismissed`; a avaliação fica como está (US-076, cenário 4); depois disso o salão não pede de novo sobre a mesma avaliação |

Comandos novos da ferramenta (README da `tools/catalog_import`):

```bash
fvm dart run bin/catalog.dart reviews --env <env> [--status open|upheld|dismissed]
fvm dart run bin/catalog.dart takedown --env <env> --review <id> --reason "<texto>"
fvm dart run bin/catalog.dart takedown --env <env> --review-photo <id> --reason "<texto>"
fvm dart run bin/catalog.dart restore --env <env> (--review <id> | --review-photo <id>)
fvm dart run bin/catalog.dart dismiss --env <env> --report <id> --reason "<texto>"
```

A autora vê o motivo no cartão de Anteriores (FR-020); a ferramenta não manda aviso: o cartão
basta nesta fatia (nenhum tipo de aviso novo para isso foi aprovado).

## Funções só para a `service_role` (Edge Function `account-cleanup`)

| Função | Faz |
|---|---|
| `public.claim_review_media_purges(p_limit int default 50) → table (purge_id uuid, bucket text, name text)` | pega os arquivos vencidos da fila, `for update skip locked`, soma uma tentativa e empurra `next_attempt_at`; nunca entrega linha desistida (`failed_at`) |
| `public.finish_review_media_purge(p_purge_id uuid, p_ok boolean, p_error_code text default null)` | `done_at` quando apagou (arquivo que já não existe conta como apagado, também depois de desistida); senão guarda o código curto e segue esperando. Falha do próprio arquivo (`invalid_item`, `storage_4xx` menos 401, 403, 404 e 429) soma em `file_failures`; `invalid_item` ou a 20ª falha do arquivo marcam `failed_at`. Falha geral do Storage e código desconhecido não contam |

A fila tem fim (migration `20261202140000`; nota 1.2 da revisão da segunda leva e achado 3
da revisão do lote de ajustes). A Edge Function continua mandando o que já manda, sem
parâmetro novo:

| O que aconteceu (Edge Function `account-cleanup`, `handler.ts`) | `p_error_code` | Conta para desistir? |
|---|---|---|
| a linha não passa na validação (zod) | `invalid_item` | desiste na hora |
| Storage recusou o arquivo (4xx, ou 400 com outro `statusCode` no corpo) | `storage_400`, `storage_<4xx>` | sim, até 20 |
| chave errada ou vencida (401, 403, também dentro de um 400) | `storage_auth` | não |
| limite de pedidos (429, também dentro de um 400) | `storage_429` | não |
| Storage fora do ar (5xx, também dentro de um 400) | `storage_5xx` | não |
| rede ou tempo esgotado | `storage_network` | não |
| o `finish` não chegou ao banco | (nada chega) | não: só a tentativa do `claim` |

Linha desistida não acorda a função e não sai na limpeza de 30 dias. O admin vê e devolve:

| Função (admin, `authenticated` com `private.is_platform_admin()`) | Faz | Recusas |
|---|---|---|
| `admin_list_failed_review_media_purges() → jsonb` | as linhas desistidas, das mais antigas: `id`, `bucket`, `name` (o nome aleatório do bucket), `reason`, `attempts`, `file_failures`, `last_error_code`, `failed_at`, `created_at` | `forbidden` |
| `admin_requeue_review_media_purge(p_purge_id uuid, p_reason text) → jsonb` | devolve à fila, vencida agora, com `file_failures = 0` (as tentativas ficam, para a espera); histórico `review_media_purge.requeued` com o motivo e o código que tinha | `forbidden`, `reason_required`, `reason_too_short`, `reason_too_long`, `not_found`, `purge_not_failed` |

Resposta de `admin_requeue_review_media_purge`: `{ "id", "name", "failed": false, "next_attempt_at" }`.

`revoke` de `public`, `anon` e `authenticated`; `grant execute` só para `service_role`, como
`claim_account_cleanups` da spec 003.
