# Data Model: Catálogo, equipe e identidade do salão

Tabelas, tipos e regras da spec 004, sobre as tabelas da spec 001. Nomes em inglês e
`snake_case`, tabelas no plural, chave `uuid` com `gen_random_uuid()`, dinheiro em
`bigint` `*_cents`, tempo em `timestamptz`, exclusão lógica com `deleted_at`, e
`created_at` e `updated_at` em toda tabela (`CLAUDE.md`, seção 7). As políticas e os
`GRANT` estão em [contracts/policies.md](contracts/policies.md); as funções, em
[contracts/rpc.md](contracts/rpc.md) e [contracts/public-read.md](contracts/public-read.md).

Regras que valem para todas as tabelas novas com `establishment_id`:

- **Mesmo salão por construção** (research R2): toda tabela filha aponta para o pai pela
  chave composta (`establishment_id`, `<pai>_id`), e o pai tem `unique (establishment_id,
  id)`. Um serviço do Salão B nunca vira opção, profissional, foto ou jornada do Salão A,
  nem por erro de uma função futura.
- **Salão encerrado é somente leitura**: o trigger `private.guard_establishment_open()` da
  spec 001 entra em todas (`establishment_closed`).
- **Nenhuma escrita direta**: `insert`, `update` e `delete` só pelas funções
  (research R1). A exceção são as colunas novas do perfil público em `establishments`,
  que a dona edita direto, como as da spec 001.
- **Importação**: as tabelas que a planilha preenche têm `import_key text` (o código da
  linha na planilha, como `S01`), único por salão (ou por serviço, nas opções e nos
  adicionais) quando preenchido. É o que torna a importação repetível sem duplicar
  (research R13).

## Visão geral

```mermaid
erDiagram
  establishments ||--o{ establishment_niches : "ordem das categorias"
  niches ||--o{ service_types : "agrupa"
  niches ||--o{ establishment_niches : "ordenado por"
  establishments ||--o{ services : "oferece"
  service_types ||--o{ services : "classifica"
  services ||--o{ service_variants : "opções"
  services ||--o{ service_addons : "adicionais"
  establishments ||--o{ staff_members : "equipe"
  profiles |o--o{ staff_members : "conta ligada (opcional)"
  invitations |o--o| staff_members : "convite aponta para o registro"
  staff_members ||--o{ staff_services : "faz"
  services ||--o{ staff_services : "feito por"
  establishments ||--o{ business_hours : "horário do salão"
  staff_members ||--o{ work_schedules : "jornada"
  establishments ||--o{ establishment_closures : "fechamentos"
  holidays ||--o{ establishment_holiday_openings : "abre no feriado"
  establishments ||--o{ establishment_holiday_openings : "escolhe"
  staff_members ||--o{ staff_time_off : "ausências"
  establishments ||--o{ catalog_photos : "fotos"
  catalog_photos ||--o{ photo_authorizations : "declaração"
  plans ||--o{ subscriptions : "limite"
  establishments ||--o| subscriptions : "plano do salão"
  establishments ||--o{ catalog_imports : "importações"
```

`cities`, `niches`, `service_types`, `holidays` e `plans` são da plataforma: não têm
`establishment_id` (como `platform_roles` na spec 001) e só o admin escreve.

## Tipos enumerados

| Tipo | Valores | Na spec |
|---|---|---|
| `price_mode` | `fixed`, `from`, `on_evaluation` | fixo, a partir de, sob avaliação |
| `service_status` | `active`, `paused`, `deleted` | ativo, pausado, excluído |
| `time_off_kind` | `day_off`, `vacation`, `block`, `other` | folga, férias, bloqueio, outra |
| `photo_kind` | `logo`, `cover`, `gallery`, `service`, `staff`, `portfolio` | logo, capa, galeria, foto do serviço, foto da profissional, portfólio |
| `amenity` | `wifi`, `coffee`, `parking`, `accessible`, `kids_area`, `private_room` | Wi-Fi, café, estacionamento, acessível (iguais ao `Amenity` do app); espaço para crianças e sala reservada (decisão do dono em 26/11/2026, sem filtro na busca) |
| `payment_method` | `pix`, `card`, `cash` | Pix, cartão, dinheiro (iguais ao `PaymentMethod` do app) |

O tipo `establishment_kind` da spec 001 não muda: `home_service` continua sendo o código
interno, e a tela passa a dizer "atende em casa" (Q7).

## Taxonomia da Horélia (US-029)

### `niches`

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `code` | `text` único | `[a-z0-9-]`, fixo; é o `Niche.id` do app (Q2) |
| `name` | `text` | de 2 a 60 caracteres |
| `image_path` | `text` nulo | caminho no bucket `catalog-media` (`niches/<code>.jpg`); nulo até o dono mandar as imagens com licença |
| `position` | `int` | ordem da Horélia |
| `active` | `boolean` | padrão `true` |

