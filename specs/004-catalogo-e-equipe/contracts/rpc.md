# Contrato: funções que gravam o catálogo (RPC)

As funções que criam e mudam serviços, equipe, horários, ausências, fotos, planos e a
taxonomia. São a única forma de escrever nas tabelas desta spec (research R1). Nenhuma
tela do app da cliente as chama: elas existem para as regras valerem em qualquer caminho
(o app Negócios na Fase 4, a importação agora) e são provadas pelos testes do banco,
agindo como cada tipo de pessoa. As leituras públicas estão em
[public-read.md](public-read.md); a importação, em [import.md](import.md).

## Regras comuns (iguais às da spec 001)

- `SECURITY DEFINER`, `SET search_path = ''`, nomes qualificados, `GRANT EXECUTE` só para
  `authenticated` (nenhuma para `anon`, nenhuma para `service_role`).
- Ordem dentro de cada função: logada (`42501`), registro existe (`P0002`), papel
  **naquele salão** (`42501`), salão não encerrado (`establishment_closed`), regra de
  negócio (`P0001` com o código), mudança.
- **Documento inteiro**: as funções `save_*` recebem o item com os filhos num `jsonb` (o
  serviço com as opções e os adicionais; a semana inteira de horários) e gravam tudo ou
  nada. Item novo pode vir com o `id` gerado pelo cliente: gravar de novo o mesmo
  documento atualiza a mesma linha, sem duplicar (o "toque duplo" do `WORKFLOW.md` 4.5,
  do lado do banco).
- Exclusão sempre lógica (`deleted_at`).
- As regras ficam em funções internas (`private.apply_service`, `private.apply_staff_member`,
  `private.apply_week_hours`...) que as funções públicas e a importação chamam: as mesmas
  regras nos dois caminhos (FR-057).
- Violação de exclusão (`23P01`) nunca sai crua: o ADR-0019 a traduz como
  `slot_unavailable`, que é da agenda. As funções conferem antes e, como segunda barreira,
  capturam `exclusion_violation` e devolvem o código desta spec (research R17).

## Quem chama o quê (FR-021)

| Função | Dona | Gerência e recepção | Profissional com login | Admin | Suporte |
|---|---|---|---|---|---|
| serviços, opções, adicionais, ordem | sim | não | não | só pela importação | não |
| cadastrar e ativar profissional, quem faz o quê, ligar e desligar conta | sim | não | não | só pela importação | não |
| perfil público da profissional (especialidades, apresentação) | sim | não | **o dela** | só pela importação | não |
| foto e portfólio da profissional | sim | não | **os dela** | só pela importação | não |
| horário do salão, jornadas, fechamentos, feriados | sim | não | não | só pela importação | não |
| ausências | sim | **de qualquer profissional** | **as dela** | não | não |
| logo, capa, galeria, foto de serviço | sim | não | não | só pela importação | não |
| perfil público do salão (descrição, Instagram, comodidades, pagamentos, "vai até a cliente", iniciais) | edição direta | não | não | só pela importação | não |
| tirar do ar e devolver | não | não | não | sim | não |
| planos e plano do salão | não | não | não | sim | não |
| nichos, tipos e feriados | não | não | não | sim | não |

"Profissional com login" = registro ligado à conta de quem chama e vínculo ativo no
mesmo salão, com qualquer papel (a dona e a gerência que atendem também editam o próprio
perfil por aqui).

## Serviços (US-021)

### `save_service(p_establishment_id uuid, p_service jsonb) returns uuid`

- **Quem**: a dona.
- **Faz**: cria ou atualiza o serviço com as opções e os adicionais. Campos: `id`
  (opcional), `service_type_id`, `name`, `description`, `preparation_note`,
  `price_mode`, `price_cents`, `duration_minutes`, `options_title`,
  `buffer_after_minutes`, `maintenance_cycle_days`, `variants[]` (`id`, `name`,
  `duration_minutes`, `price_cents`), `addons[]` (`id`, `name`,
  `duration_minutes`, `price_cents`, o que o adicional acrescenta). A ordem das listas é a ordem gravada.
  Opção ou adicional que não veio é excluído logicamente. Serviço novo vai para o fim do
  nicho, ativo.
