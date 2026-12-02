# Research: Horélia Negócios, serviços, equipe e horários pelo salão

**Plano**: [plan.md](plan.md) · **Spec**: [spec.md](spec.md) · **Data**: 02/12/2026

Cada decisão técnica do plano, com o que foi escolhido, por quê e o que ficou de fora. O
levantamento do que já existe foi feito no repositório em 02/12/2026, na `main` com as
migrations até `20261202130100` (spec 007 e frente F30 na nuvem).

## Passagem do `/speckit-clarify` (02/12/2026)

Rodada sem ninguém para responder: o dono aprovou as oito escolhas da spec "como
recomendado" no mesmo dia, e o que restava ambíguo virou decisão técnica (abaixo) ou escolha
do plano para o dono ([`checklists/escolhas-do-plano.md`](checklists/escolhas-do-plano.md)).
Nenhuma regra foi inventada, e a spec não foi mudada além das respostas.

| Categoria | Situação | Para onde foi |
|---|---|---|
| Escopo, papéis, fora do escopo | claro (escolha 1A; fronteiras com 004, 005, 008 e 010) | n/a |
| Dados: o que é "salão editou" para a trava da importação | parcial | R9 |
| Dados: o que "apagar dados pessoais" apaga (declaração de autorização, histórico, arquivos) | parcial | R8 |
| Fluxo: onde a dona decide, depois, os horários atingidos ("o salão vê a lista para decidir", spec 005 Q5) | **faltava** | escolha do plano P1 |
| Fluxo: diminuir a jornada de uma profissional (não o horário do salão) com horários marcados | parcial (005 Q5 aceita; a 009 pede a prévia no FR-003) | R4 |
| Fluxo: o ajuste da escolha 3B quando a faixa nova não cruza a jornada | parcial | R5 |
| Desempenho da prévia | não dito | R3 (meta do plano) |
| Concorrência entre prévia e confirmação | claro (regra 17, casos de borda) | R3 |
| Fotos na web (formato, tamanho, versão pequena) | parcial (004 decidiu para a importação e a 007 para o celular) | R11 |
| Navegação do Negócios com as telas novas | não dito | R13 e prancha NGW-06 |
| Conta excluída de uma profissional | claro (004 FR-017), faltava o resumo | R8 |

## R1. Usar as funções que já existem, sem regra nova no app

**Decisão.** Toda gravação desta spec passa pelas funções das specs 004 e 005 que já estão
no banco (`save_service`, `set_service_status`, `reorder_services`, `reorder_niches`,
`save_staff_member`, `update_staff_profile`, `set_staff_member_active`, `set_staff_services`,
`set_work_schedule`, `add_establishment_closure`, `remove_establishment_closure`,
`set_holiday_opening`, `create_time_off`, `cancel_time_off`, `update_booking_rules`,
`add_photo`, `update_photo`, `delete_photo`, `reorder_photos`) e pela edição direta das
colunas de identidade de `establishments`, que a spec 001 e a 004 já liberaram para a dona
com RLS e `GRANT update (...)`. O plano só acrescenta o que falta (FR-001).

**Por quê.** As recusas, o limite do plano, o veto de termos, o contraste da cor, as
declarações de foto, os fechamentos sobre horário marcado e a recusa de folga em cadastro
desativado (F30) já estão provados por pgTAP (`101` a `135`). Reescrever em funções "do
Negócios" duplicaria regra e teste.

**Alternativas.** Uma camada de funções `negocios_*` que embrulha as da 004: mais código,
nenhum ganho de segurança (as da 004 já conferem o papel). Rejeitada (princípio IX).

**O que falta e entra** (detalhe em [data-model.md](data-model.md)): leituras por tela com
os avisos já calculados (R2), a prévia do que uma mudança atinge (R3), a marca
`staff_service_removed` na agenda (R4), o ajuste das jornadas junto com o horário do salão
(R5), quem faz o serviço a partir do serviço e a ordem da equipe (R6), "Eu também atendo"
numa ação só (R7), apagar os dados de quem saiu (R8), a trava da importação (R9) e a contagem
das folgas perdidas no resumo da importação (R10).

## R2. Leituras por tela, por função