### `service_types`

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | `unique (id, niche_id)` para a chave composta de `services` |
| `niche_id` | `uuid` | → `niches` |
| `code` | `text` único | `<nicho>-<tipo>`, gerado do nome na carga inicial |
| `name` | `text` | de 2 a 60 caracteres; único no nicho |
| `synonyms` | `text[]` | outras palavras que a busca entende (sem acento não precisa: a busca já ignora) |
| `is_other` | `boolean` | o "Outro" do nicho; exatamente um por nicho |
| `position` | `int` | ordem dentro do nicho |
| `active` | `boolean` | desativado: some da lista de escolha e impede serviço novo, sem mexer nos que existem (FR-003) |
| `search_text` | `text` gerado | nome e sinônimos dobrados (minúsculas, sem acento), para os índices de busca |

### Lista inicial (Q2b): para o dono aprovar

Ordem e nomes dos nichos da VIS-04. Cada nicho termina com "Outro". Entre parênteses, os
sinônimos. Termos de harmonização e injetáveis não existem em lugar nenhum (FR-001): a
busca por eles não acha nada, e a importação avisa o admin quando um nome de serviço os
contém (lista de termos vetados no fim).

1. **Cabelo** (`cabelo`): Corte (corte feminino, cortar, aparar, franja); Corte infantil;
   Corte masculino; Escova (escova modelada, escova lisa, brushing); Coloração (tintura,
   pintar, retoque de raiz, cor); Mechas e luzes (luzes, mechas, balayage, ombré, morena
   iluminada, reflexo); Progressiva e alisamento (progressiva, escova progressiva,
   alisamento, selagem, botox capilar); Hidratação e tratamento (hidratação, nutrição,
   reconstrução, cronograma capilar, cauterização); Cachos e crespos (definição, fitagem,
   corte para cachos, day after); Penteado (penteado de festa, coque, penteado de noiva);
   Mega hair e extensão (mega hair, aplique, alongamento capilar); Outro.
2. **Unhas** (`unhas`): Manicure (mão, fazer as unhas); Pedicure (pé); Pé e mão
   (manicure e pedicure); Esmaltação em gel (esmalte em gel, semipermanente); Alongamento
   (unha de gel, fibra de vidro, acrílico, polygel, postiça); Manutenção de alongamento;
   Blindagem (banho de gel); Nail art (decoração, unha decorada); Spa dos pés (plástica
   dos pés); Remoção de gel ou alongamento; Outro.
3. **Cílios** (`cilios`): Extensão fio a fio (clássico); Volume (volume brasileiro,
   russo, híbrido, mega volume); Manutenção de extensão; Lash lifting (lifting,
   permanente de cílios); Tintura de cílios; Remoção de extensão; Outro.
4. **Sobrancelhas** (`sobrancelhas`): Design (design de sobrancelha, modelagem); Design
   com henna (henna); Design com linha (linha, egípcia); Tintura de sobrancelha;
   Brow lamination (laminação); Outro.
5. **Maquiagem** (`maquiagem`): Maquiagem social (make, festa, formatura, madrinha);
   Maquiagem de noiva (noiva); Automaquiagem (aula, curso); Maquiagem artística; Outro.
6. **Tranças e penteados afro** (`trancas`): Box braids (tranças box); Nagô (trança
   raiz, cornrows); Twist (senegalese); Fulani; Crochet braids (crochê); Dreads (locs,
   dreadlocks); Manutenção de tranças ou dreads; Remoção de tranças; Outro.
7. **Depilação (cera e linha)** (`depilacao`): Pernas (perna inteira, meia perna);
   Virilha (cavada, completa, simples); Axilas (axila); Buço; Rosto (facial, linha);
   Braços; Abdômen e costas; Pacote corpo; Outro.
8. **Depilação a laser** (`depilacao-laser`): Laser axilas; Laser virilha; Laser pernas;
   Laser rosto (buço, queixo); Laser corpo inteiro; Avaliação para laser; Outro.
9. **Estética facial** (`estetica-facial`): Limpeza de pele (limpeza, extração);
   Peeling (químico, de diamante, microdermoabrasão); Hidratação facial; Microagulhamento;
   Radiofrequência facial; Tratamento de acne; Tratamento de manchas (clareamento);
   Revitalização facial (skincare, glow); Drenagem facial; Outro.
10. **Estética corporal** (`estetica-corporal`): Drenagem linfática (drenagem); Massagem
    modeladora (redutora); Radiofrequência corporal; Lipocavitação (ultrassom);
    Criolipólise; Tratamento de celulite; Tratamento de estrias; Pós-operatório
    (drenagem pós-operatória); Outro.
11. **Massagem e spa** (`massagem`): Massagem relaxante (relaxante); Massagem
    terapêutica (desportiva, terapêutica); Quick massage (massagem rápida); Pedras
    quentes; Reflexologia (podal); Shiatsu; Massagem para gestantes (gestante);
    Ventosaterapia (ventosa); Day spa (spa); Outro.
12. **Podologia** (`podologia`): Podologia (consulta, podóloga); Unha encravada;
    Calos e calosidades; Micose de unha (onicomicose); Órtese de unha; Outro.
