# Contrato: RLS, GRANT e o que o pgTAP prova

Regras do `CLAUDE.md`, seção 7: toda tabela nasce na mesma migration com `enable row level
security`, as políticas e o GRANT explícito por papel. Aqui a escolha é a mais fechada: **as
tabelas novas não têm GRANT para `anon` nem `authenticated`**; tudo passa pelas funções do
[rpc-cliente.md](rpc-cliente.md) e do [rpc-salao-e-admin.md](rpc-salao-e-admin.md). Assim o
FR-041 (escrita só por RPC) e o FR-039 (leitura pública sem o id da autora) valem por
construção, sem depender de política de coluna.

## Tabelas

| Tabela | RLS | Políticas | `anon` | `authenticated` | `service_role` |
|---|---|---|---|---|---|
| `public.favorites` | ligada | nenhuma | nada | nada | padrão do Supabase |
| `public.reviews` | ligada | nenhuma | nada | nada | padrão |
| `public.review_photos` | ligada | nenhuma | nada | nada | padrão |
| `public.review_photo_authorizations` | ligada | nenhuma | nada | nada | padrão |
| `public.establishment_ratings` | ligada | nenhuma | nada | nada | padrão |
| `public.review_replies` | ligada | nenhuma | nada | nada | padrão |
| `public.review_reports` | ligada | nenhuma | nada | nada | padrão |
| `public.store_review_prompts` | ligada | nenhuma | nada | nada | padrão |
| `private.review_media_purges` | ligada | nenhuma | nada (esquema fora da API) | nada | padrão |

Por que nenhuma política de leitura: a leitura pública precisa esconder colunas
(`author_profile_id`) e linhas (salão suspenso, fora do ar); a do salão precisa do papel; a da
cliente precisa juntar o atendimento. Uma política por caso, mais o GRANT de colunas, seria
mais superfície para errar; as funções já existem para a forma de cada tela (constitution IX).

As guardas de `000_foundation` (spec 001) continuam valendo e são ampliadas para as tabelas
novas: RLS ligada, nenhum `insert`, `update` ou `delete` para os papéis da API, toda função
`security definer` com `search_path = ''`, `revoke` de `public` e `anon` onde não é pública.

## Funções

| Função | `anon` | `authenticated` | `service_role` |
|---|---|---|---|
| `set_favorite`, `list_my_favorites` | — | sim | — |
| `get_review_context`, `submit_review`, `delete_my_review`, `claim_store_review_prompt` | — | sim | — |
| `get_public_place_reviews` | sim | sim | — |
| `search_public_places`, `get_public_place`, `suggest_public_search` (recriadas) | sim | sim | — |
| `list_salon_reviews`, `save_review_reply`, `delete_review_reply`, `request_review_analysis` | — | sim (papel conferido dentro) | — |
| `admin_*` de avaliações | — | sim (`is_platform_admin` dentro) | — |
| `claim_review_media_purges`, `finish_review_media_purge` | — | — | sim |
| `private.*` novas | — | — | — (só chamadas por outras funções) |

## Storage

| Bucket | Operação | Papel | Regra |
|---|---|---|---|
| `review-media` | `insert` | `authenticated` | `private.can_upload_review_media(name, metadata)` (nome, conta ativa e completa, freio de 18 arquivos sem avaliação em 24 h) |
| `review-media` | `select` | `anon`, `authenticated` | `public.can_read_review_media(name, owner_id)`: avaliação pública agora (publicada, salão aprovado, conta não excluída, foto não tirada do ar), ou quem enviou, ou quem é ativo no salão enquanto a avaliação está `published` ou `taken_down`, ou o admin. O bucket é privado: a leitura fecha na hora em que a avaliação ou a foto sai do ar, sem mover arquivo |
| `review-media` | `update`, `delete` | nenhum | apagar de verdade é da fila `private.review_media_purges`, esvaziada pela `service_role` |

O `owner_id` do objeto (o Supabase grava `auth.uid()` no envio) é o que `submit_review` confere
para aceitar o arquivo como dela.

## O que o pgTAP prova

Cada arquivo nasce no mesmo commit da sua migration.