**Decisão.** Cinco leituras novas, `security definer`, que conferem o papel e devolvem o que
a tela mostra, já com os avisos calculados no banco: `get_salon_services`, `get_salon_team`,
`get_salon_schedule`, `get_salon_identity` e `get_booking_rules` ([contracts/rpc.md](contracts/rpc.md)).
Cada uma recusa `not_found` para salão sem vínculo (o mesmo código de "não existe", para não
revelar salão de outra), aceita o suporte com acesso aberto (só leitura) e mostra ao salão
encerrado, como pede o FR-040.

**Por quê.** Os avisos "Ninguém faz este serviço", "Sem horário para agendar", "4 de 3 ativas
no plano Flor", o motivo de quem tirou do ar e a cor escurecida dependem de regras que já
estão no banco (`private.is_bookable_service`, `private.establishment_plan`,
`private.visible_service_ids`). Calcular no app repetiria regra (regra 17). É o mesmo padrão
de `get_salon_agenda` (005) e `list_salon_reviews` (007).

**Alternativas.** Ler as tabelas direto com RLS (as políticas `*_select_team` existem): o app
teria de juntar oito tabelas e refazer os avisos; e a profissional veria os motivos das
folgas das colegas se uma política fosse escrita errado no app. Rejeitada para as telas;
continua valendo para quem já lê assim hoje.

**Volume.** Um salão do beta tem até ~80 serviços, ~10 profissionais e ~60 fotos: cada
leitura é uma resposta de poucos KB. Sem paginação.

## R3. A prévia do que uma mudança atinge

**Decisão.** Uma função de leitura, `preview_salon_change(p_establishment_id, p_change)`,
com um campo `kind` que diz qual mudança a dona está para confirmar: `service_update`
(preço ou duração), `service_pause`, `service_delete`, `staff_deactivate`,
`staff_services`, `work_schedule`, `business_hours`, `closure`, `holiday_close` e
`time_off`. Ela devolve, calculado no momento e nunca guardado (Key Entities da spec):

- `appointments`: os horários futuros e válidos atingidos (dia e hora no fuso do salão,
  cliente como o salão já vê na agenda, profissional, serviço), com o total;
- `released`: as folgas e os bloqueios futuros que deixam de valer (desativação);
- `schedules`: as jornadas que mudam (ajuste da escolha 3B), com o antes e o depois;
- `services_without_staff`: os serviços que ninguém mais fará;
- `blocking`: verdadeiro quando a mudança será **recusada** (fechamento, feriado fechado e
  folga sobre horário marcado), para a tela trocar "Confirmar" por "Entendi";
- `refusal`: o código que a confirmação daria hoje, quando já se sabe (por exemplo,
  `staff_limit_reached` ao reativar).

A confirmação é a função de sempre, que confere tudo de novo (regra 17). Quando ela recusa
`agenda_conflict` porque entrou um horário novo entre a prévia e o "Confirmar", o app pede a
prévia de novo e mostra a lista atualizada: o `ConflictFailure` do `horelia_core` não carrega
a lista e não precisa passar a carregar.

**Por quê uma função só.** As dez prévias usam o mesmo cálculo de "horários futuros válidos
de um salão, filtrados" e a mesma regra de nome da cliente; uma entrada só dá um repositório
e um conjunto de testes no app, e um lugar para o isolamento (FR-047). As permissões variam
por `kind` dentro da função: folga para dona, gerência e a própria profissional; o resto só
para a dona.

**Nome da cliente.** A prévia usa a mesma regra de nome da agenda (spec 005, Q7): a dona e a
gerência veem o nome; a profissional, que só pede prévia de folga própria, vê "Cliente".
Quando a spec 008 trouxer a ficha sem conta, a regra muda num lugar só e a prévia acompanha.
Horários de outro salão (a profissional que atende em dois, PER-03) nunca entram: a prévia
filtra pelo salão pedido, e o bloqueio de lá só aparece como "ocupado" se for ele que recusa.

**Desempenho.** Meta: prévia em menos de 300 ms no projeto da nuvem com o volume do beta. Os
filtros usam os índices de `agenda_blocks` por profissional e período e de
`appointment_items` por serviço.

**Alternativas.**
- Uma função de prévia por ação (dez funções): mais superfície, testes repetidos. Rejeitada.
- "Ensaio" da gravação dentro de uma transação desfeita (`savepoint` + `rollback`): mostraria
  o efeito exato, mas roda gatilhos com efeito de fora (fila de avisos, lista de espera) antes
  do `rollback` e confunde o histórico. Rejeitada.