13. **Micropigmentação** (`micropigmentacao`): Sobrancelha fio a fio (microblading,
    nanoblading); Sobrancelha shadow (powder brows, esfumado); Lábios (labial,
    revitalização labial); Delineado (eyeliner, olhos); Retoque de micropigmentação;
    Remoção de micropigmentação; Outro.
14. **Bronzeamento** (`bronzeamento`): Bronze natural (fita, marquinha, sol); Bronze a
    jato (spray); Esfoliação pré-bronze; Outro.
15. **Consultoria de imagem e visagismo** (`visagismo`): Visagismo (corte visagista);
    Consultoria de imagem; Coloração pessoal (cartela de cores, análise de cor);
    Consultoria de estilo (closet, guarda-roupa); Personal shopper; Outro.

Fora de propósito: bronzeamento em câmara (proibido pela Anvisa desde 2009) não entra.
Termos vetados: harmonização, botox (fora de "botox capilar"), preenchimento (fora de
"preenchimento de sobrancelha(s)"), toxina, botulínica, bioestimulador, fios de PDO, lipo
enzimática, intradermoterapia, enzimas, PMMA, skinbooster. Desde a revisão de segurança
(achado 6), a gravação recusa com `vetoed_term` o serviço, a opção e o adicional que os
trazem, desde a nova revisão (achado D) também a especialidade e a apresentação da
profissional e a descrição e a frase do salão, e desde a decisão do dono de 26/11/2026
também o nome do salão (`establishments.name`, com `detail` = `name`: na criação, na
edição da dona e na importação); a busca por eles não acha nada.
Decisões do dono de 26/11/2026: "preenchimento de sobrancelha(s)" (design com henna ou
lápis) passa: o campo que tem "sobrancelha(s)" ou "henna" em qualquer lugar, em qualquer
ordem e com a mesma tolerância de grafia (`sombrancelha`, `preenchimeto`), aceita
"preenchimento"; "preenchimento" sem essas palavras, ou num texto que fala de lábio ou
rosto (labial, lábios, boca, facial, face, rosto, bigode chinês,
malar, mandíbula, queixo, olheiras, nariz), continua vetado; "botulínica" sozinha é
vetada. A leitura (`private.is_vetoed_text`) passa por cima de acento,
maiúscula, dígito no lugar de letra (`b0t0x`), sinal dentro da palavra (`b.o.t.o.x`),
letras soltas (`b o t o x`) e letra repetida (`preeenchimento`), e recusa, com cuidado,
palavra de oito letras ou mais a uma letra dos termos longos (`hamonizacao`,
`armonização`). Harmonização vale só como substantivo: "harmoniza com o rosto" é como o
visagismo fala. A moderação continua sendo a última barreira (US-021, cenário 10).

## Salão: o que esta spec acrescenta

### Colunas novas em `establishments` (perfil público, FR-030 e FR-031)

| Coluna | Tipo | Regra |
|---|---|---|
| `description` | `text` nulo | até 300 caracteres |
| `instagram_handle` | `text` nulo | sem `@`, minúsculas, de 1 a 30 caracteres `[a-z0-9._]`, sem ponto no começo, no fim ou repetido (`invalid_instagram`) |
| `amenities` | `amenity[]` | padrão vazio; sem repetidos |
| `payment_methods` | `payment_method[]` | padrão vazio; sempre "no salão, depois do atendimento" (ADR-0010) |
| `goes_to_client` | `boolean` | padrão `false`; a marca "vai até a cliente" (Q7) |
| `initials` | `text` nulo | de 1 a 3 letras maiúsculas (`invalid_initials`); sugeridas pelo nome (primeira letra da primeira e da última palavra), editáveis (Q9b) |

- Ficam em `establishments` porque são o que a equipe vê e a leitura pública escolhe o
  que sai, o mesmo padrão da spec 001 (R5 dela). A marca "vai até a cliente" fica onde a
  interface com a spec 005 a pôs.
- A dona edita direto (grant por coluna), com o trigger de validação
  `private.establishments_validate_profile()`, ao lado do da spec 001.
- `logo_path` e `cover_path` (spec 001) passam a ser mantidos por trigger a partir de
  `catalog_photos` (o logo e a capa publicados e não tirados do ar). A dona deixa de
  editar essas duas colunas direto: o logo e a capa entram pelas funções das fotos
  (research R11). As funções de leitura pública da spec 001 continuam certas sem mudar.
- Nenhuma coluna nova entra no histórico (FR-056: edições comuns não entram).

### `establishment_niches` (ordem das categorias, FR-011)

| Coluna | Tipo | Regra |
|---|---|---|
| `establishment_id` | `uuid` | → `establishments`; PK com `niche_id` |
| `niche_id` | `uuid` | → `niches` |
| `position` | `int` | ordem escolhida pela dona |

- Guarda **só a ordem** (Q2a). Os nichos do salão saem dos serviços que aparecem para a
  cliente; um nicho sem linha aqui vai para o fim, na ordem da Horélia.