- **Erros**: `service_type_inactive`, `invalid_service_name`, `service_name_taken`,
  `price_required`, `price_not_allowed`, `invalid_price`, `invalid_duration`,
  `variants_too_few`, `variant_incomplete`, `variants_not_allowed`, `addons_not_allowed`,
  `too_many_items`, `invalid_buffer`, `invalid_maintenance_cycle`, `text_too_long` (o
  `detail` diz o campo), `service_deleted`.

### `set_service_status(p_service_id uuid, p_status service_status)`

- **Quem**: a dona. **Faz**: pausa, reativa ou exclui. Reativar volta ao mesmo lugar
  da ordem. Excluir preenche `deleted_at`, tira o serviço das ligações de quem faz o quê
  e não volta.
- **Erros**: `service_deleted`, `invalid_status_transition`.

### `reorder_services(p_establishment_id uuid, p_niche_id uuid, p_service_ids uuid[])`

- **Quem**: a dona. **Faz**: grava a ordem dos serviços do nicho. A lista precisa ter
  exatamente os serviços vivos do nicho (`invalid_order`).

### `reorder_niches(p_establishment_id uuid, p_niche_ids uuid[])`

- **Quem**: a dona. **Faz**: grava a ordem das categorias (FR-011).

## Equipe (US-022)

### `save_staff_member(p_establishment_id uuid, p_staff jsonb) returns uuid`

- **Quem**: a dona.
- **Faz**: cria ou atualiza `display_name`, `role_short`, `role_long`, `bio`,
  `position`. Profissional nova nasce ativa (conta para o limite) e com a jornada igual
  ao horário do salão.
- **Erros**: `invalid_display_name`, `text_too_long`, `vetoed_term`, `staff_limit_reached`
  (o `detail` traz o código do plano seguinte, ou nada no Jardim).

### `update_staff_profile(p_staff_member_id uuid, p_profile jsonb)`

- **Quem**: a dona, ou a própria profissional com login (Q5c).
- **Faz**: muda só `role_short`, `role_long` e `bio`. Sem aprovação da dona. Vale a última
  gravação (caso de borda da spec).
- **Erros**: `text_too_long`, `vetoed_term` (o `detail` diz o campo).

### `set_staff_member_active(p_staff_member_id uuid, p_active boolean)`

- **Quem**: a dona. **Faz**: ativa ou desativa. Ativar confere o limite do plano.
- **Histórico**: `staff_member.activated` ou `staff_member.deactivated`.
- **Erros**: `staff_limit_reached`.

### `set_staff_services(p_staff_member_id uuid, p_service_ids uuid[])`

- **Quem**: a dona. **Faz**: troca a lista de serviços que ela faz. Só serviços vivos do
  mesmo salão (`staff_service_mismatch`).

### `link_staff_member(p_staff_member_id uuid, p_membership_id uuid)`

- **Quem**: a dona.
- **Faz**: liga o registro à conta de um vínculo **ativo** do mesmo salão: a própria dona
  (PER-04), a gerência que atende (Q5e) ou uma profissional que entrou por um convite sem
  registro (CHK007).
- **Histórico**: `staff_member.linked`.
- **Erros**: `membership_not_active`, `staff_member_already_linked`,
  `account_already_linked`.

### `unlink_staff_member(p_staff_member_id uuid)`

- **Quem**: a dona. **Faz**: desliga a conta; o registro fica, sem login.
- **Histórico**: `staff_member.unlinked`.

### Convite que aponta para um registro (spec 001)

`create_invitation` ganha um parâmetro: `create_invitation(p_establishment_id uuid,
p_role membership_role, p_email text default null, p_staff_member_id uuid default
null)`. A versão de três parâmetros sai na mesma migration (nenhum app a chama ainda).

