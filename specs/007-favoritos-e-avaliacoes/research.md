# Research: favoritos e avaliações

Decisões técnicas do plano, cada uma com o porquê e o que foi descartado. As decisões de
produto estão na spec (respostas do dono de 01/12/2026) e nas respostas P1 a P3 ao plano, todas
na opção A ([plan.md](plan.md#respostas-do-dono-ao-plano-01122026)).

## R1. Favoritos: uma tabela da conta e um `set`, não um `toggle`

- **Decision**: `public.favorites (profile_id, establishment_id)` com PK composta, sem
  `establishment_id` como dono, sem `deleted_at`, sem política e sem GRANT; escrita por
  `set_favorite(p_establishment_id, p_favorite)` idempotente. No app, o repositório junta os
  toques do mesmo lugar por 300 ms e manda só o último estado; a mudança otimista sai em
  `changes()` na hora, e a volta, se falhar.
- **Rationale**: o favorito é dado da conta (FR-040), como os aparelhos da spec 006. Um `set`
  idempotente faz o último toque vencer mesmo com respostas fora de ordem (FR-003; Edge Case
  "Coração em dois aparelhos"); um `toggle` no servidor inverteria duas vezes com toque duplo.
  Apagar a linha basta: não há o que guardar de um coração tirado.
- **Alternatives considered**: `toggle` no servidor (erra com toque duplo e com dois
  aparelhos); tabela com `target_type` já pronta para profissional (resposta 7 deixa para
  depois; coluna sem uso agora, constitution IX); leitura por política de `select` (abre a
  tabela à API sem necessidade).

## R2. Uma avaliação no ar por conta e salão, sem edição; apagar é apagar

- **Decision**: `public.reviews` com `appointment_id` único e o índice único parcial
  `(establishment_id, author_profile_id) where status = 'published'`. Avaliar uma visita nova
  passa a anterior para `replaced` (resposta 2). Não há edição (colunas congeladas por
  gatilho). A autora apaga a linha (`delete_my_review`), com fotos, declaração e resposta do
  salão em cascata; os pedidos de análise ficam com `review_id` nulo.
- **Rationale**: a resposta 2 pede uma no ar por salão e "mudar é avaliar a visita seguinte"
  (FR-021). Apagar a linha atende ao pedido dela de tirar o que escreveu (LGPD) e é a exceção
  justificada à exclusão lógica da seção 7, regra 6; o `audit_log` guarda o evento sem o texto.
  A avaliação `replaced` fica para o cartão antigo dizer "Substituída pela sua avaliação de…".
- **Alternatives considered**: `deleted_at` (guardaria um texto que ela pediu para tirar);
  editar a nota (a resposta 2 não prevê); apagar a substituída (o cartão antigo perderia a
  frase do FR-011).

## R3. Quem pode avaliar, decidido no banco

- **Decision**: `private.review_eligibility` usada por `get_review_context` (para a tela) e
  por `submit_review` (para gravar). Prazo: fim do 30º dia depois do dia do atendimento, no
  fuso do salão (`private.local_day_start(local_date + 31)`). `get_review_context` nunca recusa
  por estado: responde o estado para a tela se virar sozinha por link (regra 15); atendimento
  de outra conta responde `not_found`, igual ao inexistente.
- **Rationale**: regra 17 (a agenda decide, a tela mostra) e seção 7, regra 3. Contar o prazo
  por dia local evita que o fim do prazo caia no meio da tarde e acompanha o horário de verão
  (Edge Case "Fuso").
- **Alternatives considered**: prazo de 30 × 24 horas a partir do fim (termina num horário
  estranho para a cliente); calcular `canReview` no app (o que existe hoje; quebra a regra 17).

## R4. Nome congelado no envio

- **Decision**: `author_name` gravado por `private.review_author_name` no envio: primeiro nome
  e a inicial do último sobrenome com ponto ("Juliana M."); só o primeiro nome quando não há
  sobrenome. A exclusão troca por "Cliente da Horélia".
- **Rationale**: resposta 4 e "Decisões técnicas" da spec. A leitura pública não precisa juntar
  `profiles` (nada da conta sai, FR-039).
- **Alternatives considered**: ler o nome atual a cada leitura (junta `profiles` na leitura
  pública e muda avaliações antigas sem ela pedir).

## R5. A correção para "faltou" e a volta para "concluído"

- **Decision**: gatilho `appointments_review_effects` (after update de `status`, migration 4):
  `completed → no_show` passa a avaliação para `cancelled_no_show` e cancela o convite;
  `no_show → completed` devolve a avaliação a `published` se ela não tiver outra no ar no
  salão (senão `replaced`). O convite é reagendado (se não houver avaliação e ainda houver
  prazo) pelo gatilho de convite da migration 7, que vale para todo `* → completed` (R13).
  Tudo na mesma transação da correção (FR-013).
- **Rationale**: a spec 005 permite as duas correções por 7 dias (`completed>no_show` e
  `no_show>completed` na guarda de transições). A spec 007 só fala da primeira; sem a segunda,
  uma correção por engano apagaria a avaliação de vez. O dono decidiu assim na resposta P3
  (01/12/2026): a avaliação volta sozinha ao ar e à nota.
- **Alternatives considered**: não devolver (perde a avaliação por um clique errado do salão);
  apagar a avaliação na falta (não teria volta e some do histórico).

## R6. A nota numa tabela própria, recalculada na mesma transação

- **Decision**: `public.establishment_ratings` com contagem, soma, barras e contagem dos
  destaques, recalculada por gatilho em `reviews` (recontagem completa do salão). A média é
  coluna gerada. A regra das 3 avaliações fica em `private.public_rating`, num lugar só.
- **Rationale**: a busca ordena sem recalcular (spec, "Decisões técnicas"); a dona edita a
  linha de `establishments` direto (spec 001), então a nota ali seria editável por ela.
  Recontar o salão inteiro custa pouco no volume do beta (centenas de avaliações por mês) e
  não tem erro de soma acumulada.
- **Alternatives considered**: colunas em `establishments` com guarda (mais gatilhos numa
  tabela muito usada); visão materializada com atualização periódica (quebra o "em até
  1 minuto" sem tarefa a mais); soma incremental (frágil com as várias transições).

## R7. A nota na busca e nos cartões

- **Decision**: `place_summary` e `get_public_place` leem `public_rating`. A busca ganha:
  - `best_rated`: média desc (sem nota no fim), depois número de avaliações desc, depois
    distância;
  - `p_min_rating numeric` (aceita `4.0` e `4.5`): lugar sem nota não passa;
  - relevância `0,5 × texto + 0,3 × distância + 0,2 × nota`, com nota normalizada
    `(média − 1) / 4` e **0,5 para lugar sem nota** (o equivalente a 3 estrelas, para não
    afundar o salão novo, no espírito da resposta 5).
  - A assinatura de `search_public_places` muda (parâmetro novo): `drop` e `create` com o GRANT
    de novo; o app antigo segue funcionando porque o parâmetro tem padrão.
- **Rationale**: FR-027 e a spec 004 (Q10c e Q10d), que já deixou a fórmula pronta para "a
  nota entrar nos pesos sem mudar a forma". Plano pago não entra em nenhum termo.
- **Alternatives considered**: nota zero para quem não tem (afunda salão novo, contra a
  resposta 5); média bayesiana (mais difícil de explicar ao dono e ao salão no beta).

O filtro de nota mínima entra na CLI-13 como uma linha "Nota" com os chips "4 ou mais"
(`p_min_rating = 4.0`) e "4,5 ou mais" (`4.5`), ao lado de "Melhor avaliados" (resposta P1 do
dono, 01/12/2026); a prancha da CLI-13 ganha o ajuste antes da tarefa de tela.

## R8. Leituras públicas e do salão por função, sem GRANT nas tabelas

- **Decision**: nenhuma tabela nova tem GRANT para `anon` ou `authenticated`; as leituras são
  `get_public_place_reviews`, `list_salon_reviews`, `get_review_context` e
  `private.appointment_json`. Páginas por cursor `(published_at, id)`.
- **Rationale**: FR-039 e FR-041 por construção ([policies.md](contracts/policies.md)). Cursor
  em vez de deslocamento porque avaliação nova no topo empurraria a lista e repetiria itens
  (US-074, cenário 4).
- **Alternatives considered**: políticas com GRANT de colunas (mais superfície, e
  `author_profile_id` exigiria cuidado em cada coluna nova); deslocamento (repete itens).

## R9. Resposta do salão e o aviso único

- **Decision**: `review_replies` com a avaliação como PK; `save_review_reply` faz
  `insert … on conflict do update`; o aviso `review_replied` usa `dedupe_key =
  'review_replied:<review_id>'`, então sai uma vez por avaliação, mesmo se a resposta for
  apagada e publicada de novo.
- **Rationale**: US-075, cenário 5 (uma resposta), FR-032 (edição não avisa). A `dedupe_key`
  da fila da spec 005 já garante "uma vez" sem estado novo.
- **Alternatives considered**: guardar versões da resposta (o `audit_log` já guarda o
  histórico, FR-030).

## R10. Pedido de análise e moderação pelo caminho da spec 004

- **Decision**: `review_reports` com um aberto por avaliação (índice único parcial); funções
  `admin_*` com `is_platform_admin`; a ferramenta `tools/catalog_import` ganha `reviews`,
  `takedown --review | --review-photo`, `restore` e `dismiss`. Foto tirada do ar vai para o
  bucket privado `review-held` pela ferramenta, como a spec 004 faz com `catalog-held`.
- **Rationale**: FR-034 pede o mesmo caminho das fotos do salão; nenhum painel novo no beta
  (spec, "Outras premissas").
- **Alternatives considered**: tela de admin no Negócios (fora do escopo); tirar do ar sem
  mover o arquivo (o endereço público continuaria servindo a foto).

## R11. Fotos: duas versões feitas no aparelho, bucket público com nome sorteado

- **Decision**: o app escolhe a foto com `image_picker` (galeria ou câmera), reduz para 2048 px
  em JPEG qualidade 82 pelo próprio `image_picker` e faz a versão de 800 px com o pacote
  `image` num isolate; sobe as duas no bucket público `review-media` como `<uuid v4>.jpg` e
  `<uuid v4>.sm.jpg`, antes de `submit_review`. O banco confere que os arquivos existem, são da
  conta (`owner_id`), estão no tamanho e ainda não têm avaliação.
- **Rationale**: as mesmas versões e o mesmo endereço não adivinhável da spec 004 (FR-018); o
  plano gratuito do Supabase não tem transformação de imagem no servidor; o nome sem id de
  conta ou de salão não revela a autora no endereço (FR-039). Subir antes de publicar cumpre o
  FR-019.
- **A provar na fase 0**: que o `image_picker` devolve JPEG ao reduzir no Android (galeria com
  PNG e WebP) e que a redução de 800 px leva menos de 1 s num Android de entrada. Saída se
  falhar: converter a versão grande também com o `image`, no mesmo isolate.
- **Alternatives considered**: bucket privado com endereço assinado (cada leitura pública
  pediria assinatura, e o cache do celular perderia a foto a cada hora); redimensionar numa
  Edge Function (mais um caminho de erro, e o Deno sem biblioteca de imagem estável no
  Supabase); `file_picker` (não abre a câmera).

## R12. Arquivos que saem do armazenamento: fila e a função que já existe

- **Decision**: `private.review_media_purges` recebe os caminhos (as duas versões, nos dois
  buckets) quando uma linha de `review_photos` é apagada (autora apagou, substituída, exclusão
  da conta) e, pela tarefa diária, os arquivos sem avaliação há mais de 24 horas e as fotos de
  avaliações canceladas pela falta depois dos 7 dias de correção. A Edge Function
  `account-cleanup` (spec 003) ganha um passo que pega a fila
  (`claim_review_media_purges`) e apaga pela API do Storage com a `service_role`. O
  `kick_account_cleanup` dos 10 minutos passa a chamar a função também quando há arquivo
  vencido.
- **Rationale**: apagar arquivo do Storage pelo SQL não é suportado; a função da spec 003 já
  roda a cada 10 minutos com repetição e espera, e cumpre as 24 horas da exclusão (FR-043,
  SC-008) sem depender de o admin rodar um comando.
- **Alternatives considered**: o `reconcile` diário da ferramenta de catálogo (depende de
  alguém rodar); uma função nova só para isso (mais um segredo e um agendamento, constitution
  IX).

## R13. Os avisos: dois tipos na fila da spec 005 e no push da 006

- **Decision**: `review_invitation` e `review_replied` entram no enum numa migration só delas
  (valor novo de enum não pode ser usado na mesma transação). O convite nasce quando o
  atendimento passa a `completed`, para `greatest(fim + 2 h, agora)` ajustado ao silêncio, com
  `dedupe_key` por atendimento; a entrega e o envio conferem se ainda vale. `review_replied`
  fica em `private.in_app_only_kinds()`. A chave nova `review_invitation` vai em
  `profile_notification_preferences`. Detalhe em [avisos.md](contracts/avisos.md).
- **Rationale**: FR-036 e FR-032 sem regra nova na fila (ADR-0030). Agendar na conclusão, e
  não na marcação, garante que o convite só sai para atendimento concluído (FR-012). O dono
  confirmou na resposta P2 (01/12/2026): se o salão esquece de marcar, o convite sai quando o
  sistema conclui sozinho, com o silêncio, e nunca leva a uma tela que não deixa avaliar.
- **Alternatives considered**: agendar na marcação e cancelar depois (convite sairia para
  atendimento ainda "a confirmar pelo salão"); um tipo de aviso para "avaliação tirada do ar"
  (não foi aprovado; o cartão de Anteriores basta).

## R14. O quadro da loja: `in_app_review` e a vez guardada no servidor

- **Decision**: `store_review_prompts` por conta e `claim_store_review_prompt(p_review_id)`,
  que decide (nota 4 ou 5, enviada há até 10 minutos, 3 meses desde a última vez) e já marca a
  vez. O app chama o quadro com o pacote `in_app_review` (ADR-0035), só no Android e com
  `STORE_REVIEW_ENABLED` no `config/<flavor>.json`.
- **Rationale**: FR-037 pede "por conta" (vale entre aparelhos), então a última vez fica no
  servidor; marcar no mesmo passo evita dois aparelhos pedirem juntos. O Android não diz se
  mostrou o quadro, e a spec conta como feito (US-077, cenário 4).
- **Alternatives considered**: guardar no `shared_preferences` (vale só no aparelho); canal de
  plataforma próprio com a biblioteca de avaliação do Play (soma a dependência do Gradle do
  mesmo jeito e código Kotlin para manter).

## R15. Exclusão da conta por um gatilho próprio

- **Decision**: `profiles_erase_reviews` (after update de `deleted_at`), como o
  `profiles_erase_agenda` da spec 005 e o dos aparelhos da 006, com o que a tabela do
  [data-model.md](data-model.md#o-que-a-exclusão-da-conta-faz-fr-043-fr-044) diz.
  `get_account_deletion_summary` (a partir da versão da 006) ganha `live_reviews` e
  `review_photos`; `private.account_data_export` ganha `favorites` e `reviews` por
  `private.export_review_data`.
- **Rationale**: regra 12 da seção 7 e FR-043, na mesma transação da exclusão. Um gatilho por
  spec evita que três specs recriem a mesma função de exclusão.
- **Alternatives considered**: recriar `private.erase_account` (três specs mexendo na mesma
  função, risco de perder um passo na integração).

## R16. Corridas

- **Decision**: `submit_review` trava a linha do atendimento (`for update`), a mesma trava de
  `close_appointment_at`; `appointment_id` único barra o segundo aparelho; `request_id` dá a
  mesma resposta ao toque duplo e à nova tentativa depois de falha de rede.
- **Rationale**: Edge Cases "Avaliar e o salão corrigir ao mesmo tempo" e "Duas abas ou dois
  aparelhos". Vence quem grava primeiro, e o outro recebe um código claro.
- **Alternatives considered**: `serializable` na sessão (a API do Supabase não controla o nível
  por chamada com facilidade, e a trava de linha basta).

## R17. Sem sinal ao vivo nas avaliações

- **Decision**: a aba e os cartões leem de novo ao abrir; nenhuma tabela nova entra no Realtime.
- **Rationale**: "em até 1 minuto" (FR-028, SC-006) é cumprido pela leitura nova; o sinal ao
  vivo do ADR-0029 fica para a agenda (spec, "Decisões técnicas").
- **Alternatives considered**: sinal em `establishment_ratings` (custo de conexão para um
  número que muda poucas vezes por dia).

## R18. Testes

| Nível | Onde | O que prova |
|---|---|---|
| pgTAP | `supabase/tests/database/150` a `159` e os ampliados ([policies.md](contracts/policies.md)) | regras, isolamento, leitura pública sem a autora, avisos, exclusão |
| contrato | `supabase/tests/fixtures/rpc/*.json` gerados pelo `generate.sh` | a forma de cada resposta e recusa que os mappers dos dois apps leem |
| concorrência | `supabase/tests/concurrency/` (novo cenário) | 10 envios do mesmo atendimento: uma avaliação; envio contra correção para "faltou": um resultado consistente |
| functions | `deno test` em `account-cleanup` (passo das fotos: apagou, já não existia, falha, repetição) e `dispatch-notifications` (molde `review_invitation`, nenhum envio de fora para `review_replied`) | |
| unitário, ViewModel, widget | os dois apps ([app.md](contracts/app.md)) | |
| E2E | E40 a E44 ([quickstart.md](quickstart.md#5-ponta-a-ponta)) | |

Cobertura mínima de 80% em `domain` e `ui` e nas regras do banco.

## Casos de borda de fluxo (WORKFLOW 4.5) por ação

| Ação | Voltar durante | Toque duplo | Controles | Falha | Trocar escolha | Por link | Parâmetro ruim | Convidada | Disputa | Fuso |
|---|---|---|---|---|---|---|---|---|---|---|
| Coração | — (sem espera na tela) | último vence (junção de 300 ms + `set`) | — | volta ao estado anterior com aviso | — | — | lugar fora do ar some | convite e volta com o favorito feito | dois aparelhos: último gravado | — |
| Enviar avaliação | `PopScope` travado | `request_id` | estrelas, destaques, texto e fotos travados | tudo fica, aviso do DS-06 | nota não limpa nada; tirar todas as fotos esconde e desmarca a declaração | `get_review_context` | cada `state` e `not_found` | convite e recarga | trava do atendimento; `appointment_id` único | prazo no fuso do salão |
| Subir foto | — | um envio por foto | botão de tirar fica | tentar de novo ou tirar | — | — | formato, tamanho | — | — | — |
| Apagar avaliação | diálogo travado até a resposta | idempotente | — | aviso, nada muda | — | — | `not_found` | — | — | — |
| Publicar resposta (Negócios) | folha travada | idempotente (mesmo texto) | campo travado | texto fica | — | rota `/reviews` | avaliação de outro salão `not_found` | — (só equipe) | — | data no fuso do salão |
| Pedir análise | diálogo travado | devolve o aberto | motivos travados | escolha fica | — | — | `review_not_published` | — | — | — |

## Dependências novas e o rascunho do ADR-0035

Dois pacotes no app da cliente; nenhum serviço novo, nenhuma chave nova.

| Pacote | Para quê | Alternativa sem pacote |
|---|---|---|
| `image_picker` (flutter.dev) | escolher da galeria e tirar com a câmera, já reduzindo (US-073) | não existe no Flutter |
| `in_app_review` | quadro de avaliação da loja do próprio sistema (FR-038) | canal de plataforma com a biblioteca do Play, que soma a mesma dependência no Gradle |
| `image` (já no workspace, versão 4.13.1 da `tools/catalog_import`) | versão pequena de 800 px | passa a ser dependência do app também; sem versão nova no lockfile |

Rascunho do ADR (o número é o próximo livre depois dos ADR-0033 e ADR-0034 da spec 006):

```markdown
# ADR-0035: fotos das avaliações e quadro da loja no app da cliente

Status: proposto (spec 007)

## Contexto
A spec 007 pede fotos nas avaliações, escolhidas da galeria ou tiradas com a câmera, e o
quadro de avaliação da loja do próprio sistema depois de uma boa avaliação. O Flutter não
tem nenhum dos dois sem pacote, e a constitution (IX) pede justificativa para cada
dependência.

## Decisão
- `image_picker` (mantido pela equipe do Flutter) para galeria e câmera, com redução para
  2048 px em JPEG no próprio aparelho.
- `image` (já usado pela ferramenta de catálogo) para a versão de 800 px, num isolate.
- `in_app_review` para o quadro da loja, chamado só no Android e só com
  `STORE_REVIEW_ENABLED` ligado no `config/<flavor>.json`.

## Consequências
- Permissões: câmera (pedida só no toque em "Tirar foto"); no Android 13 ou mais novo, a
  escolha de fotos do sistema dispensa a permissão de leitura de arquivos. A checagem de
  permissões do manifesto da spec 006 ganha `CAMERA` na lista permitida.
- Web: `image_picker` funciona na prévia; `in_app_review` não é chamado.
- iPhone: entra com a conta da Apple; `in_app_review` só depois de o app estar na App Store.
- Versões: os três pacotes ficam com a versão fixada no `pubspec.yaml`, como o `geolocator`.
```

## O que não foi verificado

- Nada rodou: este plano é só documento. O banco local, o pgTAP e o `deno test` rodam na
  implementação.
- O comportamento do `image_picker` ao reduzir PNG e WebP no Android (R11) e o tempo da versão
  pequena num Android de entrada ficam para a prova da fase 0.
- O quadro do `in_app_review` só aparece com o app instalado pela loja (teste interno do Play
  serve); na sideload ele não aparece, e isso é esperado.
- A ordem exata das migrations depende de as migrations da spec 006 estarem na `main` antes
  ([avisos.md](contracts/avisos.md#se-a-spec-006-ainda-não-estiver-no-ar)).