### `cities` (cidade de referência da busca, Q10a e FR-045)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `name`, `state` | `text` | "Santo Antônio da Platina", "PR" |
| `center` | `geography(Point, 4326)` | centro da cidade |
| `is_default` | `boolean` | exatamente uma: a cidade do lançamento |
| `active` | `boolean` | |

Carga inicial (o dono confere as coordenadas): Santo Antônio da Platina (PR),
-23,2958 / -50,0778, padrão; Jacarezinho (PR), -23,1608 / -49,9697. A cidade do título é
a ativa mais perto da cliente; sem localização, a padrão (research R5).

## Planos (Q4)

### `plans`

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `code` | `text` único | `botao`, `flor`, `buque`, `jardim` (`planos.md`) |
| `name` | `text` | Botão, Flor, Buquê, Jardim |
| `max_active_staff` | `int` nulo | 1, 3, 5 e nulo (sem limite) |
| `position` | `int` | ordem, do menor ao maior; define o "plano seguinte" |
| `active` | `boolean` | |

- Só o que esta spec usa. Preço, franquia de WhatsApp e o identificador da Stripe entram
  com a spec de assinatura, que estende a tabela (arquitetura, seção 6).
- O admin muda nome e limite sem código, por função (`admin_update_plan`).

### `subscriptions` (o plano de cada salão)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id` | `uuid` único | → `establishments`; uma por salão |
| `plan_id` | `uuid` | → `plans` |
| `assigned_by` | `uuid` | → `profiles`; o admin que definiu |

- Nasce quando o admin define o plano (na aprovação, NEG-06). Sem linha, vale o limite do
  Botão (Q4). Vale desde o teste de 30 dias.
- Nunca pública (FR-052). A dona lê a do salão dela, para o app Negócios mostrar o limite.
- A spec de assinatura acrescenta situação, fim do teste e cobrança. Histórico:
  `subscription.plan_set` a cada mudança de plano (FR-056).

## Serviços (US-021)

### `services`

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | aceito do cliente na criação, para a gravação repetida não duplicar (research R1) |
| `establishment_id` | `uuid` | → `establishments` |
| `niche_id`, `service_type_id` | `uuid` | → `service_types (id, niche_id)`: o tipo é sempre do nicho; tipo desativado só vale para serviço que já o usava (`service_type_inactive`) |
| `name` | `text` | de 2 a 60 caracteres; único por salão e nicho entre os não excluídos, sem diferença de acento e maiúscula (`service_name_taken`) |
| `description` | `text` nulo | até 300 |
| `preparation_note` | `text` nulo | o "Antes de vir", até 200 |
| `price_mode` | `price_mode` | |
| `price_cents` | `bigint` nulo | sem opções: obrigatório e maior que zero em `fixed` e `from` (`price_required`); nulo em `on_evaluation` (`price_not_allowed`); com opções, nulo (vale o da opção) |
| `duration_minutes` | `int` nulo | sem opções: de 5 a 720, obrigatório (`invalid_duration`); com opções, nulo |
| `options_title` | `text` nulo | a pergunta das opções ("Escolha o comprimento"), até 60; obrigatória com opções |
| `buffer_after_minutes` | `int` | de 0 a 120, padrão 0; não aparece para a cliente; usado pela spec 005 |
| `maintenance_cycle_days` | `int` nulo | de 1 a 365; lido pelo lembrete do Início (outra spec) |
| `status` | `service_status` | padrão `active` |
| `position` | `int` | ordem dentro do nicho, no salão |
| `taken_down_at`, `taken_down_reason` | `timestamptz`, `text` nulos | tirado do ar pelo admin (FR-036); motivo de pelo menos 10 caracteres |
| `import_key` | `text` nulo | código da linha da planilha |
| `deleted_at` | `timestamptz` nulo | preenchido junto com `status = deleted` |

Ciclo:

```mermaid
stateDiagram-v2
  [*] --> active: dona cria (no fim da ordem do nicho)
  active --> paused: dona pausa
  paused --> active: dona reativa (mesmo lugar na ordem)
  active --> deleted: dona exclui
  paused --> deleted: dona exclui
  deleted --> [*]: não volta (service_deleted)
```

O "tirado do ar" é à parte do ciclo: o serviço continua com a situação dele, a dona não
consegue desfazer, e ele só volta a aparecer quando o admin devolve.

### `service_variants` (opções, FR-006)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | aceito do cliente |
| `establishment_id`, `service_id` | `uuid` | → `services (establishment_id, id)` |
| `name` | `text` | de 1 a 40; único no serviço |
| `duration_minutes` | `int` | de 5 a 720 |
| `price_cents` | `bigint` | maior que zero |
| `position` | `int` | |
| `import_key` | `text` nulo | único no serviço |
| `deleted_at` | `timestamptz` nulo | a opção que sai do serviço é excluída logicamente: a spec 005 aponta para ela no agendamento |

