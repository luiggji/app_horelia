# Data model: favoritos e avaliações

Tabelas, tipos, colunas, funções internas, gatilhos e tarefas que a spec 007 acrescenta ou
muda. As decisões e o porquê estão em [research.md](research.md); o acesso de cada papel, em
[contracts/policies.md](contracts/policies.md); as funções chamadas pelos apps, em
[contracts/rpc-cliente.md](contracts/rpc-cliente.md) e
[contracts/rpc-salao-e-admin.md](contracts/rpc-salao-e-admin.md).

Convenções do `CLAUDE.md`, seção 7: tabelas e colunas em inglês e `snake_case`, PK `uuid`
com `gen_random_uuid()` (menos onde a chave natural já é única), `created_at` e `updated_at`
em toda tabela (trigger `private.set_updated_at`), tempo em `timestamptz`.

## Visão geral

| Peça | Nova ou mudada | Tem `establishment_id` | Para que serve |
|---|---|---|---|
| `public.favorites` | nova | não (dado da conta, FR-040) | os lugares que a conta guardou |
| `public.reviews` | nova | sim | a avaliação de um atendimento concluído |
| `public.review_photos` | nova | sim | até 3 fotos por avaliação |
| `public.review_photo_authorizations` | nova | sim | a declaração "Tenho autorização…", sem mudança |
| `public.establishment_ratings` | nova | sim (é a PK) | a nota do lugar: contagem, soma, barras e destaques |
| `public.review_replies` | nova | sim | a resposta do salão, uma por avaliação |
| `public.review_reports` | nova | sim | os pedidos de análise do salão e a decisão do admin |
| `public.store_review_prompts` | nova | não (dado da conta) | a última vez que o app pediu a nota da loja |
| `private.review_media_purges` | nova | não | arquivos de foto que precisam sair do armazenamento |
| `public.profile_notification_preferences` | 1 coluna nova | não | a chave "Como foi o atendimento" (CLI-62) |
| `public.notification_kind` | 2 valores novos | — | `review_invitation` e `review_replied` |
| bucket `review-media` | novo, privado | — | as fotos das avaliações; a leitura fecha sozinha quando a avaliação ou a foto sai do ar |
| `private.place_summary`, `public.get_public_place`, busca | recriadas | — | coração, nota e número de verdade |
| `private.appointment_json` | recriada | — | a avaliação dela no cartão de Anteriores (CLI-40) |
| funções de aviso da spec 005 e 006 | recriadas | — | os dois tipos novos |
| exclusão, resumo e cópia dos dados | ampliadas | — | regra 12 da seção 7 |

## Tipos novos (migration 1)

| Tipo | Valores | Uso |
|---|---|---|
| `public.review_status` | `published`, `replaced`, `cancelled_no_show`, `taken_down` | situação da avaliação |
| `public.review_highlight` | `service`, `punctuality`, `result`, `ambience`, `fair_price` | os destaques ("Atendimento", "Pontualidade", "Resultado", "Ambiente", "Preço justo"), na ordem da CLI-44 e do `ReviewPraise` do app |
| `public.review_report_reason` | `offensive`, `personal_data`, `advertising`, `inappropriate_photo`, `wrong_place`, `other`, `no_show_after_review` | motivo do pedido de análise (US-076, cenário 1); `no_show_after_review` é só da entrada que o sistema abre quando o salão marca "faltou" depois da avaliação publicada (decisão do dono, 02/12/2026), e o salão não pode escolhê-lo |
| `public.review_report_status` | `open`, `upheld`, `dismissed` | situação do pedido |
| `public.notification_kind` (+2) | `review_invitation`, `review_replied` | avisos novos (FR-036, FR-032) |

O `alter type public.notification_kind add value` fica sozinho na migration 1: um valor novo
de enum não pode ser usado na mesma transação em que nasce, e cada migration roda numa
transação (research R13).

