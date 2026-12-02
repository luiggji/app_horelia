# Contrato: funções do banco para o app da cliente

Todas `security definer`, `set search_path = ''`, nomes qualificados, `revoke` de `public` e
GRANT explícito. Recusa de regra: `raise exception '<codigo>'`, que o app recebe como
`ConflictFailure(code)` (ADR-0019). `not_found` usa `errcode = 'P0002'` e `forbidden` usa
`42501`, como nas specs 003 e 005. Toda resposta de exemplo vira um arquivo em
`supabase/tests/fixtures/rpc/` gerado por `supabase/tests/fixtures/generate.sh` (os nomes estão
em cada função), e os testes de mapeamento do app leem esses arquivos.

Códigos novos (entram em `horelia_core`, `ConflictCodes`, com o texto no ARB):
`favorites_limit_reached`, `review_not_allowed`, `review_window_closed`,
`review_already_exists`, `photo_authorization_required`, `review_photo_invalid`,
`review_not_published`, `review_report_open`. Códigos que já existem e são reusados:
`not_found`, `forbidden`, `account_deleted`, `profile_incomplete`, `invalid_request`.

## Favoritos

### `public.set_favorite(p_establishment_id uuid, p_favorite boolean) → jsonb`

`authenticated`. Idempotente: guarda ou tira, e responde o estado final. É `set`, não
`toggle`, para o último toque vencer (FR-003; research R1).

| Passo | Regra | Recusa |
|---|---|---|
| 1 | conta ativa, cadastro completo | `account_deleted`, `profile_incomplete` |
| 2 | `p_favorite = true`: o lugar é público (aprovado e listado) | `not_found` |
| 3 | `p_favorite = true` e já tem 500 | `favorites_limit_reached` |
| 4 | `insert … on conflict do nothing` ou `delete` | — |

Resposta (`set_favorite.json`, `set_favorite.refusal.favorites_limit_reached.json`):

```json
{ "establishment_id": "…", "is_favorite": true, "favorited_at": "2026-12-02T14:03:00Z" }
```

Tirar (`p_favorite = false`) nunca recusa por lugar fora do ar: a cliente sempre consegue
tirar.

### `public.list_my_favorites(p_latitude double precision default null, p_longitude double precision default null, p_limit int default 20, p_offset int default 0) → jsonb`

`authenticated`. Os lugares guardados e públicos, o mais recente primeiro (FR-004), cada um
no formato do cartão da busca (`private.place_summary`, com a nota da regra das 3
avaliações, a distância quando houver localização e o próximo horário livre). A localização
segue a regra da spec 004 (só para a consulta, arredondada, nunca guardada).

Resposta (`list_my_favorites.json`):

```json
{ "total": 3, "places": [ { "id": "…", "name": "Studio Bela Flor", "rating": 4.9, "review_count": 128, "is_favorite": true, "next_free_slot": "…", "...": "…" } ] }
```

`total` conta só os públicos (o título "3 lugares", FR-004). Recusas: `account_deleted`,
`invalid_filter` (limite fora de 1 a 50, deslocamento negativo).

### Leituras que ganham `is_favorite`

`search_public_places`, `get_public_place` e `suggest_public_search` (os lugares) passam a
trazer `is_favorite` verdadeiro quando a conta logada guardou o lugar; para a convidada, sempre
falso. Sem mudança de forma além disso.

## Avaliar

### `public.get_review_context(p_appointment_id uuid) → jsonb`

`authenticated`. O que a CLI-44 precisa para abrir sozinha por link (regra 15): o salão, os
serviços e o estado de avaliar daquele atendimento. Nunca recusa por estado: responde o
estado, e a tela mostra o caso certo.

| `state` | Quando | A tela mostra |
|---|---|---|
| `can_review` | concluído, dela, no prazo, sem avaliação | a CLI-44 |
| `reviewed` | já tem avaliação (qualquer situação) | a avaliação dela, com "Apagar avaliação" (US-072, cenário 9) |
| `not_yet` | futuro, a confirmar pelo salão | "Você poderá avaliar depois do atendimento" (cenário 7) |
| `not_allowed` | cancelado, faltou, salão encerrado | estado claro com saída para Anteriores (cenário 7) |
| `window_closed` | concluído há mais de 30 dias, sem avaliação | "O prazo para avaliar este atendimento terminou" (cenário 11) |

Recusa: `not_found` quando o atendimento não existe ou não é dela (mesma resposta, para não
revelar ids, cenário 8); `account_deleted`.

Resposta (`get_review_context.json`, `get_review_context.reviewed.json`,
`get_review_context.refusal.not_found.json`):

```json
{
  "appointment_id": "…",
  "state": "can_review",
  "deadline": "2027-01-02T03:00:00Z",
  "place": { "id": "…", "name": "Studio Bela Flor", "logo": { "url": "…" }, "initials": "BF", "accent_color": "#B0457A", "timezone": "America/Sao_Paulo" },
  "services": ["Manicure em gel"],
  "review": null
}
```