Regras do serviço com opções, conferidas pela função que grava o serviço inteiro:
pelo menos duas opções vivas (`variants_too_few`), nenhuma sem nome, duração ou preço
(`variant_incomplete`), no máximo 20; `on_evaluation` não tem opções
(`variants_not_allowed`).

### `service_addons` (adicionais, FR-007)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | aceito do cliente |
| `establishment_id`, `service_id` | `uuid` | → `services (establishment_id, id)` |
| `name` | `text` | de 1 a 40; único no serviço |
| `duration_minutes` | `int` | de 0 a 240: o tempo que o adicional acrescenta |
| `price_cents` | `bigint` | zero ou mais: o que o adicional acrescenta ao preço |
| `position` | `int` | |
| `import_key` | `text` nulo | único no serviço |
| `deleted_at` | `timestamptz` nulo | como nas opções |

No máximo 20 por serviço. Serviço `on_evaluation` não tem adicionais (leitura adotada no
plano: o preço final é do salão, e somar um preço a "sob avaliação" não tem leitura).

**Duração e preço de uma escolha** (a regra que a spec 005 congela no agendamento, igual
ao `ServiceChoice` do app): duração = (opção escolhida ou serviço) + soma dos adicionais;
preço = o mesmo com os preços. Serviço `on_evaluation`: duração do serviço, sem preço.

## Equipe (US-022)

### `staff_members`

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | aceito do cliente; `unique (establishment_id, id)` |
| `establishment_id` | `uuid` | → `establishments` |
| `profile_id` | `uuid` nulo | → `profiles`, `on delete set null`; a conta ligada. Único por salão (`account_already_linked`): uma conta liga a no máximo um registro em cada salão, e um registro tem no máximo uma conta (FR-015) |
| `display_name` | `text` | de 2 a 40 |
| `role_short` | `text` nulo | especialidade curta ("Cabeleireira · cor e cachos"), até 40 |
| `role_long` | `text` nulo | especialidade longa da página dela, até 80 |
| `bio` | `text` nulo | apresentação, até 300 |
| `active` | `boolean` | padrão `true`; conta para o limite do plano |
| `position` | `int` | ordem da equipe; padrão, a de cadastro |
| `import_key` | `text` nulo | |

- **Login** é a ligação mais um vínculo ativo da spec 001 no mesmo salão (research R9). A
  ligação fica quando o vínculo é desativado (Q5b): a pessoa perde o acesso na hora, pela
  regra do vínculo, e reativar devolve tudo. A dona desliga à mão (`unlink_staff_member`).
- **Exclusão da conta** (spec 003): o registro perde a ligação e fica no salão (Q5d),
  por um trigger em `profiles.deleted_at` (research R9, migration C12).
- **Limite do plano** (FR-018): um trigger trava a linha do salão, conta as ativas e
  recusa com `staff_limit_reached` quando uma inserção ou uma reativação passaria do
  limite. O `detail` traz o código do plano seguinte. Mudar de plano nunca desativa
  ninguém, porque nada roda quando o plano muda.
- **Nova profissional**: a jornada nasce igual ao horário do salão (FR-024).
- Desativada: some do app da cliente (FR-020); o registro fica, com a jornada, as
  ausências e as fotos.
- Sem `deleted_at`: profissional não é excluída, é desativada.
- O dono da agenda unificada da spec 005 (ADR-0006) é `coalesce(profile_id, id)`; a
  coluna, se a 005 quiser guardar, é dela.

Histórico (FR-056): `staff_member.linked` e `staff_member.unlinked` (mudança de
`profile_id`), `staff_member.activated` e `staff_member.deactivated` (mudança de
`active`, inclusive na criação já ativa).

### `staff_services` (quem faz o quê, FR-014)

| Coluna | Tipo | Regra |
|---|---|---|
| `establishment_id` | `uuid` | |
| `staff_member_id` | `uuid` | → `staff_members (establishment_id, id)` |
| `service_id` | `uuid` | → `services (establishment_id, id)` |

PK (`staff_member_id`, `service_id`). Sem preço nem duração próprios (Q3). Serviço
excluído sai das ligações; pausado fica.

### Coluna nova em `invitations` (spec 001)

| Coluna | Tipo | Regra |
|---|---|---|
| `staff_member_id` | `uuid` nulo | → `staff_members (establishment_id, id)`; obrigatória no convite com papel `professional` criado a partir desta spec (`staff_member_required`), opcional no de `manager` (Q5e); o registro não pode ter conta ligada |

Quando o convite vira `accepted` (aceite por e-mail ou confirmação da dona), um trigger
liga o registro à conta de quem aceitou. Se o registro já tiver outra conta, ou a conta já
tiver outro registro no salão, o aceite inteiro é recusado
(`staff_member_already_linked`, `account_already_linked`). Convites antigos, sem
registro, continuam valendo: a dona liga depois com `link_staff_member` (CHK007).

## Horários e ausências (US-023)