O salão suspenso **não** é uma situação da avaliação: a leitura pública só mostra avaliações
de salões aprovados (FR-014), e a avaliação volta sozinha quando o salão volta.

## `public.favorites` (migration 2)

| Coluna | Tipo | Regra |
|---|---|---|
| `profile_id` | `uuid` not null → `profiles(id)` | a conta |
| `establishment_id` | `uuid` not null → `establishments(id)` | o lugar guardado (não é dono da linha) |
| `created_at` | `timestamptz` not null default `now()` | ordem da aba Favoritos (FR-004) |
| `updated_at` | `timestamptz` not null default `now()` | trigger `set_updated_at` |

- PK `(profile_id, establishment_id)`: um favorito por conta e lugar.
- Índice `favorites_profile_created_idx (profile_id, created_at desc)`.
- **Sem `deleted_at`**: tirar dos favoritos apaga a linha, como os aparelhos da spec 006.
  Não há história a guardar de um coração (research R1).
- **Sem `target_type`**: só lugares nesta fatia (resposta 7). A fatia que favoritar
  profissional cria a sua tabela ou a coluna, com migration própria.
- Limite de 500 por conta (`favorites_limit_reached`), conferido em `set_favorite`.
- RLS ligada, **sem política e sem GRANT** para `anon` e `authenticated`: lida e escrita só
  pelas funções (FR-040, FR-041).
- O lugar que deixa de ser público (suspenso, encerrado, não aprovado) **não** apaga o
  favorito; as leituras simplesmente não o devolvem (FR-006).

## `public.reviews` (migration 3)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id` | `uuid` not null → `establishments(id)` | o salão (RLS e isolamento) |
| `appointment_id` | `uuid` not null, **único** | FK composta `(establishment_id, appointment_id)` → `appointments`; uma avaliação por atendimento (FR-011) |
| `author_profile_id` | `uuid` → `profiles(id)`, **anulável** | a autora; `null` depois da exclusão da conta; nunca sai em leitura pública (FR-039) |
| `author_name` | `text` not null, 1 a 60 | nome congelado no envio: "Juliana M." (resposta 4); "Cliente da Horélia" depois da exclusão |
| `rating` | `smallint` not null, `check between 1 and 5` | nota do lugar |
| `highlights` | `public.review_highlight[]` not null default `'{}'` | sem repetição, no máximo 5 (`check`) |
| `body` | `text`, até 500 caracteres depois do `btrim`; vazio vira `null` | texto opcional |
| `service_names` | `text[]` not null | nomes dos serviços do atendimento, na ordem (US-072, cenário 13) |
| `niche_codes` | `text[]` not null | nichos dos serviços no envio, para os filtros da CLI-24 (FR-025) |
| `status` | `public.review_status` not null default `published` | |
| `published_at` | `timestamptz` not null default `now()` | data mostrada e ordem da lista |
| `replaced_by_review_id` | `uuid` → `reviews(id)` | a avaliação que a substituiu (resposta 2) |
| `status_changed_at` | `timestamptz` | quando saiu de `published` (substituída, falta, tirada do ar) |
| `taken_down_reason` | `text`, 10 a 300 | motivo do admin; par com `status = 'taken_down'` |
| `taken_down_by` | `uuid` → `profiles(id)` | o admin |
| `request_id` | `uuid` | idempotência do envio (toque duplo, regra 13); `null` depois da exclusão |
| `created_at`, `updated_at` | `timestamptz` | |

Restrições e índices:

- `reviews_one_live_per_author`: índice único parcial `(establishment_id, author_profile_id)`
  `where status = 'published' and author_profile_id is not null` — no máximo uma avaliação no
  ar por conta e salão (FR-011).
- `reviews_request_key`: único `(author_profile_id, request_id)`.
- `reviews_public_idx (establishment_id, published_at desc, id) where status = 'published'`.
- `reviews_author_idx (author_profile_id)`.
- `check ((status = 'taken_down') = (taken_down_reason is not null))`.
- `check ((status = 'replaced') = (replaced_by_review_id is not null))`.