- Papel `professional`: `p_staff_member_id` obrigatório (`staff_member_required`).
- Papel `manager`: opcional (Q5e).
- O registro precisa ser do mesmo salão e estar sem conta (`staff_member_already_linked`).
- Ao virar `accepted` (aceite por e-mail ou confirmação da dona), um trigger liga o
  registro a quem aceitou e grava `staff_member.linked`. As funções de aceite da spec 001
  não mudam.

## Horários e ausências (US-023)

### `set_business_hours(p_establishment_id uuid, p_week jsonb)`

- **Quem**: a dona.
- **Faz**: troca a semana inteira do salão. `p_week` é uma lista de faixas
  `{weekday, starts_at, ends_at}` (`HH:MM`); dia que não aparece fica fechado.
- **Erros**: `invalid_weekday`, `invalid_time_range`, `hours_overlap`,
  `work_schedule_outside_business_hours` (o `detail` lista os registros e os dias que
  ficariam de fora; pergunta P1 do plano).

### `set_work_schedule(p_staff_member_id uuid, p_week jsonb)`

- **Quem**: a dona. **Faz**: troca a jornada da semana dela, no mesmo formato.
- **Erros**: os mesmos, com `work_schedule_outside_business_hours` para faixa fora do
  horário do salão (US-023, cenário 4).

### `add_establishment_closure(p_establishment_id uuid, p_starts_on date, p_ends_on date, p_note text default null) returns uuid`

- **Quem**: a dona. **Faz**: fecha o salão nesses dias (recesso, feriado municipal).
- **Erros**: `invalid_closure_range`, `text_too_long`.

### `remove_establishment_closure(p_closure_id uuid)`

- **Quem**: a dona. **Faz**: exclusão lógica.

### `set_holiday_opening(p_establishment_id uuid, p_holiday_id uuid, p_opens boolean)`

- **Quem**: a dona. **Faz**: escolhe abrir (ou voltar a fechar) num feriado nacional.

### `create_time_off(p_staff_member_id uuid, p_kind time_off_kind, p_starts_at timestamptz, p_ends_at timestamptz, p_all_day boolean default false, p_reason text default null, p_id uuid default null) returns uuid`

- **Quem**: a dona, a gerência e recepção (de qualquer profissional) e a própria
  profissional com login (só para si).
- **Faz**: lança a ausência. Com `p_all_day`, as datas de início e fim são lidas como dias
  locais no fuso do salão e gravadas de meia-noite a meia-noite.
- **Erros**: `invalid_time_off_range`, `time_off_overlaps`, `text_too_long`. A spec 005
  acrescenta a recusa por agendamento marcado ([spec-005.md](spec-005.md)).

### `cancel_time_off(p_time_off_id uuid)`

- **Quem**: os mesmos. **Faz**: exclusão lógica.

## Fotos (US-028)