Horas locais (`time`, sem fuso), lidas no fuso IANA do salão (spec 001, ADR-0016):
`starts_at` de 00:00 a 23:59 e `ends_at` até 24:00 (a meia-noite do fim do dia), sempre
depois de `starts_at`. Assim "não passa da meia-noite" é uma `check`. São os nomes que o
plano da spec 005 assumiu. As leituras públicas entregam as faixas em minutos desde a
meia-noite, como o `DayHours` do app.

### `business_hours` (horário do salão, FR-023)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id` | `uuid` | → `establishments` |
| `weekday` | `smallint` | 1 (segunda) a 7 (domingo), ISO, como `DateTime.monday` |
| `starts_at`, `ends_at` | `time` | `ends_at > starts_at`, `ends_at` até 24:00 (`invalid_time_range`) |

- Faixas do mesmo dia não se sobrepõem: `exclude using gist (establishment_id with =,
  weekday with =, tsrange(date '2000-01-01' + starts_at, date '2000-01-01' + ends_at) with
  &&)`. A função confere antes e
  recusa com `hours_overlap`; a constraint é a segunda barreira (research R17).
- Dia sem linha = fechado.

### `work_schedules` (jornada, FR-024)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id`, `staff_member_id` | `uuid` | → `staff_members (establishment_id, id)` |
| `weekday`, `starts_at`, `ends_at` | | como acima, sem sobreposição por profissional |

- **Cabe no horário do salão**: cada faixa fica inteira dentro de uma faixa do salão no
  mesmo dia. Conferido por um trigger de constraint adiado (`deferrable initially
  deferred`) nas duas tabelas, para que a importação e as funções gravem as duas coisas
  na mesma transação. As funções forçam a conferência antes de responder (`set
  constraints ... immediate`), para o erro sair com o código
  (`work_schedule_outside_business_hours`, com o `detail` dizendo quem e em que dia).
- Reduzir o horário do salão com jornadas de fora é recusado do mesmo jeito (pergunta P1
  do plano).
- Sem escala de semana A e B (Q6a).

### `establishment_closures` (fechamentos, FR-025)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id` | `uuid` | |
| `starts_on`, `ends_on` | `date` | dias locais, inclusivos; `ends_on >= starts_on`, no máximo 366 dias (`invalid_closure_range`) |
| `note` | `text` nulo | interno (recesso, feriado municipal), até 120; nunca público |
| `deleted_at` | `timestamptz` nulo | |

### `holidays` (feriados nacionais, FR-026)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `holiday_date` | `date` único | |
| `name` | `text` | |
| `active` | `boolean` | o admin desliga um que deixou de existir |

Carga inicial de 2026 a 2030 (pergunta P4 do plano): os feriados nacionais da lei
(1º/1 Confraternização Universal, 21/4 Tiradentes, 1º/5 Dia do Trabalho, 7/9
Independência, 12/10 Nossa Senhora Aparecida, 2/11 Finados, 15/11 Proclamação da
República, 20/11 Dia Nacional de Zumbi e da Consciência Negra, 25/12 Natal) e a
Sexta-feira Santa (3/4/2026, 26/3/2027, 14/4/2028, 30/3/2029, 19/4/2030). Carnaval e
Corpus Christi são ponto facultativo: ficam de fora, e a dona lança como fechamento se
fechar. O admin acrescenta os anos seguintes antes de 2031 (lista do dono).

### `establishment_holiday_openings` (o salão abre no feriado)

| Coluna | Tipo | Regra |
|---|---|---|
| `establishment_id` | `uuid` | PK com `holiday_id` |
| `holiday_id` | `uuid` | → `holidays` |

Sem linha, o salão fica fechado no feriado (Q6c). Com linha, vale o horário normal
daquele dia da semana.

### `staff_time_off` (ausências, FR-027)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | aceito do cliente |
| `establishment_id`, `staff_member_id` | `uuid` | → `staff_members (establishment_id, id)` |
| `kind` | `time_off_kind` | |
| `starts_at`, `ends_at` | `timestamptz` | UTC; `ends_at > starts_at`, no máximo 366 dias (`invalid_time_off_range`) |
| `all_day` | `boolean` | dia inteiro: a função grava da meia-noite local do primeiro dia à meia-noite local depois do último |
| `reason` | `text` nulo | motivo interno, até 200; nunca público (FR-052) |
| `created_by` | `uuid` | → `profiles` |
| `deleted_at` | `timestamptz` nulo | ausência retirada |

- Duas ausências vivas da mesma profissional não se cruzam: `exclude using gist
  (staff_member_id with =, tstzrange(starts_at, ends_at) with &&) where (deleted_at is
  null)`, com o código `time_off_overlaps` (leitura adotada: evita blocos repetidos na
  agenda da spec 005).
- Esta spec não recusa nada por causa de agendamento marcado (FR-029). A spec 005
  acrescenta essa conferência (Q5 dela) e transforma a ausência em bloco da agenda
  ([contracts/spec-005.md](contracts/spec-005.md)).

### "Aberto agora" (FR-028)