| Arquivo | Prova |
|---|---|
| `000_foundation` (ampliado) | as guardas valem para as tabelas e funções novas |
| `150_favorites.test.sql` | guardar, tirar, idempotência, limite de 500, lugar fora do ar some da lista e volta, conta excluída e cadastro incompleto recusados; **uma conta não lê nem muda os favoritos de outra; nenhum papel lê `favorites` direto; nenhuma leitura do salão ou pública diz quem favoritou** (FR-009, FR-040) |
| `151_review_submit.test.sql` | cada recusa de `review_eligibility` (futuro, a confirmar, cancelado, faltou, outra conta, inexistente, encerrado, 30 dias no fuso do salão com o relógio de teste, horário de verão), toque duplo pelo `request_id`, dois envios do mesmo atendimento, salão suspenso aceita e esconde, texto e destaques inválidos, nome "Juliana M." (SC-001) |
| `152_review_lifecycle.test.sql` | substituição pela visita nova (resposta 2), apagar pela autora (cascata, pedido fechado, "Avaliar" volta no prazo), correção para "faltou" e a volta para "concluído" (resposta P3), a correção e o envio disputando a trava, guarda de colunas congeladas e de transições |
| `153_review_photos.test.sql` | política do bucket (nome, conta, freio; a cliente não lê, não muda e não apaga objetos; o admin lê e apaga), `submit_review` recusa arquivo de outra conta, sem versão pequena, já usado, grande demais; declaração obrigatória e imutável; foto tirada do ar sai da leitura; fila de limpeza ao apagar e substituir |
| `154_public_reviews.test.sql` | leitura pública só das `published` de salões públicos; **nenhuma chave com o id da autora em nenhuma resposta pública** (busca recursiva nas chaves e nos valores pelo uuid da autora, FR-039); regra das 3 avaliações; barras, média e destaques; filtros por foto e nicho; páginas sem repetição com avaliação nova no meio; resposta do salão com a cor |
| `155_search_rating.test.sql` | `best_rated` com e sem nota (sem nota no fim), `p_min_rating` (sem nota não passa), termo de nota na relevância, plano pago não muda a ordem, `is_favorite` na busca e no perfil |
| `156_review_replies.test.sql` | dona e gerência publicam, editam e apagam; profissional lê e não responde; **o salão A não lê as avaliações internas nem responde as do salão B** (US-075, cenário 7); resposta só em `published`; um aviso só por avaliação; histórico no `audit_log` |
| `157_review_moderation.test.sql` | pedido de análise só por dona e gerência, um aberto do salão por avaliação, **o salão A não lê os pedidos do B**; admin tira do ar, devolve, tira uma foto, recusa o pedido; não admin recusado; histórico com quem, quando e motivo (FR-035); depois de uma recusa, `report_already_decided` na mesma avaliação (a nova que a substituiu pode); "faltou" depois da avaliação publicada abre a entrada do sistema, que só o admin lê (nem pelas funções nem pelo `audit_log` do salão), sem aviso, e fecha sozinha na correção |
| `158_review_notices.test.sql` | convite nasce ao concluir (manual, automático, volta de "faltou"), duas horas depois do fim com o silêncio, um por atendimento, cancelado por avaliação, falta e prazo; entrega e envios conferem a situação; chave `review_invitation` desliga e-mail e push e mantém a lista; `review_replied` só na lista; textos e dados curtos sem serviço no push |
| `159_review_account_effects.test.sql` | exclusão: favoritos apagados, avaliações com "Cliente da Horélia" e sem `author_profile_id`, fotos e declarações apagadas e na fila, pedidos ficam, `store_review_prompts` apagado; a resposta do salão sai de toda leitura pública e a equipe a vê marcada como não pública, também quando escrita ou editada depois; resumo com `live_reviews` e `review_photos`; cópia com `favorites` e `reviews`; escrita depois da exclusão recusada com `account_deleted`; `claim_store_review_prompt` (nota, 10 minutos, 3 meses) (SC-008) |
| `160_review_follow_ups.test.sql` | seguimento (migration `20261202140000`): `report.created_at` do pedido do salão em `list_salon_reviews`, a entrada do sistema fora; motivo do admin acima de 300 recusado com `reason_too_long` (emoji conta como um caractere; catálogo da 004 sem teto); fila de arquivos com fim (`invalid_item` ou 20ª falha do próprio arquivo → `failed_at`; falha geral do Storage e código desconhecido não contam; linha desistida não volta, não acorda a função, nome segue ocupado, fica depois da limpeza de 30 dias; o admin lista e devolve, com motivo e histórico, e quem não é admin recebe `forbidden`); `author_account_deleted` antes da primeira resposta e resposta salva como não pública, sem aviso, fora das leituras públicas e da autora; donos, `security definer`, `search_path` e GRANT das funções recriadas |
| `070_isolation` (ampliado) | as tabelas com `establishment_id` entram na varredura de isolamento entre salões |
| `128_notifications`, `131_account_and_closing`, `093_account_cleanup` (ampliados) | os tipos novos na entrega; o resumo e a cópia; o `kick_account_cleanup` com a fila de fotos |
