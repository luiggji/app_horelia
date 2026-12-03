# Data model: primeiros passos, acesso da equipe e publicação

O que muda no banco para a spec 010. Tudo em migrations novas (as aplicadas não se editam),
depois das migrations das specs 009 e 008 (ordem sugerida no [plan.md](plan.md#entre-as-specs-008-009-e-010)).
Os nomes dos arquivos levam o carimbo de data só na implementação; aqui vão pela ordem.

Regras de toda migration, conferidas pelas guardas de `000_foundation`: RLS na mesma migration,
`revoke` de `public` e `anon` e GRANT explícito em cada função, `search_path = ''` nas
`security definer`, nenhum `insert`, `update` ou `delete` direto para os papéis da API nas
tabelas novas, recusa por `raise exception '<codigo>'`.

## O que já existe e é usado sem mudar

| Peça | Origem | Uso nesta spec |
|---|---|---|
| `public.memberships` (`owner`, `manager`, `professional`; `active`, `inactive`) | 001 | papéis do FR-016; "gerência e recepção" continua sendo `manager` (escolha 2) |
| `change_membership_role`, `deactivate_membership`, `reactivate_membership`, `leave_establishment` e o gatilho `memberships_keep_owner` (`last_owner`) | 001 | US-103, FR-018 a FR-020 |
| `public.invitations` com `staff_member_id`, `effective_status`, `accept_invitation`, `accept_invitation_link`, `confirm_invitation`, `decline_invitation`, `list_awaiting_confirmations`, `private.link_staff_member_on_accept` | 001, 004 | US-102, US-109 |
| `private.missing_requirements` (11 chaves) e `submit_establishment_for_review` (`establishment_incomplete`) | 001, 004 | US-101 |
| `approve_establishment`, `return_establishment_to_draft(p_reason)`, `suspend_establishment` | 001 | análise pela ferramenta do admin |
| `public.establishments` e `public.establishments_private`, com os gatilhos de validação (CPF, CNPJ alfanumérico, endereço, fuso, endereço na web reservado) | 001, 004 | US-108 |
| `public.plans`, `public.subscriptions`, `private.establishment_plan`, `private.enforce_staff_limit` (`staff_limit_reached` com o plano seguinte) | 004 | US-105, FR-021 |
| `get_attendance_metrics(p_establishment_id, p_year, p_month)` | 005 | US-105, FR-034 |
| `public.audit_log`, `private.write_audit`, `private.set_audit_context`, `private.mask_email`, `private.mask_establishment_private` | 001 | FR-022 |
| `public.notifications`, `public.notification_deliveries`, `private.notification_channels`, `claim_notification_deliveries`, `finish_notification_delivery` | 005, 006 | e-mails de convite, de análise e do teste; avisos no navegador |
| `private.legal_document_versions` e `accept_legal_terms()` | 003 | FR-007 (termos da conta para a equipe) |
| `private.erase_account`, `get_account_deletion_summary`, `private.account_data_export` | 003, 004, 006, 007 | FR-050 |

## Tipos e valores novos (migration 1)

| Tipo | Mudança |
|---|---|
| `notification_kind` | `invitation_sent`, `establishment_submitted`, `establishment_approved`, `establishment_returned`, `trial_ending`, `trial_ended`, `second_factor_reset` |
| `notification_audience` (ou o `check` da coluna `audience`) | `invitee` (o e-mail do convite) e `platform` (a caixa da Horélia) somam-se a `client` e `establishment` |
| `notification_channel` | `web_push` |
| `private.legal_document_versions.kind` | `establishment_terms` soma-se a `terms` e `privacy`; coluna nova `change_summary text` (o resumo do que mudou, FR-006) |
| ações do `audit_log` | `invitation.resent`, `invitation.email_sent`, `invitation.email_erased`, `establishment.submitted`, `establishment.listed_changed`, `establishment.registration_updated`, `establishment_terms.accepted`, `second_factor.enrolled`, `second_factor.recovery_used`, `second_factor.reset`, `session.signed_out_everywhere`, `subscription.trial_started`, `subscription.trial_extended`, `subscription.activated` |

## Convites (migration 2)

`public.invitations` ganha colunas:

| Coluna | Tipo | Regra |
|---|---|---|
| `issued_by_platform` | `boolean not null default false` | só `true` quando o convite é criado pelo admin; o `check` `role <> 'owner'` vira `role <> 'owner' or issued_by_platform` |
| `email_masked` | `text` | gravado na criação (`private.mask_email`); fica depois que o e-mail some (FR-049) |
| `email_erased_at` | `timestamptz` | quando o e-mail foi apagado pela tarefa de retenção |
| `replaced_by` | `uuid` (FK para `invitations`) | "mandar de novo" cancela o antigo e aponta para o novo |
| `last_email_at` | `timestamptz` | último envio pedido à fila (o conteúdo do e-mail não é guardado) |

Funções novas ou recriadas:

- `create_invitation` recriada: além do que já faz, recusa `establishment_suspended` (FR-047),
  grava `email_masked`, e, quando há e-mail, põe um `invitation_sent` na fila (audiência
  `invitee`). O limite do plano (FR-021) passa a ser conferido aqui também quando o convite cria
  o cadastro de profissional no mesmo passo (a regra continua no gatilho de `staff_members`).
- `resend_invitation(p_invitation_id) returns table(invitation_id uuid, token text)`: só a
  dona (ou o admin para o convite de dona); cancela o antigo, cria um novo com mais 7 dias, o
  mesmo papel e o mesmo cadastro, e põe o e-mail na fila. Recusa: `invitation_not_pending` se o
  antigo já foi aceito.
- `get_invitation(p_invitation_id) returns jsonb` (convite por e-mail) e
  `get_invitation_by_token(p_token) returns jsonb` (convite por link): o estado para a tela
  NGW-30 (`pending`, `expired`, `cancelled`, `used`, `other_email`, `establishment_closed`), o
  nome do salão, o papel, a validade no fuso do salão, quem convidou e o e-mail mascarado. Nada
  além do nome do salão em qualquer estado que não seja `pending` (FR-005). Um id que não existe
  responde `not_found`.
- `admin_create_establishment_draft(p_name, p_kind, p_owner_email) returns table(establishment_id uuid, invitation_id uuid, token text)`:
  só admin com o segundo passo; cria o rascunho sem dona (a regra do gatilho
  `memberships_keep_owner` só vale para salões com vínculo) e o convite de dona por e-mail.
- `admin_invite_owner(p_establishment_id, p_email)`: para um rascunho criado pela importação
  (`admin_import_catalog` é recriada **uma vez só, nesta migration**: passa a aceitar `owner_email`
  sem conta, cria o salão sem dona e chama esta função, e já recusa `p_submit = true` com
  `submit_is_owner_only`, o fim da exceção da importação que a migration 4 completa).
- `accept_invitation` recriada: aceita o convite de dona (`issued_by_platform`) e cria o
  vínculo `owner`; o resto continua igual.
- `private.erase_expired_invitation_emails()`: tarefa diária `invitations-erase-emails`
  (`17 5 * * *`); põe `email = null`, `email_erased_at = now()` 30 dias depois de o convite
  vencer, ser cancelado ou recusado (escolha 6); histórico com `invitation.email_erased`, sem o
  e-mail.

O salão em rascunho sem dona aparece só para o admin. A primeira dona que aceita fecha a lacuna;
um rascunho sem dona com o convite vencido fica para o admin mandar de novo ou encerrar.

## Dados de cadastro do salão (migration 3)

Sem tabela nova. Duas funções põem leitura e escrita atrás da mesma porta (o segundo passo, a
sessão viva e o papel):

- `get_establishment_registration(p_establishment_id) returns jsonb`: dona recebe tudo
  (públicos e privados); gerência recebe só `name`, o endereço e `whatsapp_e164`; profissional
  recebe `forbidden` (FR-056). Admin e suporte com acesso aberto seguem
  `read_establishment_private`.
- `save_establishment_registration(p_establishment_id, p_public jsonb, p_private jsonb, p_request_id uuid) returns jsonb`:
  só a dona; grava as duas tabelas numa transação, com as validações de hoje (os gatilhos
  continuam valendo) e um registro `establishment.registration_updated` com o documento
  mascarado (FR-057). Devolve o cadastro e `missing_requirements` de novo.
- `set_establishment_listed(p_establishment_id, p_listed boolean)`: só a dona, só com o salão
  aprovado (`establishment_not_approved`); histórico `establishment.listed_changed` (FR-058).
- `admin_set_establishment_location(p_establishment_id, p_lat, p_lng, p_reason)`: para quando o
  mapa do Negócios ainda não está ligado ([escolha P1](checklists/escolhas-do-plano.md)).

Os GRANTs de `update` por coluna que a spec 001 deu à dona em `establishments` e
`establishments_private` ficam como estão nesta spec (a ferramenta de importação e a spec 009
podem usá-los); a porta do segundo passo também vale para eles, porque as políticas usam
`private.establishment_ids_for` (migration 5). Revogar os GRANTs diretos fica registrado como
melhoria para depois do beta.

## Primeiros passos e análise (migration 4)

| Tabela | Colunas | Regra |
|---|---|---|
| `public.onboarding_skips` | `establishment_id`, `profile_id`, `item text check (item in ('invite_team','web_notifications','install','agenda_rules'))`, `skipped_at`, `created_at`, `updated_at`; PK (`establishment_id`, `profile_id`, `item`) | RLS ligada, sem GRANT; só por função; FK composta com `memberships` |

Funções:

- `get_onboarding_state(p_establishment_id) returns jsonb`: só a dona. Devolve `status` do
  salão, `required` (as 11 chaves de `missing_requirements`, agrupadas em `registration`,
  `catalog`, `hours`, `identity`, cada uma com `done`), `recommended` (os 4 itens, cada um com
  `done` calculado no banco e `skipped`), `return_reason` (o último motivo do admin, lido do
  histórico), `submitted_at`, `approved_at` e `listed`. Gerência e profissional recebem só
  `status` (FR-013).
- `skip_onboarding_item(p_establishment_id, p_item, p_skip boolean)`.
- `submit_establishment_for_review` recriada: além de hoje, põe `establishment_submitted` na
  fila (audiência `platform`) e grava `establishment.submitted`. Continua recusando
  `establishment_incomplete` com as chaves.
- `approve_establishment` e `return_establishment_to_draft` recriadas: põem
  `establishment_approved` e `establishment_returned` (com o motivo) na fila para o e-mail de
  contato do salão; a aprovação começa o teste (migration 7).
- `admin_set_listed` deixa de existir para o admin em nome da dona (fim da exceção do FR-059 da
  spec 004, FR-003): continua só para moderação, com motivo obrigatório; a recusa de `p_submit = true` na importação já
  entrou na migration 2 (a função é recriada uma vez só).

O "recomendado feito" sai do banco: `invite_team` quando há outro vínculo ativo ou convite
pendente; `web_notifications` quando a dona tem uma inscrição ativa; `agenda_rules` quando a
spec 009 grava a conferência (se a 009 não gravar nada, o item só sai por "pular"); `install`
não é visível para o banco e é marcado pelo app com `skip_onboarding_item(..., 'install', true)`
quando o navegador diz que o painel está instalado.

## A porta do salão: sessão, segundo passo e versão (migration 5)

### Tabelas

| Tabela | Colunas | Regra |
|---|---|---|
| `private.shared_device_sessions` | `session_id uuid primary key`, `profile_id`, `started_at`, `expires_at` (início + 8 h), `ended_at` | sem acesso pela API; escrita por `mark_shared_device_session()` |
| `private.second_factor_recovery_codes` | `id`, `profile_id`, `code_hash text` (`crypt` com `gen_salt('bf')`), `batch_id`, `used_at`, `created_at` | sem acesso pela API; nunca lido de volta (FR-024) |
| `private.second_factor_attempts` | `profile_id primary key`, `failures int`, `window_started_at`, `locked_until` | escrita só pela function `second-step` |
| `private.app_compatibility` | `app text primary key` (`negocios`), `min_build int`, `updated_at` | mudada só por migration (quando o formato do servidor quebra o painel antigo) |
| `private.security_switches` | `key text primary key` (`salon_second_step`, `admin_second_step`), `enabled boolean`, `updated_at` | mudada só no SQL Editor pelo dono, com registro; nasce `false` e liga no passo de publicação ([plan.md](plan.md#chaves-que-esperam-o-dono)) |

### Funções

- `private.session_is_live() returns boolean`: o `session_id` do token existe em `auth.sessions`
  (apagado por "Sair de todos os lugares" e ao sair) e, se for de computador do salão, não
  passou das 8 horas.
- `private.second_step_ok() returns boolean`: `auth.jwt() ->> 'aal' = 'aal2'` e o `amr` do
  `totp` tem menos de 30 dias (FR-025).
- `private.client_build_ok() returns boolean`: lê `x-horelia-build` dos cabeçalhos da
  requisição; sem o cabeçalho (app da cliente, ferramenta) vale; com ele, abaixo de
  `min_build`, recusa.
- `private.require_salon_member` recriada (todas as funções do salão já passam por ela): recusa
  `session_ended` se a sessão não está viva, `client_outdated` se o painel é velho, e
  `second_step_required` se o papel é `owner` ou `manager`, a chave `salon_second_step` está
  ligada e o segundo passo não está feito (FR-023). A ordem das recusas é essa.
- `private.establishment_ids_for` e `private.has_role` recriadas com as mesmas três condições,
  para as políticas de leitura direta das tabelas do salão (FR-017).
- `private.is_platform_admin` recriada: exige o segundo passo quando `admin_second_step` está
  ligada (FR-027). Todas as `admin_*` já passam por ela.
- `get_my_access(p_establishment_id) returns jsonb`: o que a conferência de 5 minutos e a volta
  para a aba já pedem, agora com `role`, `active`, `second_step` (`ok`, `enroll`, `verify`),
  `session` (`ok`, `ended`), `client` (`ok`, `outdated`, `min_build`) e `terms` (`ok`,
  `accept`, com a versão). Nunca recusa por esses estados: responde para a tela se virar.
- `mark_shared_device_session()`: grava a sessão atual como de computador do salão (chamada
  logo depois da entrada, quando a caixa está marcada).
- `sign_out_everywhere()`: histórico `session.signed_out_everywhere`; o app chama em seguida o
  `signOut(scope: global)` do Supabase, que apaga as sessões em `auth.sessions`.
- `create_recovery_codes() returns text[]`: só com o segundo passo feito; apaga o lote anterior
  e devolve 10 códigos novos uma única vez.
- `private.use_recovery_code(p_profile_id, p_code) returns boolean` e
  `private.reset_second_factor(p_profile_id, p_reason, p_actor)`: usadas pela function
  `second-step` com a chave de serviço.
- `admin_reset_second_factor(p_email, p_reason)`: só admin com o segundo passo; marca o pedido e
  a function apaga os fatores pelo Auth; aviso `second_factor_reset` por e-mail à pessoa
  (FR-026).

## Termos do estabelecimento (migration 6)

| Tabela | Colunas | Regra |
|---|---|---|
| `public.establishment_terms_acceptances` | `id`, `establishment_id`, `profile_id` (na exclusão, continua apontando para o perfil anonimizado), `document_kind` (`establishment_terms`, `privacy`), `document_version`, `accepted_at`, `created_at`, `updated_at`; único (`establishment_id`, `profile_id`, `document_kind`, `document_version`) | RLS ligada, sem GRANT; leitura por `get_my_access` e pela dona no histórico; pgTAP de isolamento |

- `accept_establishment_terms(p_establishment_id, p_terms_version, p_privacy_version)`: só a
  dona; recusa `terms_version_outdated` se a versão mudou entre abrir e aceitar; histórico
  `establishment_terms.accepted`.
- `private.current_establishment_terms()`: a versão em vigor, com o `change_summary`. **Sem
  versão publicada, nada é pedido** (a chave é o próprio texto do advogado; ver
  [plan.md](plan.md#chaves-que-esperam-o-dono)).
- `admin_publish_legal_version(p_kind, p_version, p_change_summary)`: publica a versão nova
  (os três tipos).

## Teste e plano (migration 7)

`public.subscriptions` ganha:

| Coluna | Tipo | Regra |
|---|---|---|
| `trial_starts_on` | `date` | dia da aprovação no fuso do salão (escolha 5); gravado pelo gatilho da aprovação, uma vez só (uma segunda aprovação depois de suspensão não reinicia) |
| `trial_ends_on` | `date` | `trial_starts_on + 30`; muda só por `admin_extend_trial` |
| `activated_at` | `timestamptz` | quando a Horélia ativou o plano; nulo = teste |

- `admin_activate_plan(p_establishment_id, p_plan_code)` (o `admin_set_establishment_plan`
  continua para mudar de plano) e `admin_extend_trial(p_establishment_id, p_days, p_reason)`.
- `get_salon_summary(p_establishment_id, p_year, p_month) returns jsonb`: só a dona (e o admin):
  `plan` (código, nome, limite), `active_staff`, `over_limit`, `trial` (`days_left`, `ends_on`,
  `ending_soon` com 7 dias ou menos, `ended`), e os números de `get_attendance_metrics` com a
  taxa nula quando não há atendimento terminado (FR-034, "ainda sem atendimentos"). Mês fora do
  intervalo recusa `invalid_month`.
- Tarefa diária `subscriptions-trial-notices` (`37 11 * * *`, 8h37 em São Paulo): põe
  `trial_ending` (7 dias antes) e `trial_ended` (no dia seguinte ao fim) na fila para a caixa da
  Horélia, uma vez cada (chave de deduplicação da fila).

## Avisos no navegador (migration 8)

| Tabela | Colunas | Regra |
|---|---|---|
| `public.web_push_subscriptions` | `id`, `profile_id`, `endpoint text unique`, `p256dh text`, `auth_secret text`, `device_label text` (por exemplo "Chrome no Android", sem o agente completo), `created_at`, `updated_at`, `last_success_at`, `failure_count` | RLS ligada, sem GRANT; é da pessoa, sem `establishment_id` (FR-054): ninguém do salão lê |

- `register_web_push_subscription(p_endpoint, p_p256dh, p_auth, p_device_label)`: idempotente
  pelo `endpoint`; se o endpoint era de outra conta (outra pessoa no mesmo navegador), passa
  para a conta atual.
- `unregister_web_push_subscription(p_endpoint)`: chamada pelo app antes de sair da conta.
- `private.web_push_targets(p_notification_id) returns setof jsonb`: quem recebe, decidido na
  hora do envio (escolha 7): para `establishment_new_appointment` e
  `establishment_appointment_cancelled` feitos pela cliente, as inscrições das pessoas com
  vínculo ativo no salão, `owner` e `manager` sempre, `professional` só se o horário é do
  cadastro ligado a ela; fora quem fez a ação; fora salão encerrado. Perder o acesso, sair do
  salão ou o salão encerrar tira a pessoa da lista sem apagar nada (FR-046).
- `private.web_push_data(p_notification_id) returns jsonb`: só `kind`, `appointment_id`,
  `establishment_id`, `starts_at` (UTC), o fuso do salão e o nome do serviço (FR-044).
- `claim_notification_deliveries` e `finish_notification_delivery` recriadas para o canal
  `web_push`; `finish_web_push_target(p_subscription_id, p_result)` apaga a inscrição em 404 e
  410 do serviço de push.
- O canal `web_push` nasce **desligado** em `private.notification_channels`; o dono liga com
  `private.set_notification_channel('web_push', true)` depois da chave VAPID nos segredos.
- A agenda continua mandando o e-mail ao salão (spec 005) como reforço.

## Exclusão da conta e cópia dos dados (migration 9)

| Dado | O que a exclusão faz | Onde |
|---|---|---|
| fatores TOTP do Supabase | apagados pela `account-cleanup` (Auth admin) | passo novo na function |
| `second_factor_recovery_codes`, `second_factor_attempts` | apagados | `private.erase_account` |
| `web_push_subscriptions` | apagadas | `private.erase_account` |
| `shared_device_sessions` | apagadas (as sessões do Auth já somem) | `private.erase_account` |
| `establishment_terms_acceptances` | ficam, ligadas ao perfil anonimizado (prova do aceite) | nada a fazer; resumo e cópia listam |
| `onboarding_skips` | apagados | `private.erase_account` |
| convites que ela fez como dona | continuam em nome do salão | já é assim (spec 003) |
| convites para o e-mail dela | perdem o e-mail e são cancelados | já é assim (spec 003); grava `email_masked` |

`get_account_deletion_summary` ganha `second_factor` (sim ou não) e `web_push_devices` (número);
`private.account_data_export` ganha os convites feitos e recebidos (com o e-mail mascarado), os
aceites dos termos do estabelecimento, as inscrições de avisos (só o rótulo e as datas) e se há
segundo fator (sem segredo nenhum).

## Estados

```text
Convite:   pending ──aceite (e-mail)──▶ accepted
           pending ──aceite (link)───▶ awaiting_confirmation ──dona confirma──▶ accepted
                                                              └─dona recusa────▶ declined
           pending ──dona cancela / mandar de novo──▶ cancelled (replaced_by)
           pending ──7 dias──▶ (expired, calculado)
           cancelled | declined | expired ──30 dias──▶ e-mail apagado (fica email_masked)

Salão:     draft ──dona envia──▶ pending_review ──admin aprova──▶ approved (começa o teste)
                                                └─admin devolve (motivo)──▶ draft
           approved ⇄ suspended;  qualquer ──▶ closed

Segundo passo da sessão:  aal1 ──código do app──▶ aal2 (vale 30 dias no mesmo navegador)
                          aal1 ──5 erros──▶ travado 15 min
                          aal1 ──código de recuperação──▶ fator apagado ──cria de novo──▶ aal2
```

## Arquivos pgTAP (faixa 180 a 189)

| Arquivo | Prova |
|---|---|
| `180_owner_invitation` | rascunho pelo admin, convite de dona, aceite, outro e-mail, vencido, `get_invitation*` sem dados além do nome |
| `181_team_invitations` | mandar de novo, salão suspenso e encerrado, limite do plano, cadastro ligado (SC-012) |
| `182_registration` | leitura por papel, escrita só da dona, documento mascarado no histórico, `listed` (SC-013) |
| `183_onboarding` | estado por papel, pular, envio, devolução com motivo, aprovação, fim da exceção da importação |
| `184_salon_gate` | sessão viva, computador do salão, segundo passo por papel e por chave, versão do painel, admin com segundo passo (SC-006) |
| `185_recovery_codes` | lote, uso único, hash que não volta |
| `186_establishment_terms` | aceite, versão nova, sem versão publicada nada é pedido, isolamento |
| `187_trial_and_summary` | teste começa na aprovação no fuso, extensão, avisos, resumo só da dona, mês sem atendimento |
| `188_web_push` | inscrição da pessoa, destinatários por papel, quem fez não recebe, acesso tirado, salão encerrado, dados sem nome da cliente (SC-008) |
| `189_access_account_effects` | exclusão, resumo, cópia, retenção do e-mail do convite |
| `000`, `070`, `093`, `128`, `131` ampliados | guardas, isolamento das tabelas novas, limpeza, fila, exclusão |
