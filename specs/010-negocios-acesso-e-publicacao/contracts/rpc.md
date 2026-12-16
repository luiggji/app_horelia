# Contrato: funções do banco (Negócios, app da cliente e admin)

Todas `security definer`, `search_path = ''`, `revoke` de `public` e `anon`, GRANT a
`authenticated` (as `private.*` sem GRANT). Recusa de regra por `raise exception '<codigo>'`
(`ConflictFailure(code)` no app, ADR-0019); `forbidden` (42501) e `not_found` (P0002) como hoje.
Toda função do salão passa por `private.require_salon_member`, que agora recusa também, nesta
ordem: `session_ended`, `client_outdated`, `second_step_required` ([data-model.md](../data-model.md#a-porta-do-salão-sessão-segundo-passo-e-versão-migration-5)).

Uma resposta de exemplo por função e por recusa vai para `supabase/tests/fixtures/rpc`, lida
pelos mappers dos apps.

## Códigos novos (`horelia_core`, `ConflictCodes`)

| Código | Quando |
|---|---|
| `session_ended` | a sessão foi encerrada ("Sair de todos os lugares") ou passou das 8 horas do computador do salão |
| `client_outdated` | o Negócios aberto é mais velho que o `min_build` |
| `second_step_required` | dona ou gerência sem o segundo passo (ou com mais de 30 dias) |
| `second_step_locked` | 5 erros seguidos; `detail` traz o fim da trava (UTC) |
| `second_step_invalid` | código do app ou de recuperação que não confere |
| `already_invited` | já existe convite pendente para o mesmo e-mail no salão |
| `establishment_suspended` | convite novo em salão suspenso |
| `establishment_not_approved` | "Aparecer na busca" antes da aprovação |
| `terms_version_outdated` | a versão dos termos mudou entre abrir e aceitar |
| `submit_is_owner_only` | a importação tentou enviar para análise |
| `invalid_month` | mês fora do intervalo no resumo |

Os que já existem e esta spec mostra na tela: `invitation_not_pending`, `invitation_expired`,
`invitation_revoked`, `invitation_email_mismatch`, `already_member`, `staff_member_required`,
`staff_member_already_linked`, `staff_limit_reached` (com o plano seguinte), `last_owner`,
`establishment_closed`, `establishment_incomplete` (com as chaves), `invalid_document`,
`invalid_email`, `invalid_phone`, `invalid_address`, `invalid_timezone`, `slug_invalid`,
`slug_reserved`, `slug_unavailable`.

## Acesso e porta do salão

| Função | Quem | Devolve |
|---|---|---|
| `get_my_access(p_establishment_id)` | qualquer conta | `{role, active, staff_member_id, second_step: ok\|enroll\|verify, session: ok\|ended, client: ok\|outdated, min_build, terms: ok\|accept, terms_version, privacy_version, change_summary, establishment_status, suspension_reason (só dona)}`; nunca recusa por esses estados; não é da equipe: `not_found` |
| `list_my_establishments()` | qualquer conta | como hoje, mais `second_step_needed` por salão e o convite de dona na lista de convites |
| `mark_shared_device_session()` | conta logada | `{expires_at}` |
| `sign_out_everywhere()` | conta logada | nada; grava o histórico; o app chama `signOut(scope: global)` em seguida |

## Convites

| Função | Quem | Notas |
|---|---|---|
| `create_invitation(p_establishment_id, p_role, p_email, p_staff_member_id)` | dona | recriada: `already_invited`, `establishment_suspended`, e-mail na fila. Desde a migration `20261205122600` (auditoria antes do beta): `invitation_sent_recently` (mesmo e-mail no mesmo salão há menos de 2 min) e `invitation_daily_limit` (20 convites por e-mail por salão em 24 h; o convite por link não conta) |
| `resend_invitation(p_invitation_id)` | dona; admin para o convite de dona | novo convite, antigo cancelado; devolve `{invitation_id, token}`. Desde a `20261205122600`: as mesmas `invitation_sent_recently` e `invitation_daily_limit` (o reenvio conta, porque manda e-mail; os do admin ficam fora do teto diário) |
| `cancel_invitation`, `confirm_invitation`, `decline_invitation`, `list_awaiting_confirmations` | dona | como hoje |
| `list_team_access(p_establishment_id)` | dona | por pessoa e por cadastro: `{staff_member_id, display_name, membership_id, role, access: none\|invited\|awaiting\|active\|inactive, invitation: {id, expires_at, email_masked, email_failed}}` (FR-062). Só com o convite em `awaiting_confirmation`, `invitation` traz também `acceptor_name` e `acceptor_email` (e-mail inteiro), os mesmos nomes de `list_awaiting_confirmations`, para a dona reconhecer quem aceitou o link (US-103, cenário 5; migration `20261205122400`, F99) |
| `get_invitation(p_invitation_id)` | conta logada | `{state: pending\|expired\|cancelled\|used\|other_email\|establishment_closed, establishment_name, role, expires_at, expires_on_local, invited_by_name, email_masked}` |
| `get_invitation_by_token(p_token)` | conta logada | o mesmo para o link |
| `accept_invitation(p_invitation_id)` | quem tem o e-mail | recriada: aceita o convite de dona |
| `accept_invitation_link(p_token)` | conta logada | como hoje; desde a `20261205122700`, sessão encerrada recebe `session_ended` (conta excluída continua recebendo `account_deleted` antes) |
| `change_membership_role`, `deactivate_membership`, `reactivate_membership`, `leave_establishment` | como hoje | passam a ir pela porta do salão |

## Dados do salão e primeiros passos

| Função | Quem | Notas |
|---|---|---|
| `get_establishment_registration(p_establishment_id)` | dona tudo; gerência nome, endereço e WhatsApp | profissional: `forbidden` |
| `save_establishment_registration(p_establishment_id, p_public, p_private, p_request_id)` | dona | devolve o cadastro e `missing_requirements` |
| `set_establishment_listed(p_establishment_id, p_listed)` | dona | `establishment_not_approved` |
| `get_onboarding_state(p_establishment_id)` | dona tudo; outros só `status` | ver [data-model.md](../data-model.md#primeiros-passos-e-análise-migration-4) |
| `skip_onboarding_item(p_establishment_id, p_item, p_skip)` | dona | |
| `submit_establishment_for_review(p_establishment_id)` | dona | recriada: e-mail à Horélia |
| `accept_establishment_terms(p_establishment_id, p_terms_version, p_privacy_version)` | dona | `terms_version_outdated` |

## Resumo

| Função | Quem | Notas |
|---|---|---|
| `get_salon_summary(p_establishment_id, p_year, p_month)` | dona, admin | `invalid_month`; taxa nula sem atendimento terminado |

## Segundo fator (com a function `second-step`)

| Função | Quem | Notas |
|---|---|---|
| `create_recovery_codes()` | conta com `aal2` | 10 códigos, uma vez |
| `private.use_recovery_code(p_profile_id, p_code)` | `service_role` (function) | marca o código como usado |
| `private.record_second_step_attempt(p_profile_id, p_ok)` | `service_role` | conta, trava, zera; fica no banco para a versão da function já publicada |
| `claim_second_step_attempt(p_profile_id)` | `service_role` (function) | reserva a tentativa e confere a trava num comando só, antes de conferir o código (migration `20261205122300`, F97); recusa com a trava |
| `release_second_step_attempt(p_profile_id)` | `service_role` (function) | a `second-step` devolve a tentativa só na falha do challenge ou numa lista fechada de erros do Auth anteriores à conferência do código; qualquer outra resposta conta, inclusive 5xx e rede (R-N7, F102, 15/12/2026; rever a lista a cada versão nova do Auth); o acerto zera a contagem |
| `private.reset_second_factor(p_profile_id, p_reason, p_actor)` | `service_role` | histórico; aviso por e-mail quando é o admin; desde a `20261205122900` apaga também o fator de registro e as marcas da pessoa; desde a `20261205123000` grava a saída de todos os lugares (`account_sign_outs`), encerra o computador do salão e apaga as sessões da pessoa no Auth (com os refresh tokens): depois do recover ou do reset, ela entra de novo antes de cadastrar o fator |
| `use_second_step_code(p_profile_id, p_factor_id)` | `service_role` (function) | migration `20261205122800` (auditoria antes do beta, F109): grava a janela de 30 s do código aceito; `false` quando o mesmo passo, ou o anterior, já foi usado; desde a `20261205122900`, `factor_not_registered` para fator que não é o de registro |
| `record_second_step_session(p_profile_id, p_session_id, p_factor_id)` | `service_role` (function) | desde a `20261205123000`: grava a marca com o fator conferido pela função; aceita só sessão nascida depois da última saída (`session_ended`); cria o fator de registro (`private.second_factor_registrations`) na primeira vez, se for o único fator verificado; recusa `factor_not_registered` para outro fator. A assinatura antiga, de 2 argumentos, fica só para o pgTAP 191 e usa o único fator verificado (tirar quando o 191 mudar) |

A function `second-step` grava a marca da sessão (`record_second_step_session`) só no `/verify`,
depois do código certo. O `/recover` não grava marca: depois do código de recuperação, a pessoa
cadastra o fator de novo, e a primeira conferência dele no `/verify` marca a sessão (F97, nota
R-N4 da revisão).

## Avisos no navegador

| Função | Quem | Notas |
|---|---|---|
| `register_web_push_subscription(p_endpoint, p_p256dh, p_auth, p_device_label)` | conta logada | idempotente pelo `endpoint` |
| `unregister_web_push_subscription(p_endpoint)` | conta logada | antes de sair da conta |
| `claim_notification_deliveries`, `finish_notification_delivery` | `service_role` | recriadas com `web_push` |
| `private.web_push_targets(p_notification_id)`, `private.web_push_data(p_notification_id)` | `service_role` (por função de leitura exposta só à function) | ver [data-model.md](../data-model.md#avisos-no-navegador-migration-8) |
| `finish_web_push_target(p_subscription_id, p_result)` | `service_role` | apaga em 404 e 410 |

## Admin (todas exigem o segundo passo quando `admin_second_step` está ligada)

| Função | Notas |
|---|---|
| `admin_create_establishment_draft(p_name, p_kind, p_owner_email)` | rascunho sem dona + convite de dona; `invitation_sent_recently` desde a `20261205122600` |
| `admin_invite_owner(p_establishment_id, p_email)` | para o rascunho da importação; `invitation_sent_recently` desde a `20261205122600` |
| `admin_import_catalog(p_document, p_submit)` | recriada: aceita e-mail sem conta (convida); `p_submit = true` recusa `submit_is_owner_only` |
| `admin_set_listed(p_establishment_id, p_listed, p_reason)` | só moderação, motivo obrigatório |
| `admin_set_establishment_location(p_establishment_id, p_lat, p_lng, p_reason)` | escolha P1; devolve nada; recusa principal `reason_required` (respostas de exemplo desde a F108) |
| `admin_activate_plan(p_establishment_id, p_plan_code)`, `admin_extend_trial(p_establishment_id, p_days, p_reason)` | teste e plano; devolvem nada; recusas `plan_not_found` e `invalid_status_transition` |
| `admin_reset_second_factor(p_email, p_reason)` | marca o pedido; a function apaga os fatores |
| `admin_publish_legal_version(p_kind, p_version, p_change_summary)` | termos da conta, privacidade e termos do estabelecimento; devolve nada; recusa `invalid_request` (`detail: version`) |

## Function `second-step` (nova, Deno)

`verify_jwt = true` (é chamada pela pessoa, com o token dela). Entradas validadas com zod.

| Rota | Entrada | O que faz | Saída |
|---|---|---|---|
| `POST /verify` | `{factor_id, code}` | confere a trava; chama `challenge` e `verify` do Auth com o token da pessoa; grava a tentativa | `200 {session}` com o token `aal2`; `409 {code: second_step_invalid\|second_step_locked\|code_already_used\|factor_not_registered\|session_ended, locked_until}` (as três últimas desde a F109; contam como tentativa) |
| `POST /recover` | `{code}` | confere a trava e o código; apaga os fatores pelo Auth admin; histórico | `200 {}`; `409` como acima |
| `POST /admin-reset` | `{request_id}` | lê o pedido de `admin_reset_second_factor`; apaga os fatores; põe o aviso na fila | `200 {}` |

Não registra código, e-mail nem id de pessoa em log ou no Sentry (lista branca do ADR-0034).

CORS (desde a F109): responde ao `OPTIONS` com 204 e põe `Access-Control-Allow-Origin` (com
`Vary: Origin`) só para as origens exatas de `NEGOCIOS_ALLOWED_ORIGINS`, lista separada por
vírgula; só `https://`, mais `http://localhost` e `http://127.0.0.1` para a pilha local; nunca
`*`. Vazia, nenhuma origem de navegador é aceita.
