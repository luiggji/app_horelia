# Contrato: leituras públicas do catálogo

As únicas formas de visitante e cliente lerem o catálogo, a equipe, os horários e as
fotos. Uma política de linha não esconde colunas (spec 001, R5), e as regras de
visibilidade (FR-040, FR-041) cruzam várias tabelas: por isso são funções, como as duas
da spec 001.

## Regras comuns

- `SECURITY DEFINER`, `STABLE`, `SET search_path = ''`, `GRANT EXECUTE` para `anon` e
  `authenticated`. Entram na lista curta da guarda de `000_foundation` (hoje só
  `list_public_establishments` e `get_public_establishment`).
- Devolvem `jsonb` com chaves fixas. O teste `115_public_shape` compara as chaves de cada
  resposta com as listas abaixo e falha se surgir uma nova sem classificação, como o teste
  de colunas da spec 001. Dado que não está nas listas não sai, nunca (FR-052).
- Toda a visibilidade sai dos helpers únicos de
  [data-model.md](../data-model.md#visibilidade-para-a-cliente-fr-040-fr-041).
- Fotos saem como caminho (`path`) e caminho da versão pequena (`small_path`) no bucket
  `catalog-media`; o app monta o endereço público.
- Salão `home_service`: CEP, rua, número e complemento nulos e o ponto arredondado da
  spec 001, em toda leitura (FR-047). A distância é sempre medida até esse ponto
  (`establishments.location`).
- Localização da cliente: chega como `p_latitude` e `p_longitude`, já arredondada a três
  casas pelo app (cerca de 110 m), e a função arredonda de novo. Não é gravada em lugar
  nenhum, não entra em log e não volta na resposta (FR-046). O app chama sempre por
  `POST` (o padrão do cliente Supabase), para as coordenadas não irem no endereço.
- Sem localização: a referência é o centro da cidade padrão de `cities` (Q10a), e
  `distance_meters` volta nulo.
- Campos da spec 005 já existem, nulos: `next_free_slot` (lugar e profissional),
  `free_cancel_hours`, `late_tolerance_minutes`. Campos das avaliações já existem:
  `rating` nulo e `review_count` 0.
- Spec 005 (migration 13) preenche `next_free_slot`: o primeiro horário livre procurado
  **no máximo 60 dias à frente** (`private.agenda_limits()`), mesmo que o horizonte do salão
  seja maior; sem vaga nesse prazo, volta nulo. Com `p_when` `today` ou `tomorrow`, a busca
  procura a vaga só nos salões que os filtros baratos mantêm (listado, `p_place_ids`, vai até
  a cliente, acessível, distância e área).
- Spec 005, 26/11/2026: todo objeto com `next_free_slot` traz também `timezone`, o fuso IANA
  do salão (cartão do lugar em busca, Início, favoritos e sugestões; profissional em
  `list_public_team` e `get_public_staff_member`; `get_public_place` já tinha). O app lê o
  instante nesse fuso, nunca supõe São Paulo.

## Formas que se repetem

**Foto** (`photo`): `id`, `path`, `small_path`, `description` (nula quando o salão não
escreveu: o app usa o texto automático).

**Resumo do lugar** (`place_summary`): `id`, `slug`, `name`, `kind`, `district`, `city`,
`state`, `latitude`, `longitude`, `distance_meters`, `cover` (foto ou nulo),
`accent_color`, `initials`, `niche_codes`, `niche_names`, `min_price_cents`,
`goes_to_client`, `rating`, `review_count`, `next_free_slot`.

- `niche_codes` e `niche_names`: os nichos dos serviços visíveis, na ordem do salão
  (Q2a).
- `min_price_cents`: o menor preço entre os serviços que contam (Q10b); nulo quando só há
  serviços sob avaliação.

## Funções

### `list_public_taxonomy() returns jsonb`

Os nichos ativos, na ordem da Horélia, cada um com: `code`, `name`, `image_path`,
`listed_place_count` (quantos salões listados têm serviço visível nele) e `types` (os
tipos ativos: `id`, `code`, `name`, `is_other`). O Início mostra os nichos com
`listed_place_count > 0` (Q2a). US-029, cenário 5.

### `search_public_places(...) returns jsonb`

Parâmetros, todos com padrão:

| Parâmetro | Tipo | Padrão | Regra |
|---|---|---|---|
| `p_query` | `text` | nulo | texto da busca; vazio = todos os lugares |
| `p_latitude`, `p_longitude` | `double precision` | nulo | onde a cliente está |
| `p_max_distance_km` | `int` | nulo | 1, 3, 5 ou 10; exige localização |
| `p_min_price_cents`, `p_max_price_cents` | `bigint` | nulo | faixa de preço; o fim da régua (R$ 300,00) vai como nulo ("ou mais") |
| `p_goes_to_client` | `boolean` | `false` | "Atende a domicílio" = a marca "vai até a cliente" (Q7) |
| `p_wheelchair_accessible` | `boolean` | `false` | a comodidade `accessible` |
| `p_open_now` | `boolean` | `false` | aberto agora, com a hora do servidor (FR-028) |
| `p_when` | `text` | `'any'` | `any`, `today` ou `tomorrow`; nesta spec é aceito e ignorado (o app não o manda, pergunta P2); a spec 005 passa a usá-lo trocando o corpo da função |
| `p_sort` | `text` | `'relevance'` | `relevance`, `nearest` (exige localização), `best_rated` (como `nearest` até a spec de avaliações, Q10d; a partir da spec 007, pela nota), `lowest_price` |
| `p_area_latitude`, `p_area_longitude`, `p_area_radius_m` | | nulo | "Buscar nesta área" do mapa: o centro e o raio da área visível, até 50 km |
| `p_place_ids` | `uuid[]` | nulo | só estes lugares (os favoritos de demonstração, pergunta P3) |
| `p_limit`, `p_offset` | `int` | 20, 0 | até 50 por página |

Resposta: `places` (lista de `place_summary`), `total`, `city` (`name`, `state`,
`latitude`, `longitude`), `location_known` e `alternatives` (até três nomes de tipo de
serviço com resultado perto da referência, só quando `total` é zero e havia texto: a
CLI-15b).

Regras:

- **Só salões listados** com pelo menos um serviço visível (FR-040, Q9d).
- **Texto** (FR-042): o texto e os nomes são dobrados (minúsculas, sem acento,
  `private.search_fold`). Cada palavra de três letras ou mais precisa bater com o salão
  por um destes caminhos: começo de palavra, ou semelhança de trigramas (`pg_trgm`,
  `word_similarity` de pelo menos 0,5) para palavras de cinco letras ou mais, ou o
  dicionário `portuguese` do Postgres (plural e variações). Os campos: nome e sinônimos
  dos tipos dos serviços visíveis, nomes dos serviços visíveis, nomes dos nichos e nome
  do salão. **Um erro de digitação** = uma letra trocada, faltando, sobrando ou duas
  letras trocadas de lugar numa palavra de cinco letras ou mais (CHK011). A troca de
  lugar não passa pelos trigramas (`escvoa` fica a 0,43 de `escova`): a busca monta uma
  vez por consulta as variantes de cada palavra com um par vizinho trocado e aceita o
  documento em que uma delas começa uma palavra, nos mesmos campos; as sugestões também.
  Termo vetado com letras trocadas (`btoox`) não acha nada.
- **Faixa de preço** e **"Menor preço"** (Q10b): com texto que encontra serviços, contam
  os serviços encontrados; sem texto, todos os serviços visíveis. O preço de um serviço
  com opções é o da opção mais barata. Sob avaliação não conta. O salão passa se tem pelo
  menos um serviço que conta dentro da faixa. Em "Menor preço", quem só tem serviços sob
  avaliação vai para o fim.
- **Relevância** (Q10c, CHK012): `0,6 × texto + 0,4 × proximidade`, em que `texto` vai de
  0 a 1 (1 para o nome exato de um tipo ou do salão; a semelhança de trigramas nos
  outros casos; 1 para todos quando não há texto) e `proximidade` = `1 / (1 + km / 3)`,
  medida da cliente ou, sem localização, do centro da cidade padrão. Empate: o mais perto,
  depois o nome. Disponibilidade (spec 005) e nota (avaliações) entram como novos termos
  da soma quando existirem. **Plano pago nunca entra** (arquitetura, seção 10; NEG-12).
  **Nota (spec 007, 01/12/2026):** a relevância passa a `0,5 × texto + 0,3 × proximidade + 0,2 × nota`,
  com a nota normalizada `(média − 1) / 4` e 0,5 para lugar sem nota pública; a busca ganha
  `p_min_rating numeric` (4,0 ou 4,5) e a assinatura muda com padrão, sem quebrar o app
  antigo (`specs/007-favoritos-e-avaliacoes/research.md`, R7).
- **Cidade do título** (FR-045): a cidade ativa de `cities` mais perto da cliente; sem
  localização, a padrão.
- **Erros**: `location_required` (`nearest`, ou distância, sem localização) e
  `invalid_filter` (distância fora da lista, preço negativo ou mínimo maior que o máximo,
  ordem ou `p_when` desconhecidos, página acima de 50, raio da área acima de 50 km).
- **Entrada limitada** (revisão de segurança, achados 2 e 10): antes de qualquer trabalho,
  `search_public_places`, `suggest_public_search` e `get_public_place` recusam com
  `invalid_filter` um texto de mais de 200 caracteres, ou de mais de 100 caracteres e 8
  palavras depois de dobrado, e coordenadas fora do globo. O texto nunca é cortado: o app
  limita o campo de busca a 100 caracteres.

### `suggest_public_search(p_query text, p_latitude double precision default null, p_longitude double precision default null) returns jsonb`

Para a CLI-14, a partir de duas letras:

- `service_types`: até seis tipos com uma palavra (do nome ou de um sinônimo) começando
  com o texto, cada um com `name`, `niche_code`, `niche_name` e `place_count` (salões
  listados com um serviço visível desse tipo, Q2b); sem salão, o tipo não aparece;
- `places`: até três salões listados com uma palavra do nome começando com o texto, como
  `place_summary`.

As buscas recentes ficam no aparelho e não passam por aqui (FR-043).

### `get_public_place(p_slug text, p_latitude double precision default null, p_longitude double precision default null) returns jsonb`

O perfil do salão `approved`, listado ou não (FR-011); nulo para os outros e para o que
não existe, sem distinguir um do outro (o app mostra "não encontrado"). Chaves:

- tudo do `place_summary`;
- `tagline`, `description`, `instagram_handle`, `whatsapp_e164`, `amenities` (lista de
  `wifi`, `coffee`, `parking`, `accessible`, `kids_area` "Espaço para crianças" e
  `private_room` "Sala reservada"; as duas últimas desde 26/11/2026, sem filtro na busca),
  `payment_methods`, `timezone`;
- endereço: `postal_code`, `street`, `street_number`, `address_complement` (nulos no
  `home_service`);
- `logo` (foto ou nulo);
- `photos`: a capa primeiro e depois a galeria, na ordem da dona (FR-032);
- `week_hours`: para cada dia da semana (1 a 7), `weekday` e `ranges` (lista de
  `start_minute` e `end_minute`, em minutos desde a meia-noite, calculados das horas
  guardadas; vazia = fechado);
- `closed_days`: os dias locais (`AAAA-MM-DD`) dos próximos 14 dias em que o salão está
  fechado por fechamento ou feriado (FR-028);
- `has_visible_services`: falso no salão aprovado que ficou sem serviço visível (estado
  "sem serviços no momento", Q9d);
- `free_cancel_hours`, `late_tolerance_minutes`: nulos até a spec 005.

### `list_public_services(p_establishment_id uuid) returns jsonb`

Os serviços visíveis do salão aprovado, na ordem dos nichos do salão e depois na da dona
(FR-011), cada um como **serviço público**:

`id`, `establishment_id`, `niche_code`, `niche_name`, `niche_image_path`, `name`,
`description`, `preparation_note`, `price_mode`, `price_cents`, `duration_minutes`,
`options_title`, `variants` (`id`, `name`, `duration_minutes`, `price_cents`), `addons`
(`id`, `name`, `duration_minutes`, `price_cents`), `photo` (foto ou nulo).

Com opções: `price_cents` é o menor preço das opções, `duration_minutes` a menor duração,
e `price_mode` sai `from` quando os preços das opções diferem e `fixed` quando são iguais
(FR-006). Nada interno sai: intervalo de limpeza, ciclo de manutenção, situação, códigos
da importação. Lista vazia quando o salão não é público.

### `get_public_service(p_service_id uuid) returns jsonb`

Um serviço público, com `establishment_slug`; nulo se não estiver visível (pausado,
excluído, tirado do ar, sem profissional, salão fora do ar): o app mostra o estado com
saída para o perfil do salão (FR-062).

### `list_public_team(p_establishment_id uuid) returns jsonb`

As profissionais visíveis, na ordem da dona, cada uma como **profissional pública**:

`id`, `establishment_id`, `display_name`, `role_short`, `role_long`, `bio`, `photo`
(foto ou nulo), `service_ids` (os serviços visíveis que ela faz), `portfolio` (fotos
visíveis do portfólio: `id`, `path`, `small_path`, `title`, `tag`, `description`,
`service_id`), `next_free_slot`.

`service_id` do portfólio sai nulo quando o serviço não está visível ou ela deixou de
fazê-lo (FR-034). Nunca sai a conta ligada (FR-052).

### `get_public_staff_member(p_staff_member_id uuid) returns jsonb`

Uma profissional pública, com `establishment_slug`; nula se não estiver visível
(desativada, sem serviço, salão fora do ar).

### `list_public_establishments()` (spec 001)

Mesma assinatura e mesmas colunas. O corpo passa a exigir pelo menos um serviço visível
(FR-040 e Q9d valem para toda lista). `get_public_establishment` não muda.

## Metas de desempenho (SC-005)

Medidas no banco local com o volume do pior caso do beta (50 salões aprovados na mesma
cidade, 80 serviços e 20 profissionais por salão, 30 fotos de portfólio por profissional),
pelo roteiro do [quickstart.md](../quickstart.md#5-volume-e-desempenho):

| Função | Tempo no banco, p95 |
|---|---|
| `search_public_places` (com texto, filtros e ordem) | até 150 ms |
| `suggest_public_search` | até 80 ms |
| `get_public_place` | até 80 ms |
| `list_public_services`, `list_public_team` | até 120 ms |

Com isso, a lista do Descobrir faz uma chamada e o perfil faz duas em paralelo (perfil e
aba aberta), o que cabe nos 2 s do SC-005 numa rede 4G. Se uma função passar da meta, a
primeira medida é índice; a segunda, uma visão materializada dos salões listados,
atualizada por trigger, antes de qualquer motor de busca à parte (constitution IX).