Com `state = reviewed`, `review` traz a avaliação no formato `author` (abaixo).

### `public.submit_review(p_appointment_id uuid, p_rating int, p_highlights text[] default '{}', p_body text default null, p_photos jsonb default '[]', p_photos_authorized boolean default false, p_request_id uuid default null) → jsonb`

`authenticated`. Publica na hora (resposta 3). Trava o atendimento com `select … for update`,
a mesma trava da correção do salão, para que a correção para "faltou" e o envio nunca se
cruzem (Edge Cases; research R16).

| Passo | Regra | Recusa |
|---|---|---|
| 1 | conta ativa, cadastro completo | `account_deleted`, `profile_incomplete` |
| 2 | `p_request_id` já usado por ela | devolve a avaliação já criada (toque duplo, regra 13) |
| 3 | `private.review_eligibility` | `not_found`, `review_not_allowed`, `review_window_closed`, `review_already_exists` |
| 4 | nota de 1 a 5; destaques conhecidos, sem repetição; texto até 500 depois do `btrim` | `invalid_request` |
| 5 | fotos: no máximo 3; cada `path` no formato, existe no `review-media` com `owner_id` dela, a versão `.sm.jpg` também existe, ainda sem avaliação, JPEG até 5 MB, largura e altura de 1 a 2048 | `review_photo_invalid` |
| 6 | com foto e sem `p_photos_authorized` | `photo_authorization_required` |
| 7 | grava a avaliação com `author_name` de `review_author_name`, `service_names` e `niche_codes` do atendimento | — |
| 8 | outra avaliação dela no ar no mesmo salão vai para `replaced` com `replaced_by_review_id` (resposta 2) | — |
| 9 | grava as fotos e a declaração (`review-photos-1`) | — |
| 10 | cancela o "Como foi?" ainda não entregue daquele atendimento | — |
| 11 | a nota do salão é recalculada pelo gatilho, na mesma transação | — |

`p_photos`: `[{ "path": "<uuid>.jpg", "width": 1536, "height": 2048, "byte_size": 812345 }]`.
A ordem do vetor é a ordem das fotos.

Salão suspenso: aceita, e a avaliação fica fora da leitura pública até ele voltar (FR-014).

Resposta (`submit_review.json` e um arquivo por recusa:
`submit_review.refusal.review_window_closed.json`,
`submit_review.refusal.review_already_exists.json`,
`submit_review.refusal.photo_authorization_required.json`,
`submit_review.refusal.review_not_allowed.json`): a avaliação no formato `author`.

```json
{
  "id": "…",
  "appointment_id": "…",
  "status": "published",
  "rating": 5,
  "highlights": ["result", "punctuality"],
  "body": "Amei o resultado!",
  "author_name": "Lívia S.",
  "service_names": ["Manicure em gel"],
  "photos": [ { "id": "…", "path": "<uuid>.jpg", "small_path": "<uuid>.sm.jpg", "width": 1536, "height": 2048, "taken_down": false } ],
  "published_at": "2026-12-02T16:10:00Z",
  "replaced_review_id": "…",
  "taken_down_reason": null,
  "replaced_by_published_at": null,
  "reply": null,
  "store_prompt_eligible": true
}
```

As fotos vêm como caminho no bucket `review-media` (`path` e `small_path`), nunca como
endereço. O app monta o endereço autenticado, `<storage>/object/authenticated/review-media/<path>`,
e abre a foto com a chave publicável e a sessão (contracts/app.md). O mesmo vale para
`get_review_context` e `get_public_place_reviews`.

`store_prompt_eligible` é verdadeiro quando a nota é 4 ou 5 (o app ainda chama
`claim_store_review_prompt`, que decide o prazo de 3 meses).

### `public.delete_my_review(p_review_id uuid) → jsonb`

`authenticated`. Apaga a avaliação dela (FR-021), em qualquer situação. O pedido de análise
aberto fecha como `dismissed` (motivo do sistema) pelo gatilho `reviews_close_open_report`
da migration 6. As fotos vão para a fila do
armazenamento. A nota é recalculada. Se o atendimento ainda estiver no prazo, o cartão volta
a "Avaliar" (o `can_review` do `appointment_json` passa a verdadeiro).

Recusas: `not_found` (não existe ou não é dela), `account_deleted`.
Resposta (`delete_my_review.json`): `{ "appointment_id": "…", "can_review": true }`.

## Fotos

O app sobe cada foto direto no bucket `review-media` com o cliente do Supabase (sessão da
cliente), duas versões por foto, antes de chamar `submit_review` (FR-019):

| Versão | Caminho | Tamanho |
|---|---|---|
| grande | `<uuid v4>.jpg` | até 2048 px no lado maior, JPEG qualidade 82 |
| pequena | `<uuid v4>.sm.jpg` | até 800 px no lado maior, JPEG qualidade 80 |