Gatilhos:

| Gatilho | Quando | Faz |
|---|---|---|
| `reviews_guard_change` (before update) | sempre | recusa mudar `establishment_id`, `appointment_id`, `rating`, `highlights`, `body`, `service_names`, `niche_codes`, `published_at` (`frozen_column`): não há edição (resposta 2); só a exclusão da conta muda `author_name`, `author_profile_id` e `request_id`; transições de `status` só as da tabela abaixo (`invalid_status_transition`) |
| `reviews_refresh_rating` (after insert, update de `status`, delete) | cada mudança que mexe no "no ar" | `private.refresh_establishment_rating(establishment_id)` na mesma transação (FR-021, FR-027) |
| `reviews_audit` (after insert, update, delete) | sempre | linha no `audit_log` com a situação, a nota, o motivo e o papel (`set_audit_context`); **sem** o texto nem o nome da autora (FR-035; `CLAUDE.md`, seção 7, regra 9) |
| `reviews_enqueue_photo_purge` (after update de `status` para `replaced`) | substituída | apaga as linhas de `review_photos` dela e põe os arquivos na fila (research R12) |

Transições de `status`:

| De → para | Quem | Quando |
|---|---|---|
| `published` → `replaced` | `submit_review` | a mesma conta avalia outra visita no mesmo salão (resposta 2) |
| `published` → `cancelled_no_show` | gatilho da correção | o salão corrige o atendimento para "faltou" (FR-013) |
| `taken_down` → `cancelled_no_show` | gatilho da correção | idem, com a avaliação já tirada do ar |
| `cancelled_no_show` → `published` | gatilho da correção | o salão volta o atendimento para "concluído" e ela não tem outra no ar no salão (resposta P3 do dono ao plano, 01/12/2026) |
| `cancelled_no_show` → `replaced` | gatilho da correção | idem, mas ela já tem outra no ar |
| `published` → `taken_down` | `admin_take_down_review` | decisão do admin (FR-034) |
| `taken_down` → `published` | `admin_restore_review` | o admin devolve; se ela já tiver outra no ar, vai para `replaced` |

Apagar pela autora (FR-021) **apaga a linha** (com as fotos, a declaração e a resposta do
salão, por `on delete cascade`); os pedidos de análise ficam, com `review_id` nulo. O
`audit_log` guarda o evento sem o texto. É a exceção à exclusão lógica da seção 7, regra 6,
porque o que ela pediu foi tirar o que escreveu (research R2).

## `public.review_photos` (migration 3)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id` | `uuid` not null | FK composta `(establishment_id, review_id)` → `reviews` `on delete cascade` |
| `review_id` | `uuid` not null | |
| `position` | `smallint` not null, 1 a 3 | ordem; único `(review_id, position)` |
| `path` | `text` not null, **único** | `<uuid v4>.jpg` na raiz do bucket `review-media`; a versão pequena é `<mesmo>.sm.jpg` (`private.small_path`, da spec 004) |
| `width`, `height` | `int` not null, 1 a 2048 | |
| `byte_size` | `int` not null, 1 a 5.242.880 | |
| `taken_down_at` | `timestamptz` | foto tirada do ar sozinha (FR-034) |
| `taken_down_reason` | `text`, 10 a 300 | par com `taken_down_at` |
| `created_at`, `updated_at` | `timestamptz` | |

- O nome do arquivo não leva o id da conta nem do salão: o endereço é público (bucket
  público com nome não adivinhável, como o `catalog-media` da spec 004, FR-038) e não pode
  revelar a autora (FR-039).
- `review_photos_purge` (after delete): põe `path` e a versão pequena na fila
  `private.review_media_purges`, nos dois buckets.