- Ficha de confirmação (a prévia devolve um código, e a gravação só aceita com ele): proíbe
  a gravação se algo mudou, mas a spec quer a desativação aceita mesmo com horário novo (caso
  de borda "A agenda decide"). Rejeitada.

## R4. Horários atingidos depois de confirmar e a marca nova na agenda

**Decisão.** Os horários atingidos continuam valendo e a agenda os marca, como a spec 005 já
faz para `outside_schedule`, `staff_inactive` e `service_unavailable`. Falta uma marca: o
horário de uma profissional que deixou de fazer o serviço (FR-023). O plano recria
`private.appointment_flags` com `staff_service_removed`, sem mudar as outras. A agenda e o
detalhe do horário (NGW-03 e NGW-04) já mostram as marcas que o banco devolve; ganham só o
texto novo.

Diminuir a jornada de **uma** profissional com horários marcados fora é aceito (005, Q5) e,
pelo FR-003, mostra antes a prévia `work_schedule` ("2 horários ficam fora da jornada e
continuam valendo"). A recusa de jornada fora do horário do salão continua
(`work_schedule_outside_business_hours`).

"Manter" um horário marcado é não fazer nada: a marca continua na agenda como informação até o
horário passar (005, Q5). "Cancelar" usa o cancelamento do salão que existe
(`cancel_appointment_by_establishment`), com aviso à cliente pela spec 005 e 006. Onde a dona
reencontra a lista depois de sair da prévia é a escolha do plano **P1**.

## R5. Diminuir o horário do salão ajustando as jornadas (escolha 3B)

**Decisão.** Função nova `update_business_hours(p_establishment_id, p_week, p_trim_schedules)`:

- com `p_trim_schedules = false`, faz o mesmo que `set_business_hours` (recusa
  `work_schedule_outside_business_hours` com a lista);
- com `true`, grava o horário do salão e, na mesma transação, corta cada jornada que sai do
  horário novo para a **interseção** com ele, por dia da semana. Uma faixa da jornada que não
  cruza nenhuma faixa do salão some; uma profissional sem faixa num dia não atende nele (caso
  de borda "Jornada vazia num dia"). Ampliar o horário do salão nunca amplia jornada: para
  isso há "igual ao horário do salão" na tela da profissional (FR-026).
- cada jornada cortada vai para o histórico (`work_schedule.trimmed`, com o antes e o depois
  por dia, sem dado de cliente), com a capacidade `owner` (FR-048).

A prévia `business_hours` mostra exatamente esse corte, com a mesma função interna de
interseção, para o número da prévia bater com o efeito (SC-005).

**Por quê uma função nova e não mudar `set_business_hours`.** A importação (004) e as
funções antigas dependem da recusa; um parâmetro explícito deixa a escolha visível no
contrato e não muda o comportamento de quem já chama.

**Alternativas.** Cortar sempre, sem parâmetro: tiraria da importação a recusa que protege a
planilha errada. Rejeitada. Ajustar por "deslocar" a jornada (manter a duração): não é o que a
dona disse ("o salão fecha às 14h"). Rejeitada.

## R6. Quem faz o serviço, a partir do serviço, e a ordem da equipe

**Decisão.** Duas funções pequenas, só da dona:

- `set_service_staff(p_service_id, p_staff_member_ids)`: troca a lista de quem faz um
  serviço (o formulário do serviço marca quem faz, FR-010). Hoje só existe o caminho pela
  profissional (`set_staff_services`), e montar a lista do serviço com várias chamadas não é
  atômico. Usa as mesmas regras internas (`private.apply_staff_services` e a checagem de
  serviço do mesmo salão); profissional desativada não pode ser marcada
  (`staff_member_inactive`).
- `reorder_staff_members(p_establishment_id, p_staff_member_ids)`: a ordem da equipe
  (FR-024), com a mesma regra de `reorder_services` (a lista tem de ser exatamente a equipe
  do salão; senão `invalid_order`).

**Alternativas.** Reordenar com várias chamadas a `save_staff_member` com `position`: não é
atômico e deixa a ordem pela metade numa falha. Rejeitada.

## R7. "Eu também atendo" numa ação só

**Decisão.** `add_me_as_staff_member(p_establishment_id, p_staff)`: cria o cadastro da dona e
o liga à conta dela na mesma transação, pelas regras de `apply_staff_member`,
`enforce_staff_limit` e da ligação (`link_staff_member`). Já ligada, recusa
`account_already_linked` (o código que existe).

**Por quê.** Duas chamadas (`save_staff_member` e `link_staff_member`) deixam um cadastro
solto se a segunda falhar, e o cadastro solto ocupa vaga do plano.

## R8. Apagar os dados pessoais de quem saiu (escolha 6B)

**Decisão.** `erase_staff_member_data(p_staff_member_id)`, só da dona, só com o cadastro
desativado (`staff_member_active` se estiver ativo):

- apaga `role_short`, `role_long` e `bio`;
- marca como excluídas (`deleted_at`) a foto da profissional e todas as fotos do portfólio,
  **inclusive as tiradas do ar**, e apaga nelas `description`, `title` e `tag`; o caminho do
  arquivo fica na linha só para a limpeza dos arquivos;
- grava `staff_members.data_erased_at` (para a tela dizer "Dados apagados em 12/01/2026" e
  esconder o botão);
- escreve `staff_member.data_erased` no histórico com o id do cadastro, o autor e a hora,
  **sem** conteúdo (FR-043);
- devolve os caminhos dos arquivos, como `delete_photo` já faz.

**Arquivos.** O Negócios apaga os arquivos logo depois pela política de Storage que já existe
(`catalog_media_delete` aceita o arquivo de foto excluída), e o `reconcile` diário da
ferramenta do admin (spec 004, FR-037) apaga o que sobrar, inclusive os arquivos de fotos
tiradas do ar guardados em `catalog-held`. Assim o prazo de 24 horas (FR-042, SC-009) é o
mesmo combinado na 004 para qualquer foto excluída.

**O que fica.** O nome de exibição (para horários passados e o histórico, FR-042) e as
declarações de autorização (`photo_authorizations`): elas registram quem declarou e quando,
não guardam imagem nem texto da profissional, e são a prova da dona de que tinha
autorização (ADR-0028). Fica como ponto para o advogado, junto com os outros de LGPD.

**Reativar depois** volta sem foto, sem apresentação e sem portfólio (US-098, cenário 3), e
`data_erased_at` continua registrado.

**Conta excluída da profissional** (regra 7.12 do `CLAUDE.md`). A spec 004 (FR-017) já decidiu:
o cadastro perde a ligação e fica no salão (`private.detach_staff_records`). O plano
acrescenta o que faltava: o resumo da exclusão (`get_account_deletion_summary`) ganha
`staff_profiles` (em quais salões o perfil público continua e que a dona pode apagá-lo), e a
cópia dos dados (`private.account_data_export`) ganha `staff_profiles` com o salão, o nome de
exibição, as especialidades, a apresentação, a situação e o número de fotos (FR-044). A
exclusão em si (`private.erase_account`) não muda.

**Alternativas.**
- Apagar a linha de `catalog_photos`: quebra a chave das declarações e tira do `reconcile` o
  caminho do arquivo. Rejeitada.
- Fila de arquivos com passo na `account-cleanup`, como na 007: garante o prazo sem depender
  do `reconcile`, mas cria peça nova para um caso raro do beta. Rejeitada por ora (princípio
  IX); volta se o `reconcile` deixar de rodar todo dia (risco no plano).

## R9. A trava da importação (escolha 8A)

**Decisão.** Uma marca por salão, `private.salon_catalog_edits` (`establishment_id`,
`last_edited_at`, `last_edited_by`), escrita por gatilho nas tabelas que a importação também
grava: `establishments` (colunas de perfil e identidade), `establishment_niches`, `services`,
`service_variants`, `service_addons`, `staff_members`, `staff_services`, `business_hours`,
`work_schedules`, `establishment_closures`, `establishment_holiday_openings` e
`catalog_photos`.

O gatilho marca só quando quem grava tem vínculo ativo no salão (dona, gerência ou
profissional) **e** não está dentro da importação (o contexto `catalog_import` que a
importação já põe). Moderação do admin, tarefas do sistema e o suporte não marcam. Folgas e
regras de agendamento não marcam: a importação não as grava.

A trava fica num gatilho `before insert` em `catalog_imports`, a linha que a importação grava
por último, na mesma transação: num salão com `last_edited_at` depois da importação anterior
(ou com edição e nenhuma importação), sem a confirmação, ela recusa
`salon_edited_since_import` com a data da última edição, e a transação inteira volta: **nada
fica gravado** (FR-045). A confirmação chega por uma função nova e curta,
`admin_import_salon_catalog(p_document, p_submit, p_replace_salon_edits)`, que liga a marca da
transação `horelia.replace_salon_edits`, chama a `admin_import_catalog` da 004 sem mudar uma
linha dela e devolve o resultado com o resumo ampliado. A `admin_import_catalog` deixa de ter
`execute` para `authenticated` (a ferramenta passa a chamar só a nova), e o gatilho vale para
qualquer caminho. Com a confirmação, o mesmo gatilho põe no resumo da importação
`replaced_salon_edits: true` e a data da edição substituída, e o histórico
`catalog_import.applied` leva isso junto. `admin_get_import_state` passa a devolver
`salon_edited_at`, e a ferramenta para **antes de subir as fotos** quando o salão editou e a
opção não veio, para não deixar arquivo solto.

**Por quê não recriar a `admin_import_catalog`.** São quase 500 linhas aplicadas e provadas
pelo `116`; recriá-la para acrescentar um parâmetro copiaria tudo numa migration nova, com
risco de divergir. A função curta e o gatilho mudam só o que a escolha 8A pede.

**Por quê uma tabela própria.** Uma coluna em `establishments` seria escrita por gatilhos de
outras tabelas e dispararia os gatilhos de validação e de `updated_at` do salão a cada
mudança de preço. A tabela privada não tem GRANT nem leitura pela API.

**Alternativas.** Comparar `updated_at` de cada tabela com a última importação: não distingue
quem gravou (a moderação do admin e as tarefas do sistema também mudam linhas). Rejeitada.

## R10. Folgas e bloqueios perdidos no resumo da importação (FR-046)

**Decisão.** `private.release_future_agenda` (F30) é recriada para somar o que libera num
contador da transação (`horelia.released_tally`), e o gatilho `before insert` de
`catalog_imports` (R9) lê o contador e põe `time_off_released` e `blocks_released` no resumo,
que vai para o histórico e para a resposta de `admin_import_salon_catalog`. Fora da
importação o contador não é lido.

**Alternativas.** Contar no histórico as linhas `agenda.released` da mesma transação: acopla
o resumo ao formato do histórico. Rejeitada.

## R11. Fotos pelo Negócios na web

**Decisão.** O Negócios usa o mesmo caminho da importação e da 007: escolhe o arquivo, gera a
versão grande (até 2048 px, JPEG, qualidade 82) e a pequena (800 px), sobe as duas para
`catalog-media` com nome sorteado (`<salão>/<área>/<uuid>.jpg` e `.sm.jpg`), e chama
`add_photo` com a declaração. Os limites (5 MB por arquivo no bucket, quantidades por tipo) e
as recusas são os da 004.

Pacotes, no `apps/negocios`: `image_picker` **1.2.4** (com `image_picker_for_web` 3.1.1, que
abre o seletor de arquivos do navegador e já reduz pelo `maxWidth`) e `image` **4.13.1** para
a versão pequena. São as versões conferidas no ADR-0035. Em 02/12/2026, só o `image` 4.13.1 está no lockfile do
workspace (transitivo); o `image_picker` ainda não entrou (o app da cliente espera a prova no
celular), e o Negócios pode ser o primeiro a trazê-lo. Pacote novo segue a regra de versão
exata, publicada há pelo menos 14 dias, com ADR. Por ser pacote novo **neste app**, o plano pede o **ADR-0037** ("Fotos
do catálogo pelo Negócios na web"), que só cita a conferência de idade e de mantenedor do
ADR-0035 e registra o ponto da web: sem isolate no navegador, a redução da versão pequena roda
na linha principal, com o carregamento do DS-01 no botão.

**Prova curta (fase 0).** Uma foto de 12 MP no Chrome de um notebook de entrada: versão
pequena em menos de 2 s; se passar disso, a redução vai para o `canvas` do navegador pelo
`image_picker_for_web` (que já faz a grande) e o `image` sai do app.

**Alternativas.** Um `<input type="file">` próprio por `dart:js_interop`: sem pacote, mas
código de plataforma para manter e testar, e o `image_picker` já está aprovado. Rejeitada.
`file_picker`: pacote novo no workspace. Rejeitada.

## R12. Situações do salão e papéis

**Decisão.** Nada muda no banco: o banco já aceita mudanças em rascunho, análise, aprovado e
**suspenso** (o guarda só recusa `closed`, `establishment_closed`), e a leitura pública já só
mostra salão aprovado (`private.establishment_is_listed`). A escolha 7A está, portanto, no
banco; o plano só acrescenta o pgTAP que prova (editar suspenso é aceito e nada aparece para
cliente e visitante) e o aviso na tela. O suporte lê pelas funções de leitura (R2) e não grava
(as funções de escrita já recusam `forbidden`).

No app, a View esconde o que o papel não permite (FR-008): cada leitura devolve
`can_edit` e `can_manage_time_off` calculados pelo banco, e a tela não decide papel sozinha.

## R13. Organização do Negócios

**Decisão.** Seis features novas em `apps/negocios/lib/features/`, no padrão MVVM do ADR-0024,
sem pacote compartilhado (só o Negócios usa estas telas; regra de extração do `CLAUDE.md`,
seção 4):

| Feature | Telas | Repositório |
|---|---|---|
| `services` | NGW-07, NGW-08 | `SalonServicesRepository` |
| `team` | NGW-09, NGW-10 | `SalonTeamRepository` |
| `schedule` | NGW-11, NGW-12 | `SalonScheduleRepository` |
| `booking_rules` | NGW-13 | `BookingRulesRepository` |
| `identity` | NGW-14, NGW-15 | `SalonIdentityRepository`, `CatalogPhotoService` |
| `salon_changes` | NGW-16 (prévia), NGW-17 (Para decidir, P1-B) | `ChangePreviewRepository` |

E duas peças comuns dentro do app, em `lib/app/`: a casca de navegação do salão (NGW-06, com
o modo só leitura e o aviso de salão suspenso ou encerrado) e a folha de prévia (NGW-16, um
widget e um `ChangePreviewRepository` usados pelas outras cinco features). A prévia fica em
`lib/features/salon_changes/` porque tem domínio próprio (o resultado da prévia).

**Navegação.** O menu do salão, que hoje tem Agenda e Avaliações (NGW-03 e NGW-05), passa a
ter um grupo "Salão" (Serviços, Equipe, Horários, Folgas, Regras, Identidade e fotos). A
spec 008 acrescenta "Clientes" e a 010 "Resumo", "Primeiros passos" e "Dados do salão" na
mesma casca (ver a seção entre specs do [plan.md](plan.md)).

**Rotas** (tipadas, `go_router_builder`, todas abrem por link, regra 15):
`/e/:establishmentId/services`, `/e/:establishmentId/services/new`,
`/e/:establishmentId/services/:serviceId`, `/e/:establishmentId/team`,
`/e/:establishmentId/team/new`, `/e/:establishmentId/team/:staffMemberId`,
`/e/:establishmentId/hours`, `/e/:establishmentId/time-off`, `/e/:establishmentId/rules`,
`/e/:establishmentId/identity`, `/e/:establishmentId/photos` (e, se o dono escolher P1-B,
`/e/:establishmentId/to-decide`).

## R14. Formulário mudado e recarregar a página (FR-052)

**Decisão.** Um `UnsavedChangesGuard` no `lib/app/` do Negócios: dentro do app, o `PopScope`
e a troca de rota perguntam antes de sair; na web, o evento `beforeunload` do navegador, pelo
`dart:js_interop` que o Negócios já usa (`other_tab_storage_web.dart`), com o import
condicional que já existe para os testes. Sem pacote novo.

## R15. Fuso

**Decisão.** Horários do salão e jornadas são horas locais (`time`) do salão, como na 004; as
datas de folga e fechamento vão ao banco como instantes calculados no fuso do salão
(`timestamptz`) ou como datas (`date`, fechamentos), nunca pelo fuso do navegador. As telas
mostram o nome do fuso ("horário de Brasília") a partir do fuso que as leituras devolvem. Os
testes de ViewModel rodam com o relógio de teste e o fuso do navegador trocado (caso de borda
"Fuso"); o pgTAP usa o relógio de teste e um salão fora do Paraná.

## R16. Concorrência

| Disputa | O que resolve | Prova |
|---|---|---|
| Duas abas ativando com uma vaga | `enforce_staff_limit` trava a linha do salão (já existe) | cenário novo `16_activate_vs_activate.sh` |
| Folga ou fechamento contra um agendamento novo entre a prévia e a confirmação | a gravação recusa `agenda_conflict` (já existe); o app refaz a prévia | cenário novo `17_closure_vs_booking.sh` |
| Ajuste das jornadas (R5) contra um agendamento novo | o agendamento entra e fica "fora da jornada", nunca recusado sem motivo | cenário novo `18_trim_vs_booking.sh` |
| Importação contra edição da dona | a importação trava a linha do salão e lê a marca depois da trava | pgTAP `165` |
| Duas pessoas editando o mesmo serviço | vale a última gravação (spec 004); a tela recarrega o salvo | teste de ViewModel |

## R17. Testes

| Nível | O que prova |
|---|---|
| pgTAP `160` a `167` (novos) e `070`, `116`, `131` (ampliados) | leituras por papel e isolamento; prévia (cada `kind`, número igual ao efeito, nada de outro salão, nome da cliente por papel); marca nova da agenda; ajuste das jornadas com histórico; quem faz o serviço e ordem; "Eu também atendo"; apagar dados (nada de texto no banco nem no histórico); trava da importação e contador; salão suspenso e encerrado; resumo e cópia da conta |
| contrato | uma resposta de exemplo por função nova e por recusa nova em `supabase/tests/fixtures/rpc` |
| concorrência | cenários 16 a 18 (R16) |
| unitário | mappers, a prévia (texto do resumo por `kind`), cor escurecida mostrada, validações de formulário que só antecipam a recusa |
| ViewModel e widget | as doze telas (NGW-06 a NGW-17), todos os estados, regras 13 a 17, fonte 2,0, leitor de tela, teclado, zoom de 200% |
| golden | a folha de prévia e o cartão de serviço, se entrarem no `horelia_ui` (só se a prancha pedir componente novo) |
| E2E no Chrome | E50 a E53 ([quickstart.md](quickstart.md#5-ponta-a-ponta-no-chrome)) |
| ferramenta | a recusa da trava, a confirmação e o resumo novo |
| pessoas | SC-001 com três donas do beta |

## Casos de borda de fluxo (WORKFLOW 4.5) por ação

| Ação | Voltar durante | Toque duplo | Controles | Falha | Trocar escolha | Por link | Parâmetro ruim | Conta | Disputa | Fuso |
|---|---|---|---|---|---|---|---|---|---|---|
| Salvar serviço | sim | sim | sim | sim | nicho limpa tipo | sim | serviço excluído, de outro salão | sessão vencida | n/a | n/a |
| Pausar ou excluir serviço | sim | sim | sim | sim | n/a | sim | já excluído | sessão vencida | prévia × confirmação | n/a |
| Salvar profissional e serviços dela | sim | sim | sim | sim | n/a | sim | de outro salão, desativada | sessão vencida | limite do plano | n/a |
| Desativar, reativar, apagar dados | sim | sim | sim | sim | n/a | sim | já desativada, já apagada | sessão vencida | duas abas | n/a |
| Horário do salão e jornada | sim | sim | sim | sim | trocar a profissional recarrega a jornada | sim | profissional de outro salão | sessão vencida | ajuste × agendamento | sim |
| Fechamento, feriado | sim | sim | sim | sim | n/a | sim | fechamento removido | sessão vencida | fechamento × agendamento | sim |
| Folga | sim | sim | sim | sim | trocar a profissional limpa as datas | sim | desativada, de outro salão | sessão vencida | folga × agendamento | sim |
| Regras | sim | sim | sim | sim | n/a | sim | n/a | sessão vencida | n/a | n/a |
| Identidade e fotos | sim | sim | sim | sim (a foto escolhida fica) | n/a | sim | foto excluída ou tirada do ar | sessão vencida | n/a | n/a |

"Convidada e conta" vira "sessão vencida" (FR-053): o Negócios não tem convidada.