O arquivo vai primeiro para o Storage, com as regras de
[policies.md](policies.md#storage); a função grava a linha. Ao apagar, a função devolve
os caminhos para quem chamou tirar os arquivos do Storage.

### `add_photo(p_establishment_id uuid, p_photo jsonb) returns table (photo_id uuid, replaced_paths text[])`

- **Quem**: a dona para todos os tipos; a profissional com login só para `staff` e
  `portfolio` dela.
- **Faz**: grava a foto publicada. Campos: `id`, `kind`, `path`, `width`, `height`,
  `byte_size`, `source_hash`, `description`, `service_id`, `staff_member_id`, `title`,
  `tag`, `position`, `authorization` (`{statement_version}`, obrigatória em todo tipo de
  foto: decisão do dono em 26/11/2026). Logo, capa, foto de serviço e foto da profissional substituem a anterior,
  que é excluída logicamente e volta nos caminhos a apagar.
- **Uma foto, um arquivo** (revisão de segurança, achado B): gravar de novo uma foto
  (mesmo `id`) muda só os dados dela; outro `path` é recusado com `invalid_media_path` e
  `detail` = `path_changed`. Arquivo novo é foto nova: sem `id`, e a antiga sai por
  `delete_photo` (ou pela substituição, nos tipos de uma foto só). Assim nenhum nome volta
  a uma linha, e o arquivo de uma foto aprovada não é trocado apagando e enviando de novo.
  Na importação, a foto de um código que chega com outro arquivo é excluída (os caminhos
  voltam para apagar) e uma linha nova é gravada com o mesmo código.
- **Foto tirada do ar fica com o admin** (achado C): a substituição pula a foto tirada do
  ar, que continua como está (não é excluída nem volta nos caminhos a apagar), e a nova
  entra ao lado dela; a vaga de logo, capa, foto do serviço e da profissional é só da foto
  publicada. Na importação, o código de uma foto tirada do ar que chega com outro arquivo
  vira foto nova; o mesmo arquivo de origem (`source_hash`) com outro nome é `taken_down`.
- **Erros**: `invalid_media_path` (`detail`: `path_used` para um arquivo que outra foto
  já usou; `path_changed`), `photo_limit_reached`, `photo_authorization_required`,
  `portfolio_service_required`, `portfolio_service_not_done`, `text_too_long`.
- **Retorno**: o `id` da foto e os caminhos da foto substituída, para quem chamou apagar
  do Storage.

### `update_photo(p_photo_id uuid, p_fields jsonb)`

- **Quem**: os mesmos. **Faz**: muda `description`, `title`, `tag` e, no portfólio,
  `service_id` (com a mesma regra).

### `reorder_photos(p_establishment_id uuid, p_kind photo_kind, p_photo_ids uuid[], p_staff_member_id uuid default null)`

- **Quem**: os mesmos. **Faz**: ordem da galeria (FR-032) ou do portfólio dela.

### `delete_photo(p_photo_id uuid) returns text[]`

- **Quem**: os mesmos. **Faz**: exclusão lógica. **Retorno**: os caminhos das duas
  versões, para quem chamou apagar do Storage em seguida (FR-037). A ferramenta de
  conferência ([import.md](import.md#conferência)) apaga o que tiver sobrado.

### `list_replaced_media(p_establishment_id uuid) returns table (photo_id uuid, path text, bucket text)`

- **Quem**: a dona e o admin. **Faz**: lista os arquivos de fotos excluídas ainda no
  Storage, para a limpeza.

### `admin_list_unregistered_media(p_older_than interval default '1 hour')` e `admin_list_closed_media()`, `returns table (bucket text, name text, created_at timestamptz)`

- **Quem**: só o admin (`42501`). **Faz**: a primeira lista os arquivos de
  `catalog-media` sem linha viva em `catalog_photos` há mais de `p_older_than`; a segunda,
  todos os arquivos de `catalog-media` de salões encerrados (revisão de segurança, achado
  A), fora as fotos tiradas do ar (vão para `catalog-held`). O `reconcile` da ferramenta
  apaga os dois ([import.md](import.md#conferência)).

### `admin_plan_media_reconcile(p_older_than interval default '1 hour') returns table (action text, bucket text, name text, reason text)`

- **Quem**: só o admin (`42501`). **Faz**: diz o que o `reconcile` faz com cada arquivo dos
  dois buckets, lido contra a linha da foto (um caminho é de uma linha só). `delete`:
  arquivo sem linha com mais de `p_older_than` (`unregistered`), arquivo de salão encerrado
  (`closed_establishment`) e foto excluída (`deleted_photo`); `hold`: foto tirada do ar
  com arquivo ainda público (`taken_down`: copiar para `catalog-held` e apagar de
  `catalog-media`); `release`: foto publicada com arquivo em `catalog-held` (`restored`:
  o caminho inverso); `missing`: versão de foto publicada de salão aberto que não está em
  bucket nenhum (`no_file`, só avisa). Foto tirada do ar nunca é apagada aqui, e as imagens
  dos nichos ficam fora. Os `delete` cobrem tudo o que `admin_list_unregistered_media` e
  `admin_list_closed_media` listam (teste `117`).

## Perfil público do salão (edição direta)

A dona grava `description`, `instagram_handle`, `amenities`, `payment_methods`,
`goes_to_client` e `initials` direto em `establishments`, como os dados comuns da spec 001.
O trigger de validação recusa com `invalid_description`, `invalid_instagram`,
`invalid_initials` e `vetoed_term` (nome, descrição e frase, com o campo no `detail`,
conferidos quando mudam; o nome também em `create_establishment` e na importação, decisão
do dono de 26/11/2026). `logo_path` e `cover_path` deixam de aceitar escrita direta: passam
pelas fotos.

## Admin: moderação (FR-036)

| Função | Faz | Histórico | Erros |
|---|---|---|---|
| `admin_take_down_photo(p_photo_id uuid, p_reason text)` | marca a foto tirada do ar; some das leituras na hora; a ferramenta move o arquivo para `catalog-held` | `moderation.taken_down` | `reason_required`, `reason_too_short`, `already_taken_down` |
| `admin_restore_photo(p_photo_id uuid)` | devolve; a ferramenta traz o arquivo de volta. Se a dona publicou outra no lugar enquanto ela estava fora do ar (logo, capa, foto do serviço ou da profissional, ou outro arquivo do mesmo código da importação), ela volta excluída: a nova fica, e os arquivos da antiga seguem a limpeza (achado C) | `moderation.restored` | `not_taken_down` |
| `admin_take_down_service(p_service_id uuid, p_reason text)` | marca o serviço tirado do ar; a dona não desfaz | `moderation.taken_down` | os mesmos |
| `admin_restore_service(p_service_id uuid)` | devolve | `moderation.restored` | `not_taken_down` |

Motivo de pelo menos 10 caracteres. A dona lê o motivo na linha (`taken_down_reason`) e
no histórico do salão.

## Admin: planos (Q4)

| Função | Faz | Histórico | Erros |
|---|---|---|---|
| `admin_update_plan(p_code text, p_name text, p_max_active_staff int)` | muda nome e limite de um plano; ninguém é desativado | nenhum (dado da plataforma) | `plan_not_found`, `invalid_name`, `invalid_limit` |
| `admin_set_establishment_plan(p_establishment_id uuid, p_plan_code text)` | define ou troca o plano do salão; nada é desativado | `subscription.plan_set` | `plan_not_found` |

## Admin: taxonomia e feriados (US-029, FR-026)

| Função | Faz | Erros |
|---|---|---|
| `admin_save_niche(p_niche jsonb) returns uuid` | cria ou muda nome, imagem e ordem | `invalid_name`, `already_exists` |
| `admin_save_service_type(p_type jsonb) returns uuid` | cria ou muda nome, sinônimos, ordem; nunca muda o nicho de um tipo em uso (`service_type_in_use`) | `invalid_name`, `already_exists`, `service_type_in_use` |
| `admin_set_service_type_active(p_service_type_id uuid, p_active boolean)` | desativa ou reativa; o "Outro" não desativa (`service_type_required`) | `service_type_required` |
| `admin_save_holiday(p_holiday_date date, p_name text, p_active boolean)` | acrescenta ou desliga um feriado nacional | `invalid_name` |

Sem histórico no MVP: são dados da plataforma, sem dado pessoal, e só o admin muda.

## Admin: importação e a exceção à spec 001 (Q1, FR-059)

Em [import.md](import.md#funções-do-banco): `admin_get_import_state`,
`admin_import_catalog` e `admin_set_listed`.

> **Nota (spec 009):** a partir da spec 009, a ferramenta chama `admin_import_salon_catalog`, com a trava de salão editado (`salon_edited_since_import`) e a opção `--replace-salon-edits`; a `admin_import_catalog` perde o `execute` de `authenticated`.

## Envio para análise (FR-060)

`private.missing_requirements` (spec 001) é substituída, com a mesma assinatura, e
acrescenta quatro chaves às sete da spec 001:

| Chave | Falta quando |
|---|---|
| `service` | nenhum serviço `active` com uma profissional `active` que o faça |
| `business_hours` | nenhum dia com faixa no horário do salão |
| `cover` | sem capa publicada |
| `accent_color` | sem cor |

`establishment_missing_requirements`, `submit_establishment_for_review` e
`approve_establishment` passam a conferir as onze, sem mudar de forma. O app traduz cada
chave pelo ARB.

## Códigos novos (`P0001`)

Entram em `ConflictCodes` (`horelia_core`) só os que uma tela do app da cliente mostra
(busca: `location_required`, `invalid_filter`); os da dona entram com o app
Negócios.

| Código | Quando |
|---|---|
| `service_type_inactive` | serviço novo num tipo desativado |
| `service_type_required`, `service_type_in_use` | desativar o "Outro"; mover um tipo em uso |
| `invalid_service_name`, `service_name_taken` | nome fora do tamanho; o mesmo nome no mesmo nicho do salão |
| `price_required`, `price_not_allowed`, `invalid_price` | preço faltando, sobrando ou fora do limite |
| `invalid_duration`, `invalid_buffer`, `invalid_maintenance_cycle` | medidas fora das faixas da spec |
| `variants_too_few`, `variant_incomplete`, `variants_not_allowed`, `addons_not_allowed`, `too_many_items` | regras das opções e dos adicionais |
| `service_deleted` | mexer num serviço excluído |
| `invalid_order` | ordem com itens faltando ou de fora |
| `invalid_display_name` | nome de exibição fora do tamanho |
| `staff_limit_reached` | ativar acima do limite do plano |
| `staff_member_required` | convite de profissional sem registro |
| `staff_member_already_linked`, `account_already_linked`, `membership_not_active` | regras da ligação com a conta |
| `staff_service_mismatch` | serviço de outro salão ou excluído |
| `invalid_weekday`, `invalid_time_range`, `hours_overlap` | faixas de horário |
| `work_schedule_outside_business_hours` | jornada fora do horário do salão |
| `invalid_closure_range`, `invalid_time_off_range`, `time_off_overlaps` | fechamentos e ausências |
| `invalid_media_path`, `photo_limit_reached`, `photo_authorization_required`, `portfolio_service_required`, `portfolio_service_not_done` | fotos |
| `invalid_description`, `invalid_instagram`, `invalid_initials`, `text_too_long` | textos |
| `already_taken_down`, `not_taken_down`, `reason_too_short` | moderação (`reason_required` já existe) |
| `plan_not_found`, `invalid_limit` | planos |
| `import_invalid`, `owner_account_not_found`, `owner_account_not_eligible`, `establishment_not_imported` | importação ([import.md](import.md)) |
| `location_required`, `invalid_filter` | busca ([public-read.md](public-read.md)) |
| `vetoed_term` | nome, descrição, aviso, pergunta das opções, opção ou adicional do serviço; especialidade, especialidade longa ou apresentação da profissional; nome, descrição ou frase do salão, com termo de harmonização ou injetável, com erro de grafia ou não (o `detail` diz o campo, fora do serviço). "botox capilar" passa, e "harmoniza" (verbo, como o visagismo fala) também; "preenchimento" passa no campo que também fala de sobrancelha ou henna, em qualquer ordem, e sozinho ou com lábio ou rosto continua vetado (outro termo vetado no mesmo texto ainda recusa); "botulínica" sozinha é vetada (revisão de segurança, achado 6; nova revisão, achado D; decisões do dono de 26/11/2026) |
| `taken_down` | excluir um serviço ou apagar uma foto que o admin tirou do ar (achado 5); na importação, mandar o arquivo de origem de uma foto tirada do ar com outro nome (achado C) |
| `photo_authorization_immutable` | mudar ou apagar uma declaração de autorização (achado 7) |
| `title_required`, `service_type_not_found`, `holiday_not_found`, `invalid_document` | foto do portfólio sem título; importação (notas de [tasks.md](../tasks.md)) |