- A descrição para leitor de tela não é guardada: o app monta "Foto 1 de 2 da avaliação de
  Lívia" na hora (US-073, cenário 5).

## `public.review_photo_authorizations` (migration 3)

Uma linha por avaliação com foto, só inserida por `submit_review`.

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id` | `uuid` not null | FK composta → `reviews` `on delete cascade` |
| `review_id` | `uuid` not null, **único** | |
| `declared_by` | `uuid` not null → `profiles(id)` | a autora |
| `statement_version` | `text` not null, 1 a 20 | versão do texto da declaração (`review-photos-1`) |
| `photo_count` | `smallint` not null, 1 a 3 | quantas fotos a declaração cobriu |
| `declared_at` | `timestamptz` not null default `now()` | |
| `created_at`, `updated_at` | `timestamptz` | |

- Gatilho `review_photo_authorizations_refuse_change`: `update` recusado (`frozen_column`),
  como `photo_authorizations` da spec 004 (constitution VII; ADR-0028). `delete` só por
  cascata (avaliação apagada) ou pela exclusão da conta.

## `public.establishment_ratings` (migration 3)

A nota do lugar, recalculada na mesma transação de cada mudança (FR-027, FR-028). Fica fora
de `establishments` porque a dona edita a linha do salão direto (spec 001), e a nota não pode
ser editável por ela (research R6).

| Coluna | Tipo | Regra |
|---|---|---|
| `establishment_id` | `uuid` PK → `establishments(id)` | |
| `live_count` | `int` not null default 0 | avaliações `published` |
| `rating_sum` | `int` not null default 0 | soma das notas no ar |
| `star_counts` | `int[]` not null default `'{0,0,0,0,0}'` | quantas de 5, 4, 3, 2 e 1, nessa ordem |
| `highlight_counts` | `jsonb` not null default `'{}'` | `{"punctuality": 32, …}` só das no ar (FR-026a) |
| `average` | `numeric(2,1)` gerada: `round(rating_sum::numeric / nullif(live_count, 0), 1)` | |
| `created_at`, `updated_at` | `timestamptz` | |

- `private.refresh_establishment_rating(p_establishment_id)` recontando as avaliações
  `published` do salão (o volume do beta permite recontar tudo; research R6) e fazendo
  `insert … on conflict do update`.
- `private.public_rating(p_establishment_id)` devolve `{average, count, star_counts,
  top_highlights}` **só com `live_count >= 3`** (resposta 5); com menos, `average`,
  `star_counts` e `top_highlights` vêm nulos e `count` vem 0. `top_highlights` são os três
  destaques com mais marcas, desempate pela ordem do tipo, só os com pelo menos 1 marca.
- RLS ligada, sem política e sem GRANT: lida só pelas leituras públicas e do salão.

## `public.review_replies` (migration 6)

| Coluna | Tipo | Regra |
|---|---|---|
| `review_id` | `uuid` PK | FK composta `(establishment_id, review_id)` → `reviews` `on delete cascade` |
| `establishment_id` | `uuid` not null | |
| `body` | `text` not null, 1 a 500 depois do `btrim` | |
| `written_by` | `uuid` not null → `profiles(id)` | quem publicou ou editou por último (dona ou gerência) |
| `created_at`, `updated_at` | `timestamptz` | "editada" quando diferentes |

- Uma resposta por avaliação pela própria PK (US-075, cenário 5).
- Apagar a resposta apaga a linha; `review_replies_audit` grava publicar, editar e apagar no
  `audit_log` com o texto antigo e o novo (é texto do salão, não dado pessoal) e o papel
  (FR-030; US-075, cenário 3).
- Na exclusão da conta da autora a resposta sai do ar (FR-043, decisão do dono de
  02/12/2026): a visibilidade vem de `reviews.author_profile_id`, que a exclusão zera na mesma
  transação, então nenhuma leitura pública nem a da autora a traz, e a equipe a recebe com
  `public: false` e `not_public_reason: "author_account_deleted"`; resposta escrita ou editada
  depois disso também nunca é pública. Antes da primeira resposta, a equipe já sabe disso
  pelo campo `author_account_deleted` da avaliação (migration `20261202140000`, nota 5.6 da
  revisão da segunda leva), para o painel não prometer um aviso que não sai. Na exclusão da conta de quem escreveu, `written_by`
  segue apontando para o perfil anonimizado (ADR-0027).

## `public.review_reports` (migration 6)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id` | `uuid` not null → `establishments(id)` | |
| `review_id` | `uuid` → `reviews(id)` `on delete set null` | a avaliação; nula se a autora apagou |
| `reason` | `public.review_report_reason` not null | |
| `note` | `text`, até 300 | obrigatório com `other` (`check`) |
| `requested_by` | `uuid` → `profiles(id)` | dona ou gerência; nulo só na entrada do sistema (`no_show_after_review`, sem nota): `check review_reports_system_pair` |
| `status` | `public.review_report_status` not null default `open` | |
| `decided_by` | `uuid` → `profiles(id)` | o admin |
| `decided_at` | `timestamptz` | par com `status <> 'open'` |
| `decision_reason` | `text`, 10 a 300 | par com `status <> 'open'`; as funções do admin recusam antes do `check`: `reason_required`, `reason_too_short`, `reason_too_long` (`private.review_moderation_reason`, migration `20261202140000`) |
| `created_at`, `updated_at` | `timestamptz` | `created_at` é o "quando pediu"; vai para o salão em `report.created_at` de `list_salon_reviews` ("Pedido de <data>") |