O arquivo de origem segue as regras da spec 004 (Q8d): até 15 MB, em JPEG, PNG ou WebP. O
app converte para JPEG no aparelho antes de enviar (research R11). Arquivo maior ou formato
recusado não entra, com o motivo (US-073, cenário 4). A política do bucket confere o nome, o
tipo e o tamanho final.

## Avaliações do lugar (público)

### `public.get_public_place_reviews(p_establishment_id uuid, p_filter text default 'all', p_cursor text default null, p_limit int default 20) → jsonb`

`anon` e `authenticated` (FR-022). Só avaliações `published` de salões públicos; salão que não
é público responde `not_found`, como `get_public_place`.

| Parâmetro | Valores |
|---|---|
| `p_filter` | `all`, `photos` (com pelo menos uma foto no ar) ou o código de um nicho (`hair`, `nails`, …) presente em `niche_codes` |
| `p_cursor` | opaco: `<published_at em microssegundos>.<id>` do último item; `null` na primeira página |
| `p_limit` | 1 a 50; o app usa 20 |

Resposta (`get_public_place_reviews.json`, `get_public_place_reviews.few.json` com 2
avaliações, `get_public_place_reviews.empty.json`):

```json
{
  "summary": {
    "average": 4.9,
    "count": 128,
    "star_counts": [118, 7, 2, 1, 0],
    "top_highlights": [ { "code": "punctuality", "count": 32 }, { "code": "result", "count": 28 }, { "code": "service", "count": 25 } ],
    "total_live": 128
  },
  "filters": [ { "code": "all", "count": 128 }, { "code": "photos", "count": 40 }, { "code": "nails", "name": "Unhas", "count": 90 } ],
  "reviews": [
    {
      "id": "…",
      "author_name": "Juliana M.",
      "initials": "JM",
      "published_at": "2026-12-01T19:00:00Z",
      "service_names": ["Manicure em gel"],
      "rating": 5,
      "highlights": ["punctuality", "result"],
      "body": "…",
      "photos": [ { "path": "<uuid>.jpg", "small_path": "<uuid>.sm.jpg", "width": 1536, "height": 2048 } ],
      "reply": { "establishment_name": "Studio Bela Flor", "body": "Obrigada pelo carinho, Juliana!", "updated_at": "…", "edited": false }
    }
  ],
  "next_cursor": "…",
  "accent_color": "#B0457A",
  "timezone": "America/Sao_Paulo"
}
```

- Com menos de 3 no ar (resposta 5): `average`, `star_counts` e `top_highlights` nulos,
  `count` 0, `total_live` com o número real (para a lista e o título da aba).
- Nunca há `author_profile_id`, e-mail, celular, foto de perfil, profissional ou id do
  atendimento (FR-023, FR-039). Fotos tiradas do ar não saem.
- `filters` só traz os nichos que têm avaliação; o filtro sem resultado é tratado no app
  com "Ver todas" (FR-025).

## Cartões de Anteriores (CLI-40)

`private.appointment_json` (lido por `list_my_appointments` e `get_my_appointment`) troca o
`rating: null` da spec 005 por:

```json
{
  "rating": 5,
  "can_review": false,
  "review_deadline": "2027-01-02T03:00:00Z",
  "review": { "id": "…", "status": "published", "rating": 5, "published_at": "…", "taken_down_reason": null, "replaced_by_published_at": null }
}
```

| `review.status` | Cartão (FR-020) |
|---|---|
| `published` | "Você avaliou" com a nota |
| `replaced` | "Substituída pela sua avaliação de 2 de dez." (data de `replaced_by_published_at` no fuso do salão) |
| `taken_down` | "A sua avaliação foi tirada do ar" com o motivo |
| `cancelled_no_show` | nada de avaliação; o cartão segue "Não compareceu" |

`rating` só vem preenchido com `published`. `can_review` é decidido no banco (regra 17) e
substitui o `canReview` calculado hoje no app.

## Pedido de avaliação na loja

### `public.claim_store_review_prompt(p_review_id uuid) → boolean`

`authenticated`. Responde se o app pode chamar o quadro da loja agora (FR-037), e já marca a
vez quando responde `true` (o pedido conta como feito mesmo que o sistema não mostre nada,
US-077, cenário 4).

`true` só quando: a avaliação é dela, `published`, nota 4 ou 5, enviada há no máximo
10 minutos, e `store_review_prompts.last_prompted_at` é nulo ou anterior a `now() - interval
'3 months'`. Senão `false`, sem recusa. Conta excluída: `account_deleted`.

O app só chama no Android, num build com a loja ligada (`STORE_REVIEW_ENABLED` no
`config/<flavor>.json`), logo depois do envio (research R14).

Respostas: `claim_store_review_prompt.json` (`true`), `claim_store_review_prompt.false.json`.

## Avisos da cliente

Sem função nova: `list_my_notifications`, `mark_notification_read` e
`get_notification_preferences` da spec 005 e 006 passam a trazer os tipos e a chave novos
([avisos.md](avisos.md)). `set_notification_preference(p_key text, p_value boolean)` da spec
006 aceita `review_invitation`.
