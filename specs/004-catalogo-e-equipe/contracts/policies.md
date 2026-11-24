# Contrato: RLS, GRANT, helpers e Storage

O que cada tabela desta spec libera, para quem e por qual regra. Toda tabela tem
`ENABLE ROW LEVEL SECURITY`, as políticas e os `GRANT` na mesma migration que a cria
(`CLAUDE.md`, seção 7, regra 2).

Convenções (as da spec 001, mais três):

- "dona", "equipe", "admin" e "suporte com acesso" como na spec 001
  (`private.establishment_ids_for`, `private.is_platform_admin`,
  `private.has_support_access`); vínculo desativado não conta em nenhum helper;
- "gerência" = `establishment_id in (select private.establishment_ids_for('{owner,manager}'))`;
- "a própria profissional" = `staff_member_id in (select private.my_staff_member_ids())`;
- **visitante e cliente não leem nenhuma tabela desta spec**: só pelas funções de leitura
  pública ([public-read.md](public-read.md)). A guarda da spec 001 ("`anon` não tem
  privilégio em nenhuma tabela do `public`") continua valendo sem exceção;
- **nenhum `insert`, `update` nem `delete` direto** para `authenticated` nas tabelas
  novas: tudo pelas funções de [rpc.md](rpc.md). A guarda da spec 001 ("`authenticated`
  não faz `insert`, `delete` nem `truncate`") continua sem exceção;
- nenhum `GRANT` para `service_role`: nenhuma Edge Function usa estas tabelas.

## Helpers novos (schema `private`)

`stable`, `security definer`, `set search_path = ''`. `EXECUTE` só para
`authenticated`; entram na lista curta da guarda de `000_foundation`.

| Função | Devolve |
|---|---|
| `private.my_staff_member_ids()` | os registros ligados à conta de quem chama em salões onde ela tem vínculo ativo (a "profissional com login") |
| `private.can_upload_catalog_media(p_object_name text, p_metadata jsonb)`, `private.can_delete_catalog_media(p_object_name text)` | se quem chama pode enviar ou apagar aquele arquivo: a dona do salão do primeiro trecho do caminho; a própria profissional em `staff/<id dela>/`; o admin em qualquer caminho (a regra comum fica em `private.can_write_catalog_media`, sem `execute` para a API); mais o nome, a cota e a foto viva (Storage, abaixo) |
| `private.can_read_catalog_media(p_object_name text)` | se quem chama pode listar aquele arquivo: a equipe do salão e o admin (o público abre pelo endereço, sem listar) |

Funções internas sem `EXECUTE` para ninguém da API: as de trigger, as `private.apply_*`
das regras, `private.search_fold`, `private.is_open_at`, `private.closed_days`, os
helpers de visibilidade (`private.visible_service_ids`, `private.visible_staff_ids`,
`private.establishment_is_listed`, `private.is_bookable_service`,
`private.staff_does_service`...), `private.service_image_path`,
`private.staff_photo_path` e `private.detach_staff_records`. As funções de
leitura pública rodam como dono e chamam essas.

## Tabela por tabela

Quem lê, por política de `select` com `to authenticated`. `GRANT`: `select` para
`authenticated` em todas; nada para `anon`.

| Tabela | Dona | Gerência e recepção | Profissional com login | Admin | Suporte com acesso |
|---|---|---|---|---|---|
| `niches`, `service_types`, `holidays`, `cities` | todas as linhas | todas | todas | todas | todas |
| `plans` | todas | todas | todas | todas | todas |
| `subscriptions` | a do salão | não | não | todas | a do salão |
| `establishment_niches` | do salão | do salão | do salão | todas | do salão |
| `services`, `service_variants`, `service_addons` | do salão, inclusive pausados, excluídos e tirados do ar | do salão | do salão | todas | do salão |
| `staff_members` | do salão | do salão | do salão | todas | do salão |
| `staff_services` | do salão | do salão | do salão | todas | do salão |
| `business_hours`, `establishment_closures`, `establishment_holiday_openings` | do salão | do salão | do salão | todas | do salão |
| `work_schedules` | do salão | do salão | **só a dela** | todas | do salão |
| `staff_time_off` | do salão, com motivo | do salão, com motivo | **só as dela** | todas | do salão |
| `catalog_photos` | do salão, inclusive tiradas do ar, com o motivo | do salão | do salão | todas | do salão |
| `photo_authorizations` | do salão | não | as que ela declarou | todas | do salão |
| `catalog_imports` | do salão | não | não | todas | do salão |

Notas:

- A profissional não vê jornada nem ausência das colegas (PER-07: "não vê a agenda das
  colegas"). Vê os serviços e a equipe do salão, que são quase todos públicos (CHK002,
  CHK003).
- A gerência e recepção vê jornadas e ausências de todas: ela "vê e encaixa na agenda de
  todas" (spec 001) e lança ausências de qualquer profissional (Q5c).
- O suporte lê tudo do salão enquanto o acesso estiver aberto, e não muda nada
  (FR-054). O admin lê tudo de todos.
- A dona do Salão A, que também é profissional do Salão B, só vê no B o que a profissional
  vê (o papel vale por salão, spec 001).
- `staff_members.profile_id` é legível pela equipe do próprio salão, nunca pela leitura
  pública (FR-052). Os dados da conta (nome, celular, e-mail) continuam em `profiles`, que
  só a própria pessoa lê (spec 001).

### `establishments` (colunas novas)

- Leitura: as políticas da spec 001 (equipe, admin, suporte com acesso), sem mudança.
- `GRANT update` para `authenticated` nas colunas novas: `description`,
  `instagram_handle`, `amenities`, `payment_methods`, `goes_to_client`, `initials`, pela
  política `establishments_update_owner` da spec 001.
- `REVOKE update (logo_path, cover_path)`: as duas colunas passam a vir das fotos, por
  trigger (research R11).
- A guarda de colunas do teste `031_public_read` (spec 001) ganha as colunas novas na
  lista da tabela; a leitura pública da spec 001 não muda de colunas.

## Triggers

| Tabela | Trigger | Recusa ou faz |
|---|---|---|
| todas com `establishment_id` | `guard_establishment_open` (spec 001) | `establishment_closed` |
| todas | `set_updated_at` (spec 001) | |
| `establishments` | `validate_profile` | `invalid_description`, `invalid_instagram`, `invalid_initials`; dobra e ordena as listas |
| `services` | `validate` | as regras de uma linha (tamanhos, faixas, tipo do nicho); as do documento ficam na função |
| `staff_members` | `enforce_staff_limit` (`before insert or update of active`), com trava da linha do salão | `staff_limit_reached` |
| `staff_members` | `copy_business_hours` (`after insert`) | jornada nasce igual ao horário do salão |
| `staff_members` | `audit` | `staff_member.linked`, `.unlinked`, `.activated`, `.deactivated` |
| `invitations` | `link_staff_member_on_accept` (`after update of status`) | liga o registro; `staff_member_already_linked`, `account_already_linked` |
| `business_hours`, `work_schedules` | `check_schedule_inside_hours` (constraint trigger adiado) | `work_schedule_outside_business_hours` |
| `catalog_photos` | `enforce_photo_limits` | `photo_limit_reached` |
| `catalog_photos` | `sync_brand_paths` (`after`) | mantém `establishments.logo_path` e `cover_path` |
| `catalog_photos`, `services` | `audit_moderation` | `moderation.taken_down`, `moderation.restored` |
| `subscriptions` | `audit` | `subscription.plan_set` |
| `catalog_imports` | `audit` | `catalog_import.applied` |
| `profiles` (C12) | `detach_staff_records` (`after update of deleted_at`) | desliga os registros da conta excluída |

## Storage

Buckets criados por migration (`insert into storage.buckets`), com as políticas em
`storage.objects` na mesma migration.

| Bucket | `public` | Tamanho máximo | Tipos aceitos |
|---|---|---|---|
| `catalog-media` | `true` | 5 MB | `image/jpeg`, `image/png`, `image/webp` |
| `catalog-held` | `false` | 5 MB | os mesmos |

O bucket guarda só as versões publicadas (2.048 px e 800 px em JPEG), nunca o arquivo de
origem da dona (até 15 MB, Q8d): quem envia reduz antes (data-model.md). Uma foto real de
2.048 × 2.048 em JPEG qualidade 82 tem de 1 a 2 MB; nem ruído puro, o pior caso, passa de
2,9 MB com croma 4:2:0 (6,1 MB com 4:4:4), medido com o pacote `image` da ferramenta, que
codifica em 4:2:0 e baixa a qualidade se uma versão ainda passar do limite (revisão de
segurança, achado A).

### Políticas em `storage.objects`

| Política | Papel | Operação | Regra |
|---|---|---|---|
| `catalog_media_insert` | `authenticated` | `insert` | `bucket_id = 'catalog-media' and private.can_upload_catalog_media(name, metadata)`: quem pode escrever o caminho (`can_write_catalog_media`, interno), um nome que nenhuma linha de `catalog_photos` usou, viva ou excluída, versão grande ou pequena, e a cota da dona com este arquivo; o admin não tem nem nome nem cota |
| `catalog_media_delete` | `authenticated` | `delete` | `bucket_id = 'catalog-media' and private.can_delete_catalog_media(name)`: quem pode escrever o caminho, nenhuma foto viva usa o arquivo (a linha sai primeiro, por `delete_photo`) e nenhuma foto tirada do ar usa, excluída ou não (achado C); o admin pode sempre |
| `catalog_media_select` | `authenticated` | `select` | `bucket_id = 'catalog-media' and private.can_read_catalog_media(name)` (listar e copiar; abrir pelo endereço público não passa por aqui) |
| `catalog_held_select`, `catalog_held_insert`, `catalog_held_delete` | `authenticated` | `select`, `insert`, `delete` | `bucket_id = 'catalog-held' and (select private.is_platform_admin())` |

- Sem `update`: nenhum arquivo é sobrescrito (cada versão nova tem nome novo). Com o nome
  que nunca volta e o apagamento só do que nenhuma foto viva usa (revisão de segurança,
  achado 4), ninguém troca uma foto já aprovada por outra no mesmo endereço, nem apagando
  e enviando de novo. `catalog_photos.path` é único: um arquivo é de uma foto só.
- Sem política para `anon`: o visitante abre o arquivo pelo endereço público, mas não
  lista o bucket (FR-038).
- O primeiro trecho do caminho é o `establishment_id`; o helper confere que é um salão em
  que quem chama tem o papel, e que o salão não está encerrado.
- **Nome do arquivo** (FR-038; nova revisão, achado F): `<uuid do salão>/<área>/<uuid
  aleatório>.jpg` (e `.sm.jpg`), com os ids no formato canônico e o nome no formato de um
  uuid aleatório (versão 4, minúsculas): 36 hífens, uma palavra ou um uuid de outra versão
  são recusados no envio (`catalog_media_insert`) e na linha (`invalid_media_path`). O
  banco não distingue um nome sorteado de um escolhido com esse formato: quem envia sorteia
  (`gen_random_uuid` no banco, `Random.secure` na ferramenta).
- Imagens dos nichos (`niches/`): só o admin.
- **Cota por dona** (revisão de segurança, achado 3; nova revisão, achado A):
  `catalog_media_insert` chama `private.can_upload_catalog_media`, que soma
  `can_write_catalog_media` e a cota da dona da organização do salão
  (`organizations.owner_profile_id`), contando **todos os salões dela, inclusive os
  encerrados**: com a cota por salão, encerrar um rascunho liberava uma vaga no limite de
  3 rascunhos e dava uma cota nova (uma conta guardou 810 arquivos). Contam os arquivos e
  os bytes (`metadata->>'size'` de cada arquivo em `catalog-media/<salão>/`, as duas
  versões; arquivo sem tamanho declarado conta 5 MB):

  | Situação da dona | Arquivos | Bytes |
  |---|---|---|
  | nenhum salão aprovado ou suspenso | 400 | 300 MB |
  | algum salão aprovado ou suspenso | 3.000 | 2 GB |

  300 MB cabem com folga a importação de um salão típico (cerca de 120 fotos, as duas
  versões, abaixo de 200 MB); 2 GB cabem um catálogo cheio (750 fotos) e um segundo
  salão. O arquivo novo conta pelo tamanho que a API do Storage declara: o
  `contentLength` na conferência antes do envio e o `size` real na conferência depois.
- **Envios ao mesmo tempo**: a conferência trava a cota da dona
  (`pg_advisory_xact_lock`), então dois envios dela são conferidos um de cada vez. A API
  do Storage confere a política num savepoint que ela desfaz e grava a linha logo depois,
  com o papel dela (`uploader.completeUpload` da storage-api); a trava dura só a
  conferência, e dois envios que passem por ela antes de qualquer um gravar ainda podem
  passar da cota em um arquivo cada (no máximo 5 MB cada). Fechar essa janela pediria um
  trigger em `storage.objects`, tabela do serviço do Storage que as migrations não mudam.
- **Tipo do arquivo**: só o `allowed_mime_types` do bucket (JPEG, PNG e WebP) e o nome
  terminado em `.jpg`; uma política não confere o tipo declarado, porque a API do Storage
  testa o `insert` antes de conhecer os metadados do arquivo.
- **Arquivo sem foto**: `admin_list_unregistered_media` lista o que está em
  `catalog-media` há mais de uma hora sem linha viva em `catalog_photos`; o `reconcile` da
  ferramenta do admin apaga, rodando ao menos uma vez por dia (prazo de 24 horas). Uma
  Edge Function agendada assume isso quando o app Negócios enviar fotos (ADR-0028).
- **Salão encerrado**: `admin_list_closed_media` lista todos os arquivos de
  `catalog-media` de salões encerrados (o encerrado não volta, spec 001), com ou sem foto
  viva; o `reconcile` apaga também, e a cota da dona volta a ter espaço. As linhas ficam,
  como histórico do salão. `catalog-held` fica fora: é privado, e o que o admin tirou do
  ar fica com ele.

### Mover para fora do ar (research R11)

Tirar do ar: a função do banco marca a linha (some das leituras na hora) e a ferramenta do
admin copia as duas versões para `catalog-held` e apaga as de `catalog-media` (sem
política de `update`, o `move` do Storage não passa; cópia e apagamento passam pelas
políticas acima). Devolver: o caminho inverso. O endereço antigo
para de abrir assim que o arquivo sai e, no máximo, quando vence o cache de 1 hora; bem
dentro das 24 horas do FR-037. A conferência (`reconcile`) acha e corrige o que tiver
ficado no bucket errado.

## O que os testes de isolamento provam

Uma seção em `070_isolation` para cada tabela nova com `establishment_id`
(`subscriptions`, `establishment_niches`, `services`, `service_variants`,
`service_addons`, `staff_members`, `staff_services`, `business_hours`, `work_schedules`,
`establishment_closures`, `establishment_holiday_openings`, `staff_time_off`,
`catalog_photos`, `photo_authorizations`, `catalog_imports`) e uma para os arquivos:

| Quem | Tenta | Esperado |
|---|---|---|
| dona, gerência e profissional do A | ler linhas do B | zero linhas |
| dona do A | `insert`, `update` ou `delete` direto em qualquer tabela | erro de permissão (sem grant) |
| dona do A | chamar qualquer função com um id do B (serviço, profissional, foto, ausência, convite) | `42501` |
| dona do A | gravar um serviço do A com tipo válido e uma opção que aponta para um serviço do B (documento forjado) | recusado pela chave composta, nada muda no B |
| dona do A e profissional do B (mesma pessoa) | mudar serviço, jornada ou ausência de outra pessoa no B | `42501` |
| profissional do A | ler jornada ou ausência de uma colega do A | zero linhas |
| pessoa com vínculo desativado no A | ler ou mudar o A, inclusive o próprio perfil de profissional | como quem não tem vínculo |
| dona do A | enviar ou apagar arquivo em `catalog-media/<id do B>/...` | recusado pela política |
| profissional do A | enviar arquivo em `staff/<id de uma colega>/` ou `gallery/` | recusado |
| visitante | ler qualquer tabela desta spec | erro de permissão |
| suporte com acesso ao A | ler o A; mudar qualquer coisa | lê; `42501` |
| qualquer pessoa | mudar o catálogo de um salão encerrado | `establishment_closed` |