- `review_reports_one_open`: índice único parcial `(review_id, (requested_by is null)) where
  status = 'open'`: um pedido aberto do salão por avaliação (US-076, cenário 5) e uma entrada
  aberta do sistema, que podem estar abertos juntos.
- `review_reports_audit`: pedido e decisão no `audit_log` (FR-035). As linhas da entrada do
  sistema vão sem `establishment_id` (só o admin lê), abertas e fechadas como `system` e
  decididas pelo admin como `platform_admin`: o salão nunca vê a entrada.
- Entrada do sistema: quando o salão marca "faltou" (`completed → no_show`) e a avaliação
  estava `published`, o gatilho `appointments_review_effects` (recriado nesta migration 6) abre
  uma entrada `no_show_after_review`, sem nota e sem autor; a correção para "concluído" a
  fecha como `dismissed`, sem `decided_by`, com o motivo do sistema. Sem aviso, nada para a
  cliente nem para outro salão. O admin só a recusa (`admin_dismiss_review_report`);
  `uphold_open_report` a ignora.
- Depois de uma recusa (`dismissed`) de um pedido do salão sobre uma avaliação,
  `request_review_analysis` recusa a mesma avaliação com `report_already_decided`.
- Quando a autora apaga a avaliação com um pedido aberto, o pedido fecha como `dismissed`
  com o motivo do sistema "A autora apagou a avaliação": gatilho `reviews_close_open_report`
  (before delete em `reviews`), criado nesta migration 6, porque `delete_my_review` nasce na
  migration 3, antes da tabela de pedidos.

## `public.store_review_prompts` (migration 8)

| Coluna | Tipo | Regra |
|---|---|---|
| `profile_id` | `uuid` PK → `profiles(id)` | |
| `last_prompted_at` | `timestamptz` not null | a última vez que o app chamou o quadro da loja (FR-037) |
| `created_at`, `updated_at` | `timestamptz` | |

RLS ligada, sem política e sem GRANT; escrita só por `claim_store_review_prompt`.

## `private.review_media_purges` (migration 3)