Uma regra, escrita duas vezes, com a mesma tabela de casos nos dois testes (como o CPF na
spec 001): `private.is_open_at(establishment_id, instante)` no banco, para o filtro da
busca com a hora do servidor, e `Place.openStatus(nowUtc)` no app, para o topo do perfil
e a aba Sobre.

Num instante `t`, lido no fuso do salão (dia local `d`, minuto `m`):

1. fechado se `d` está num fechamento vivo do salão;
2. fechado se `d` é feriado ativo e o salão não escolheu abrir;
3. aberto se alguma faixa do salão no dia da semana de `d` contém `m`;
4. senão, fechado.

O "fecha às" é o fim da faixa atual; o "abre às" é o começo da próxima faixa num dia que
não esteja fechado, procurando até 14 dias à frente. Para o app, a leitura do perfil traz
os dias fechados dos próximos 14 dias ([contracts/public-read.md](contracts/public-read.md)).

## Fotos (US-028)

### Arquivos no Storage

| Bucket | Público | Conteúdo |
|---|---|---|
| `catalog-media` | sim (leitura pelo endereço, sem listagem para o público) | as versões publicadas: logo, capa, galeria, serviço, profissional, portfólio; imagens dos nichos |
| `catalog-held` | não | arquivos tirados do ar pelo admin, guardados para devolver |

Caminho de cada foto: `<establishment_id>/<área>/<uuid aleatório>.jpg`, com a versão
pequena ao lado, `<mesmo nome>.sm.jpg`. Áreas: `brand` (logo e capa), `gallery`,
`services`, `staff/<staff_member_id>` (foto e portfólio da profissional). As imagens dos
nichos ficam em `niches/<code>.jpg`. O nome aleatório torna o endereço impossível de
adivinhar (FR-038); a leitura pública só devolve fotos vivas de salão aprovado.

| Versão | Tamanho | Uso |
|---|---|---|
| grande | até 2.048 px no lado maior, JPEG qualidade 82 | tela cheia da foto, topo do perfil |
| pequena (`.sm.jpg`) | até 800 px no lado maior, JPEG qualidade 80 | cartões, listas, galeria da aba Sobre, portfólio na equipe |

- Quem envia (a ferramenta de importação agora; o app Negócios depois) recebe JPEG, PNG,
  WebP ou HEIC de até 15 MB (Q8d), converte e envia as duas versões. O bucket aceita só
  `image/jpeg`, `image/png` e `image/webp` (o que todo aparelho mostra), até 5 MB por
  arquivo (só as versões publicadas; revisão de segurança, achado A), com `cacheControl` de
  3.600 s.
- HEIC na importação: pergunta P6 do plano.

### `catalog_photos`

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | aceito do cliente |
| `establishment_id` | `uuid` | |
| `kind` | `photo_kind` | |
| `service_id` | `uuid` nulo | → `services (establishment_id, id)`; obrigatório em `service` e `portfolio` |
| `staff_member_id` | `uuid` nulo | → `staff_members (establishment_id, id)`; obrigatório em `staff` e `portfolio` |
| `path` | `text` | caminho da versão grande; formato e prefixo conferidos (`invalid_media_path`); único em toda a tabela e **nunca muda** (trigger `catalog_photos_keep_path`): arquivo novo é foto nova |
| `width`, `height` | `int` | da versão grande, até 2.048 |
| `byte_size` | `int` | da versão grande, até 5 MB |
| `source_hash` | `text` nulo | SHA-256 do arquivo de origem, para a importação não reenviar a mesma foto |
| `description` | `text` nulo | para o leitor de tela, até 150; sem ela, o app usa o texto automático (FR-033) |
| `title` | `text` nulo | portfólio: obrigatório, até 40 |
| `tag` | `text` nulo | portfólio: até 16 |
| `position` | `int` | ordem na galeria ou no portfólio |
| `taken_down_at`, `taken_down_reason` | nulos | tirada do ar pelo admin |
| `import_key` | `text` nulo | |
| `created_by` | `uuid` | → `profiles` |
| `deleted_at` | `timestamptz` nulo | apagada pelo salão (o arquivo sai do Storage, FR-037) |

Limites, iguais em todos os planos (Q8d, `planos.md`), contando só as fotos vivas:
galeria até 12 por salão; portfólio até 30 por profissional; uma por serviço; uma por
profissional; um logo e uma capa por salão (`photo_limit_reached`, com o tipo no
`detail`). No portfólio, o serviço precisa ser um que ela faz no momento de publicar
(`portfolio_service_not_done`); depois, se o serviço sair do ar ou ela deixar de fazer,
a foto fica e a leitura pública devolve o serviço vazio (FR-034, Q8e).

### `photo_authorizations` (declaração de autorização, FR-035)

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | |
| `establishment_id` | `uuid` | |
| `photo_id` | `uuid` | → `catalog_photos (establishment_id, id)`; uma por foto |
| `declared_by` | `uuid` | → `profiles`; quem declarou (a dona, na planilha; quem publica, no app) |
| `recorded_by` | `uuid` | → `profiles`; quem gravou (o admin, na importação; a mesma pessoa, no app) |
| `source` | `text` | `app` ou `import` |
| `statement_version` | `text` | a versão do texto declarado, para saber o que foi aceito |
| `declared_at` | `timestamptz` | |