Fila dos arquivos que o servidor apaga do armazenamento pela Edge Function `account-cleanup`
(research R12). Nasce na migration 3, junto das fotos e dos gatilhos que a alimentam (apagar,
substituir); as funções da `service_role` que a esvaziam, a tarefa diária e o
`kick_account_cleanup` entram na migration 8.

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `bucket` | `text` not null, `check (bucket = 'review-media')` | |
| `name` | `text` not null | caminho do arquivo; único `(bucket, name)` |
| `reason` | `text` not null, `check in ('deleted', 'replaced', 'account_deleted', 'orphan', 'no_show_expired')` | sem dado pessoal |
| `attempts` | `smallint` not null default 0 | |
| `next_attempt_at` | `timestamptz` not null default `now()` | espera de `private.cleanup_backoff` (spec 003) |
| `done_at` | `timestamptz` | apagado do armazenamento |
| `failed_at` | `timestamptz` | desistida (migration `20261202140000`): a Edge Function disse `invalid_item`, ou o próprio arquivo falhou 20 vezes (`private.review_media_purge_max_file_failures`, cerca de 16 dias de espera). `check (done_at is null or failed_at is null)` |
| `file_failures` | `smallint` not null default 0 | falhas do próprio arquivo: `invalid_item` e `storage_4xx` (menos 401, 403, 404 e 429). Falha geral do Storage (`storage_auth`, `storage_429`, `storage_5xx`, `storage_network`), tentativa sem resposta e código desconhecido não contam |
| `last_error_code` | `text`, `^[a-z0-9_]{1,40}$` | o último código |
| `created_at`, `updated_at` | `timestamptz` | |

Linhas feitas há mais de 30 dias saem na tarefa diária. Linha desistida nunca sai: não volta
a ser pega, não acorda a Edge Function, o nome segue ocupado e o admin a vê e a devolve à fila
(`admin_list_failed_review_media_purges`, `admin_requeue_review_media_purge`, com motivo e
histórico; nota 1.2 da revisão da segunda leva e achado 3 da revisão do lote de ajustes). Um
"apagou" que chega depois ainda a marca como feita. Como a falha geral do Storage não conta, a
foto de uma conta excluída nunca é abandonada porque o Storage ou a função ficou fora do ar.

## Coluna nova em `public.profile_notification_preferences` (migration 7)

| Coluna | Tipo | Padrão | Chave da CLI-62 |
|---|---|---|---|
| `review_invitation` | `boolean` not null | `true` | "Como foi o atendimento" (FR-036) |

A coluna entra depois das três da spec 006 (`waitlist_opening`, `push_enabled`,
`email_enabled`) e segue as mesmas regras: conta sem linha usa o padrão; mudada por
`set_notification_preference('review_invitation', …)`.

## Buckets (migration 3)

| Bucket | Público | Limite | Tipos | Quem escreve | Quem lê |
|---|---|---|---|---|---|
| `review-media` | não (privado; nome não adivinhável) | 5 MB | `image/jpeg` | a cliente, na própria conta (política abaixo) | pela política de leitura abaixo, decidida na hora por `public.can_read_review_media` |

Política de envio em `storage.objects` (`insert`, `authenticated`), por
`private.can_upload_review_media(name, metadata)`:

- `bucket_id = 'review-media'` e `name ~ '^<uuid v4>(\.sm)?\.jpg$'`;
- conta ativa e com cadastro completo (`assert_profile_active`, `profile_incomplete`);
- no máximo 18 arquivos da conta (`owner_id`) sem avaliação nas últimas 24 horas (3 fotos ×
  2 versões × 3 tentativas): freio de abuso, não regra de produto.

Política de leitura em `storage.objects` (`select`, `anon` e `authenticated`), por
`public.can_read_review_media(name, owner_id)` (em `public` porque `anon` não usa `private`;
responde só sim ou não sobre um nome), decisão do dono de 02/12/2026:

- qualquer pessoa, enquanto o arquivo (ou a versão pequena) é de uma avaliação pública agora:
  `published`, de salão aprovado, de conta não excluída e a foto não tirada do ar (a regra de
  `get_public_place_reviews`);
- a conta que enviou (envio em andamento e as avaliações dela);
- quem é ativo no salão da avaliação, enquanto ela está na lista do salão (`published` ou
  `taken_down`);
- o admin.

Quando a avaliação ou a foto sai do ar por qualquer motivo, a leitura fecha na hora: nada se
move e não existe outro bucket. Os apps leem a foto com a chave pública e não usam endereço
assinado (um endereço assinado emitido com a foto no ar valeria depois da retirada). Não há
política de `update` nem de `delete`: apagar de verdade é da fila `private.review_media_purges`,
esvaziada pela `service_role` (`claim_review_media_purges` e `finish_review_media_purge`).

## Funções internas novas

| Função | Faz |
|---|---|
| `private.review_deadline(p_appointment public.appointments)` | fim do 30º dia depois do dia do atendimento, no fuso do salão: `local_day_start(local_date(starts_at, tz) + 31, tz)` (FR-010; Edge Case "Fuso") |
| `private.review_eligibility(p_appointment_id uuid, p_profile_id uuid, p_now timestamptz)` | devolve `ok` ou o código: `not_found` (não existe ou não é dela), `review_not_allowed` (não concluído, salão encerrado), `review_window_closed`, `review_already_exists` |
| `private.review_author_name(p_profile_id uuid)` | "Juliana M.": primeiro nome e a inicial do último sobrenome com ponto; só o primeiro nome se não houver sobrenome (resposta 4) |
| `private.refresh_establishment_rating(p_establishment_id uuid)` | recalcula `establishment_ratings` |
| `private.public_rating(p_establishment_id uuid)` | a nota pública com a regra das 3 avaliações |
| `private.review_json(p_review public.reviews, p_audience text)` | a avaliação para `public`, `author` ou `salon`; `public` e `salon` nunca trazem `author_profile_id` |
| `private.can_upload_review_media(text, jsonb)` | política do bucket |
| `private.schedule_review_invitation(p_appointment_id uuid, p_now timestamptz)` | agenda o "Como foi?" (research R13) |
| `private.erase_reviews_of_profile()` | gatilho da exclusão (research R15) |
| `private.export_review_data(p_profile_id uuid)` | parte da cópia dos dados |
| `private.purge_review_media_orphans(p_now timestamptz)` | tarefa diária: arquivos sem avaliação há mais de 24 horas e fotos de avaliações canceladas pela falta depois dos 7 dias de correção |

## Funções da spec 004, 005 e 006 recriadas

| Função | Origem | O que muda |
|---|---|---|
| `private.place_summary` | spec 005 (M13) | `rating` e `review_count` de `public_rating`; `is_favorite` da conta logada (falso para convidada) |
| `private.place_summary_without_agenda` | spec 004 | idem (a soma fica num lugar só, research R7) |
| `public.get_public_place` | spec 005 | a nota pública e `is_favorite` |
| `private.search_places_without_agenda` e `public.search_public_places` | spec 004 e 005 | parâmetro novo `p_min_rating`, ordem `best_rated` de verdade e o termo de nota na relevância (research R7); a assinatura muda: `drop` e `create`, com o GRANT de novo |
| `private.appointment_json` | spec 005 | `rating` e o objeto `review` (situação, nota, data, motivo de tirada do ar, data da substituta), `can_review` e `review_deadline` |
| `private.notification_text` | spec 005 | textos dos dois tipos novos |
| `private.deliver_notification` | spec 006 (M3) | `review_invitation` confere a avaliação e o prazo antes de entregar; `review_replied` só na lista; a chave nova no "tipo ligado" |
| `private.push_kinds`, `private.push_data` | spec 006 (M3) | `review_invitation` entra no push, com `appointment_id` e `expires_at` no fim do prazo |
| `public.claim_notification_deliveries` | spec 006 (M3) | conferência `stale` do convite (já avaliado, falta, fora do prazo) |
| `public.get_notification_preferences`, `public.set_notification_preference` | spec 006 (M2) | a chave `review_invitation` |
| `private.kick_account_cleanup` | spec 003 | chama a função também quando há arquivo na fila |
| `public.get_account_deletion_summary` | spec 006 (M4) | `live_reviews` e `review_photos` |
| `private.account_data_export` | spec 003 | partes `favorites` e `reviews` |