- Obrigatória para publicar qualquer foto (`logo`, `cover`, `gallery`, `service`, `staff`
  e `portfolio`), sempre, sem perguntar se aparece alguém (CHK015; decisão do dono em
  26/11/2026: toda foto publicada): a frase declara a autorização "de quem aparece na
  foto". Sem ela, a função recusa com `photo_authorization_required`. Só se insere: uma
  por arquivo, nunca alterada.
- Nunca pública. Fica enquanto a foto existir, apagada ou não (prova). Na exclusão da conta
  de quem declarou, a linha fica apontando para o perfil anônimo (spec 003).

## Importação (US-025)

### `catalog_imports`

| Coluna | Tipo | Regra |
|---|---|---|
| `id` | `uuid` PK | aceito da ferramenta |
| `establishment_id` | `uuid` | |
| `imported_by` | `uuid` | → `profiles`; o admin |
| `file_name` | `text` | nome da planilha |
| `document_hash` | `text` | SHA-256 do documento enviado |
| `summary` | `jsonb` | quantos itens criados, atualizados, pausados e excluídos de cada tipo |

Só as importações que deram certo ficam (a que falha desfaz tudo). Histórico:
`catalog_import.applied`, com o resumo. A dona lê as do salão dela.

## Visibilidade para a cliente (FR-040, FR-041)

Um helper por tipo de dado, usado por todas as leituras públicas
([contracts/public-read.md](contracts/public-read.md)):

| O quê | Aparece quando |
|---|---|
| salão nas listas, na busca, nas sugestões e no Início | `approved`, `listed` e com pelo menos um serviço visível |
| salão pelo endereço | `approved` (listado ou não); sem serviço visível, abre com "sem serviços no momento" (Q9d) |
| serviço | do salão aprovado, `active`, não tirado do ar, com pelo menos uma profissional `active` que o faz |
| profissional | do salão aprovado, `active`, com pelo menos um serviço `active` e não tirado do ar que ela faz |
| foto | viva, não tirada do ar, do salão aprovado; a de serviço, com o serviço visível; a de profissional e a do portfólio, com a profissional visível |
| serviço do portfólio | o serviço visível e ainda feito por ela; senão vazio |
| nicho do salão | nicho de algum serviço visível, na ordem de `establishment_niches` e depois na da Horélia |

## Índices

| Tabela | Índice | Para |
|---|---|---|
| `establishments` | GIST em `location` | distância e "buscar nesta área" (a spec 001 deixou para esta) |
| `establishments` | GIN trigram em `private.search_fold(name)` | busca pelo nome do salão |
| `services` | (`establishment_id`, `niche_id`, `position`) onde não excluído; único (`establishment_id`, `niche_id`, `private.search_fold(name)`) onde não excluído; GIN trigram no nome dobrado; único (`establishment_id`, `import_key`) | aba Serviços; nome repetido; busca; importação |
| `service_types` | GIN trigram em `search_text`; (`niche_id`, `position`) | sugestões e busca |
| `service_variants`, `service_addons` | (`service_id`, `position`) onde não excluído; único (`service_id`, `import_key`) | leitura do serviço; importação |
| `staff_members` | (`establishment_id`, `position`); único (`establishment_id`, `profile_id`) onde ligado; (`profile_id`) | equipe; ligação; helpers |
| `staff_services` | (`service_id`) | serviço visível |
| `business_hours`, `work_schedules` | a própria exclusão (GIST) | |
| `staff_time_off` | a própria exclusão; (`establishment_id`, `starts_at`) | agenda da spec 005 |
| `establishment_closures` | (`establishment_id`, `starts_on`, `ends_on`) onde vivo | aberto agora |
| `catalog_photos` | (`establishment_id`, `kind`, `position`) onde viva; (`staff_member_id`) onde viva; únicos parciais do logo, da capa, da foto do serviço e da foto da profissional | leituras; limites |
| `photo_authorizations` | único (`photo_id`) | |

## Seed (só banco local)

Os quatro salões fictícios da spec 001 ganham o catálogo dos três salões da demonstração
(`apps/cliente/lib/demo/`): serviços com opções e adicionais, equipe, quem faz o quê,
horários, um feriado aberto, um fechamento e ausências, sem fotos (o app mostra a imagem
do nicho e as iniciais). O seed também cria uma conta de admin de teste (e-mail `.test`,
com o papel `admin`), para a ferramenta de importação entrar no banco local pelo código
que cai no Mailpit. As fotos de demonstração entram no banco local pela própria
ferramenta de importação, com a planilha de exemplo dos testes dela
([quickstart.md](quickstart.md)). Nada disso vai para a nuvem; os testes pgTAP não
dependem do seed.