## Gatilhos em tabelas que já existem

| Gatilho | Tabela | Quando | Faz |
|---|---|---|---|
| `appointments_review_effects` (migration 4) | `appointments` | after update de `status` | `completed → no_show`: avaliação vai para `cancelled_no_show`, convite ainda não entregue cancelado (FR-013); `no_show → completed`: avaliação volta (resposta P3) |
| `appointments_schedule_review_invitation` (migration 7) | `appointments` | after update de `status` | `* → completed` (o salão marca, o fechamento automático, a volta de "faltou"): `private.schedule_review_invitation` (R13; resposta P2). Na volta de "faltou", o convite cancelado e ainda não entregue volta a `scheduled` pelo próprio `private.notify` da spec 005 (`on conflict (dedupe_key) … where status = 'cancelled'`); um convite já entregue não se repete |
| `profiles_erase_reviews` | `profiles` | after update de `deleted_at` (de nulo para preenchido) | `private.erase_reviews_of_profile()` na mesma transação da exclusão (FR-043) |

## Tarefas do `pg_cron`

| Nome | Quando | Faz |
|---|---|---|
| `reviews-purge-media` | `41 4 * * *` (diária, pelo `run_agenda_job` da spec 005, com trava) | `private.purge_review_media_orphans(now())` e limpa a fila feita há mais de 30 dias |
| `account-cleanup` (existente) | `*/10 * * * *` | o `kick_account_cleanup` recriado passa a chamar a função também quando há arquivo de avaliação vencido na fila |

## O que a exclusão da conta faz (FR-043, FR-044)

`private.erase_reviews_of_profile()`, no gatilho `profiles_erase_reviews`, na mesma transação
de `private.erase_account` (tudo ou nada, spec 003, FR-029):

| Dado | O que acontece |
|---|---|
| `favorites` | apagados |
| `reviews` da autora | `author_name = 'Cliente da Horélia'`, `author_profile_id = null`, `request_id = null`; situação, nota, destaques e texto ficam; a resposta do salão fica guardada, mas sai do ar (só a equipe a vê, marcada como não pública) |
| `review_photos` dessas avaliações | apagadas; os arquivos entram na fila com `account_deleted` e saem do armazenamento em até 24 horas (SC-008) |
| `review_photo_authorizations` | apagadas |
| `review_reports` sobre elas | ficam (registro do salão e da Horélia) |
| `store_review_prompts` | apagado |
| avisos `review_invitation` e `review_replied` | apagados com os outros avisos (gatilho da spec 005, sem mudança) |
| arquivos enviados e ainda sem avaliação | saem pela tarefa diária (`orphan`) |

A cópia dos dados (`private.export_review_data`, dentro de `private.account_data_export`)
traz, enquanto a conta existe: `favorites` (lugar e quando entrou) e `reviews` (salão, data,
situação, nota, destaques, texto, serviços, resposta do salão e a lista das fotos com a
ordem e a data, sem o arquivo), como a tabela da spec, "O que a exclusão da conta faz com cada
dado novo". O resumo da CLI-64 (`get_account_deletion_summary`) ganha `live_reviews` (as no ar
que ficam sem o nome) e `review_photos` (as fotos que serão apagadas).

Escrita depois da exclusão (`set_favorite`, `submit_review`, `delete_my_review`,
`claim_store_review_prompt`) é recusada com `account_deleted` por `assert_profile_active`.
