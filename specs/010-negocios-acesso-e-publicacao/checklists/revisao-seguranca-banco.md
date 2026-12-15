# Revisão de segurança do banco da spec 010 (F94, T107)

**Alvo**: o banco da 010 em `origin/feat/010-db-access` (`HEAD` = `62811751`):

- as migrations `20261205120000` a `20261205120800` (M1 a M9);
- os pgTAP 181 a 190 e os ampliados (000, 001, 070 e outros);
- o seed, o `config.toml` e as respostas de exemplo novas.

Também entram:

- as funções de `origin/feat/010-functions`: `second-step`, o canal `web_push` do
  `dispatch-notifications` (`_shared/web_push.ts`), os e-mails novos e o passo `second_factor`
  do `account-cleanup`;
- a ferramenta do admin em `origin/feat/010-admin-tool` (`tools/catalog_import` e
  `tools/web_push`);
- a web e os pacotes que já estão no ramo do banco:
  - `apps/negocios/web/_headers`, `push-sw.js` e `turnstile.html`;
  - `packages/horelia_data/lib/src/session/browser_session_storage.dart`;
  - o segundo fator e o "sair de todos os lugares" em `packages/horelia_auth`.

**Data**: 07/12/2026. **Revisão independente**: só leitura e testes, nada corrigido. As
conclusões das frentes, em `docs/product/decisions.md`, não foram lidas.

**Ambiente**: pilha local, com Docker. O Docker Hub devolveu 429, então `kong`, `mailpit`,
`postgrest` e `storage-api` vieram do `mirror.gcr.io`, reetiquetados. A pilha subiu sem
`edge-runtime`, porque o `config.toml` declara `second-step` e a função não está no ramo do
banco. Nenhum acesso à nuvem, nenhuma chave.

## O que rodou

| Verificação | Resultado |
|---|---|
| `npx supabase db reset` (todas as migrations + seed) | ok |
| `npx supabase test db` | 97 arquivos, **3393 testes, PASS** |
| `npx supabase db lint --schema public,private --fail-on error` | sem erro |
| `supabase/tests/concurrency/run.sh` (cenários 1 a 33) | 168 checagens, 0 falhas, nenhum 40P01 cru, "every scenario has exactly one winner" |
| Cenário 33 (aceite do convite) | 8 checagens verdes (detalhe abaixo) |
| `deno fmt --check`, `deno lint`, `deno check --frozen */index.ts` (worktree de `feat/010-functions`) | ok, 47 arquivos |
| `deno test --frozen --allow-env` (mesmo worktree) | **190 passed, 0 failed** |
| `bash tools/quality/check_negocios_csp_test.sh` e `check_negocios_csp.sh` | ok |
| `node --test tools/quality/push_sw_test.mjs` | 15 de 15 |
| Catálogo: `SECURITY DEFINER` sem `search_path=''` em `public`/`private` | nenhuma (lint e leitura das migrations) |
| Catálogo: tabelas novas (`web_push_subscriptions`, `onboarding_skips`, `establishment_terms_acceptances` e as sete `private.*` da M5) | RLS ligado, nenhuma política, `revoke all` de `public`, `anon` e `authenticated` (as `private.*` também de `service_role`) |
| Catálogo: funções que leem `public.memberships` sem passar pela porta | ver B6 e as notas |
| Ataques com `psql` (`set local role` + `request.jwt.claims`, cada um em `begin/rollback`) | abaixo |

O Deno não estava instalado. Usei o binário oficial 2.5.6, a mesma versão do CI, baixado das
releases do GitHub para a pasta temporária da sessão.

Não rodaram:

- os testes Dart da ferramenta do admin (`tools/catalog_import` no ramo dela). Ficam com o CI;
- `supabase/tests/fixtures/generate.sh`: as respostas de exemplo não foram regeradas nem
  comparadas;
- o Turnstile no `WebView` do Android: o lado Android não está nestes ramos.

Cenário 33 da disputa:

- dez sessões aceitam o mesmo convite por e-mail: uma vira membro, a ficha fica com a conta dela
  e nove são recusadas;
- nove pessoas usam o mesmo link: uma fica esperando a dona e oito são recusadas;
- a dona confirma dez vezes ao mesmo tempo: uma vira membro, a ficha fica só com essa conta e
  nove são recusadas.

Contas do seed usadas nos ataques:

- Studio Lírio: dona Lívia Prado, gerência Renata Gomes, profissional Paula Nunes;
- Espaço Dália: dona Dália (a "dona de outro salão"; num ataque, também admin);
- Salão Jasmim, em análise: dona Joana, com o convite de gerência pendente;
- Studio Primavera: rascunho sem dona, com o convite da dona pendente;
- cliente Lívia Santos.

---

## Tabela dos ataques

Cada linha é uma tentativa. "Recusado" é o resultado esperado. "**Passou**" aponta para um
achado.

| # | Quem | Tentativa | Resultado |
|---|---|---|---|
| A1 | `anon` | `get_my_access`, `list_team_access`, `register_web_push_subscription`, `get_invitation_by_token`, `sign_out_everywhere` | recusado: `permission denied for function` |
| A1 | `anon` | ler `web_push_subscriptions`, `onboarding_skips`, `establishment_terms_acceptances` | recusado: `permission denied for table` |
| A1 | `anon` | ler `private.second_factor_recovery_codes` | recusado: `permission denied for schema private` |
| A2 | cliente | `get_my_access`, `list_team_access`, `get_onboarding_state`, `get_salon_summary` do Lírio | recusado: `not_found` |
| A2 | cliente | `record_second_step_attempt`, `use_recovery_code`, `reset_second_factor`, `second_step_locked_until`, `finish_web_push_target` | recusado: `permission denied` (só `service_role`) |
| A2 | cliente | `admin_reset_second_factor`, `admin_create_establishment_draft`, `admin_invite_owner`, `create_invitation` | recusado: `forbidden` |
| A2 | cliente | ler `web_push_subscriptions`, `private.shared_device_sessions` | recusado: `permission denied` |
| A2 | cliente | ler `invitations` do Lírio | 0 linhas |
| A3 | dona de outro salão | `get_my_access`, `list_team_access`, `get_onboarding_state`, `get_salon_summary`, `get_establishment_registration`, `skip_onboarding_item`, `set_establishment_listed`, `accept_establishment_terms`, `resend_invitation` no Lírio | recusado: `not_found` |
| A3 | dona de outro salão | `create_invitation` no Lírio | recusado: `forbidden` |
| A3 | dona de outro salão | ler `invitations` do Lírio | 0 linhas; `onboarding_skips` dá `permission denied` |
| A4 | gerência | `create_invitation`, `list_team_access`, `set_establishment_listed`, `save_establishment_registration` | recusado: `forbidden` |
| A4 | gerência | `get_onboarding_state` | só `{"status"}` (contrato) |
| A5 | profissional | `list_team_access`, `get_salon_summary`, `create_invitation`, `get_establishment_registration`, `admin_reset_second_factor` | recusado: `forbidden` |
| A5 | profissional | `get_onboarding_state` | só `{"status"}` |
| A6 | dona sem o segundo passo (chave ligada, `aal1`) | `get_salon_summary`, `list_team_access`, `create_recovery_codes` | recusado: `second_step_required` |
| A6 | dona sem o segundo passo | ler `clients` e `appointments` do Lírio | 0 linhas |
| A6 | dona sem o segundo passo | `get_my_access` | responde `second_step: enroll` (contrato) |
| A6 | dona com `aal2` e TOTP de 31 dias | as mesmas | recusado: `second_step_required`; 0 linhas |
| A6 | gerência `aal1` | `get_salon_summary` | recusado: `second_step_required` |
| A6 | controle: dona `aal2` com TOTP de agora | ler `clients` | 1 linha (passa, como deve) |
| A7 | painel com versão 49, mínimo 50 | `get_salon_summary` | recusado: `client_outdated`; `get_my_access` diz `client: outdated`; RLS dá 0 linhas |
| A7 | painel com versão `abc` | `get_salon_summary` | recusado: `client_outdated` |
| A7 | sem cabeçalho de versão, mínimo 50 | ler `clients` | **passa**. É o desenho (o app da cliente e a ferramenta não mandam o cabeçalho): nota N1 |
| A8 | dona com sessão encerrada por "sair de todos os lugares" | `get_salon_summary` | recusado: `session_ended`; RLS dá 0 linhas; `get_my_access` diz `session: ended` |
| A8 | dona com sessão encerrada | `create_recovery_codes` | **passou**: gerou 10 códigos novos e apagou os antigos (M2) |
| A8 | dona com sessão encerrada | `register_web_push_subscription` | **passou** (M2, B2) |
| A8 | cliente com sessão encerrada | `list_my_appointments`, ler `appointments` e `profiles` | **passou** (M2) |
| A9 | conta excluída de verdade (`private.erase_account` da gerência) | `get_salon_summary` | recusado: `not_found`; 0 linhas de `clients` |
| A9 | conta excluída de verdade | inscrições, códigos, tentativas, saída global e vínculos | 0 de cada |
| A9 | conta excluída | `register_web_push_subscription`, `create_invitation` | recusado: `account_deleted` |
| A10 | outra conta | `accept_invitation` da gerência do Jasmim e da dona do Primavera | recusado: `invitation_email_mismatch` |
| A10 | outra conta | `get_invitation` da gerência do Jasmim | só `other_email`, nome do salão e e-mail mascarado (US-100, cenário 8) |
| A10 | qualquer conta | `get_invitation` com id aleatório, `get_invitation_by_token` com token errado | recusado: `not_found` |
| A10 | cliente e dona de outro salão | `resend_invitation` do convite da dona | recusado: `not_found` |
| A11 | dona do Jasmim (em análise) | `update establishments set status` | recusado: `permission denied` |
| A11 | dona do Jasmim | escrever em `onboarding_skips`, `establishment_terms_acceptances`, `invitations`, `memberships` | recusado: `permission denied` |
| A11 | dona do Jasmim | `update establishments set latitude, longitude` pela Data API | **passou** (B5) |
| A12 | cliente | registrar o `endpoint` de outra pessoa | **passou**: a inscrição muda de dona e de chaves (B1) |
| A12 | cliente | registrar `https://169.254.169.254/latest` | **passou** (M3) |
| A13 | admin `aal1`, com a chave do admin ligada | `approve_establishment`, `admin_reset_second_factor` | recusado: `forbidden` |
| A13 | admin `aal2` com sessão encerrada | ler o `audit_log` inteiro | **passou**: 520 linhas (M2) |
| A13 | admin `aal2` com sessão encerrada | `admin_extend_trial` | **passou da porta** e parou só na regra (`invalid_status_transition`) (M2) |

---

## Achados

### M1. Médio: a trava de 5 erros (FR-025) se contorna chamando o Auth direto

**Onde**:

- `supabase/migrations/20261205120400_add_salon_gate.sql:186-200`: `private.second_step_ok` aceita
  qualquer token `aal2` com `totp` no `amr`;
- `supabase/functions/second-step/handler.ts:181-243` (`feat/010-functions`): a contagem existe
  só dentro da function.

**Cenário**: quem tem a sessão `aal1`, ou seja, quem conseguiu o código do e-mail, chama
`/auth/v1/factors/{id}/challenge` e `/verify` direto, sem passar pela function. A contagem de
`private.second_factor_attempts` nunca anda. O que sobra é o `token_verifications = 30` por 5
minutos por IP do Auth (`supabase/config.toml:216`), e com vários IPs isso também cai. São
cerca de 8.600 tentativas por dia por IP, contra as 480 da trava. O `research.md` (R4) admite o
desvio, mas a FR-025 diz que cinco erros DEVEM travar.

**Correção sugerida** (banco + function):

- quando o `verify` der certo, a function grava `(session_id, totp_at)` numa tabela privada;
- `second_step_ok` exige essa marca para o `session_id` do token, com o mesmo instante do `amr`;
- assim, um `aal2` obtido fora da function não abre o salão.

Se o dono preferir manter como está, registrar o risco aceito no ADR-0038 dizendo que a trava
é contornável com vários IPs.

### M2. Médio: "Sair de todos os lugares" não fecha o app da cliente, o admin nem as funções fora do salão

**Onde**:

- `private.session_is_live` (`20261205120400_add_salon_gate.sql:146`) só é chamada pela porta do
  salão (`salon_gate`, `gate_ok`);
- `private.is_platform_admin` (mesmo arquivo, linha 376) não a chama;
- `public.create_recovery_codes` (linhas 1156-1170) confere só `aal = aal2`. Não chama
  `session_is_live` nem exige o TOTP de menos de 30 dias de `second_step_ok`;
- `register_web_push_subscription`, `mark_shared_device_session` e as funções e políticas do app
  da cliente também não a chamam.

**Prova** (A8 e A13): depois da saída global, com o token antigo:

- a cliente lista os agendamentos e lê o perfil;
- a dona gera 10 códigos de recuperação novos, o que apaga os dela, e registra uma inscrição de
  aviso;
- o admin lê o `audit_log` inteiro e passa da porta em `admin_extend_trial`.

Vale enquanto o token durar, até `jwt_expiry = 3600` (1 hora). Se a chamada global do Auth
falhar, a sessão continua viva e o refresh renova o token.

**Risco**: a FR-029 manda terminar as sessões "no Negócios e no app da cliente na consulta
seguinte". O caso real é o celular roubado ou o computador do salão esquecido aberto. Por uma
hora, quem tem o token troca os códigos de recuperação (some o acesso de volta da dona) e, sendo
admin, age em qualquer salão.

**Correção sugerida** (banco):

- `is_platform_admin()` e `create_recovery_codes()` passam a exigir `private.session_is_live()`;
- `create_recovery_codes()` exige `private.second_step_ok()`, e não só `aal2`;
- para o app da cliente, uma de duas:
  - pôr `session_is_live()` em `private.assert_profile_active` e nas políticas `*_select_own`;
  - ou reduzir o `jwt_expiry` e registrar no ADR que "na consulta seguinte" quer dizer "em até N
    minutos".

### M3. Médio (functions): endereço de aviso sem lista de hosts, e o redirecionamento é seguido (SSRF cego)

**Onde**:

- `20261205120700_add_web_push.sql:71`: `register_web_push_subscription` só confere `^https://`;
- `supabase/functions/_shared/web_push.ts:308-316`: `buildWebPushRequest` também só confere o
  `https:`;
- `supabase/functions/dispatch-notifications/handler.ts:648`: `deps.fetch(request.url, …)` sem
  `redirect: "manual"`.

**Cenário**: qualquer conta registra `https://atacante.tld/x` (A12 aceitou até
`https://169.254.169.254/latest`). Quando essa pessoa é da equipe de um salão e sai um aviso, a
function faz o POST. Uma resposta `302` para um endereço interno é seguida. O corpo é
descartado, por isso o SSRF é cego. Não conferi se o edge runtime bloqueia faixas privadas.

**Correção sugerida**:

- aceitar só os serviços de push conhecidos (`fcm.googleapis.com`,
  `updates.push.services.mozilla.com`, `*.push.apple.com`, `*.notify.windows.com`), no banco e
  na function;
- `redirect: "manual"`, com 3xx tratado como falha.

Na mesma linha (functions, baixo):

- não há limite de inscrições por pessoa, e o envio é em série, com 10 s por alvo. Uma pessoa
  com 50 inscrições mudas trava a rodada inteira;
- `web_push_invalid_target` não apaga a inscrição.

Sugestão: limite de 10 inscrições por pessoa, envio em paralelo com `allSettled` e apagar depois
de N falhas.

### M4. Médio: o e-mail de contato do salão vai em claro para o `audit_log`

**Onde**:

- `supabase/migrations/20261123192429_add_audit_log.sql:237-240`: o gatilho da spec 001 em
  `establishments_private` grava `contact_email` inteiro;
- `public.save_establishment_registration` (`20261205120200_add_registration_rpcs.sql:193-210`)
  mascara o e-mail no registro dela (`establishment.registration_updated`), mas o `UPDATE` em
  `establishments_private` dispara o gatilho antigo.

**Prova**: a dona salva `contact_email = dona.pessoal@gmail.com` e ficam duas linhas:

- `establishment.registration_updated`, com o e-mail mascarado;
- `establishment_private.updated`, com `"contact_email": "dona.pessoal@gmail.com"`.

O seed já tem 32 linhas assim. Nenhuma outra tabela da 010 deixou e-mail em claro: convites e
reenvios usam `email_masked`, e nenhum aviso tem `@` no conteúdo.

**Risco**: a lista pede "nada de e-mail em claro no `audit_log`". Na profissional autônoma, o
e-mail de contato costuma ser o pessoal, e o histórico guarda a cópia mesmo depois da troca.
Quem lê é só a dona e o admin.

**Correção sugerida** (migration nova): recriar `private.audit_establishments_private` com
`private.mask_email(contact_email)` (e o celular com os dois últimos dígitos). Decidir se as
linhas antigas são reescritas com `horelia.erasure`.

### B1. Baixo: quem souber o endereço de uma inscrição de aviso toma a inscrição

**Onde**: `20261205120700_add_web_push.sql:79-81`, `on conflict (endpoint) do update set
profile_id = excluded.profile_id, p256dh = …, auth_secret = …`.

**Prova** (A12): a cliente registra o endereço da dona, e a linha passa a ser da cliente, com as
chaves dela. A dona para de receber os avisos. O endereço é uma URL longa e aleatória, difícil
de descobrir. O código diz que é para o navegador compartilhado.

**Correção sugerida**: só trocar de dona quando `p256dh` e `auth` forem os mesmos. Se não forem,
recusar.

### B2. Baixo: o aviso no navegador não passa pela porta

**Onde**: `20261205120700_add_web_push.sql:105-137` (`private.web_push_targets`) e
`public.sign_out_everywhere` (`20261205120400_add_salon_gate.sql:1123`).

**Cenário**:

- a saída global não apaga as inscrições, então o aparelho que ficou para trás segue recebendo
  os avisos (dia, hora e serviço);
- a dona ou a gerência sem o segundo passo também recebe;
- com M2, um token encerrado ainda registra inscrição nova.

O conteúdo não tem dado pessoal (FR-044), por isso é baixo.

**Correção sugerida**:

- `sign_out_everywhere` apaga as inscrições da pessoa;
- ou a inscrição guarda o `session_id` e `web_push_targets` ignora sessões que não estão vivas.

### B3. Baixo (functions): zerar o segundo fator não encerra as sessões `aal2` já emitidas

Isto foi inferido da leitura, não provado.

**Onde**: `second-step/handler.ts:256-258` (`deleteAllFactors`) e `private.reset_second_factor`.

**Cenário**: depois do reset por celular perdido, uma sessão viva que já tinha o `amr` `totp`
segue passando em `second_step_ok` até 30 dias.

**Correção sugerida**: o reset encerra as sessões da pessoa. Por exemplo, grava
`account_sign_outs` com `now()`, que a porta já respeita.

### B4. Baixo (app, ainda não ligado): a sessão "só nesta aba" não está ligada no Negócios

**Onde**: `apps/negocios/lib/app/bootstrap.dart:51` chama `HoreliaSupabase.initialize` sem
`PanelSessionStorage`. `useSharedDevice` não é chamado fora dos testes.

**Cenário**: hoje, na web, a sessão vai para o armazenamento padrão (`localStorage`). A FR-028
ainda não vale no app. O limite de 8 horas do servidor (`shared_device_sessions`) não depende
disso.

Ao ligar, cuidar de três coisas (inferido, sem prova no navegador):

- o Chrome restaura o `sessionStorage` em "reabrir aba fechada" e em "duplicar aba";
- o gotrue espalha a sessão para as outras abas pelo `BroadcastChannel`;
- o verificador do PKCE fica no `localStorage`.

**Correção sugerida**: frente do Negócios, quando a tela de entrar da 010 entrar.

### B5. Baixo: o GRANT antigo de `UPDATE` em `establishments` e `establishments_private` passa ao largo das funções da 010

**Onde**:

- `20261123191807_add_establishments_and_memberships.sql:463` e `:481`;
- `20261124190200_add_establishment_public_profile.sql:116`.

A dona escreve direto pela Data API, passando pela porta (`establishments_update_owner`).

**Prova** (A11): a dona do Jasmim, em análise, muda latitude e longitude direto. Escrevendo
direto, ela evita:

- a recusa `establishment_not_approved` de `set_establishment_listed` (`listed` também está no
  GRANT);
- o histórico `establishment.registration_updated`;
- a regra P1-A, pela qual a Horélia põe o ponto na análise.

A trava de situação (`establishments_guard`) e a validação continuam valendo.

**Correção sugerida**: revogar o `UPDATE` por colunas que as funções da 009 e da 010 cobrem, ao
menos `listed`, `latitude`, `longitude`, `slug` e as quatro de `establishments_private`. Antes,
conferir se algum app ainda escreve direto.

### B6. Baixo: foto de avaliação retirada, pelo vínculo sem a porta

**Onde**: `public.can_read_review_media` (`20261202120200_add_reviews_and_photos.sql:624`) lê
`public.memberships` sem `gate_ok`.

**Cenário**: um membro com sessão encerrada, sem o segundo passo ou com o app desatualizado
ainda abre as fotos das avaliações `taken_down` do salão no Storage. As publicadas já são
públicas.

**Correção sugerida**: trocar o `exists` por `private.has_role(v_review.establishment_id,
'{owner,manager,professional}')`.

### B7. Baixo (web e ferramenta)

- `apps/negocios/web/_headers:15`:
  - HSTS sem `includeSubDomains`, que deve entrar quando houver domínio próprio;
  - falta `Cross-Origin-Opener-Policy: same-origin`.
- `tools/catalog_import/lib/src/cli/connect.dart:181` (`feat/010-admin-tool`): no Windows,
  `cmd /c start "" <url>` executa `&…` vindo de `TURNSTILE_PAGE_URL`. A fonte é local, do dono.
  Recusar URL que não seja `https:` ou usar `rundll32 url.dll,FileProtocolHandler`.
- `tools/web_push/generate_vapid_keys.ts:61` imprime a chave privada no terminal. Não grava
  arquivo, o que está certo. O README deve dizer que o dono roda o gerador na máquina dele,
  nunca numa sessão de agente.

### Notas (sem correção pedida)

- **N1.** Sem o cabeçalho `x-horelia-build`, a chamada passa (A7). É o desenho: o app da cliente
  e a ferramenta não mandam o cabeçalho. A versão mínima é compatibilidade, não segurança.
- **N2.** Os códigos de recuperação usam `get_byte % 31`, com um viés pequeno em 8 dos 31
  símbolos. Sobram cerca de 49 bits por código. Ficam só com bcrypt (custo 8), e nenhuma
  função os devolve.
- **N3.** `get_invitation` mostra o nome do salão e o e-mail mascarado a quem tiver o id do
  convite (estado `other_email`). É o cenário 8 da US-100. O id é UUID e só vai no e-mail.
- **N4.** `get_my_access` responde a quem tem a sessão encerrada ou não fez o segundo passo, com
  `session: ended` e `second_step: enroll`. É o contrato: é por ela que a tela sabe o que pedir.
- **N5.** O seed e o `config.toml` não têm chave de verdade. O captcha está `enabled = false`, com
  a chave pública de teste do Cloudflare. TOTP: `enroll_enabled` e `verify_enabled` ligados.
  `[functions.second-step]` tem `verify_jwt = true`. As duas chaves de `security_switches`
  nascem em `false`, e o canal `web_push` nasce desligado.

---

## A lista da T107, item a item

- **Tabela nova com RLS, sem política e sem GRANT**: **ok**. As três de `public` e as sete
  `private.*` da M5 estão com RLS ligado, sem política e com `revoke all`. A1, A2, A3 e A11 dão
  `permission denied`.
- **`security definer`, `search_path = ''`, nomes qualificados, `revoke` e `grant` em cada
  função**: **ok**.
  - O lint passou, e nenhuma `SECURITY DEFINER` de `public`/`private` está sem `search_path`.
  - As `private.*` novas têm `revoke` de `public, anon, authenticated, service_role`. A exceção é
    `my_staff_member_ids`, apoio de RLS, que segue com `authenticated`.
  - As públicas têm `revoke` de `public, anon, service_role` e `grant` a `authenticated`.
- **Só `service_role`**: **ok**. Isso vale para `record_second_step_attempt`,
  `second_step_locked_until`, `use_recovery_code`, `reset_second_factor`,
  `finish_web_push_target`, `finish_notification_delivery`, `claim_account_cleanups` e
  `finish_account_cleanup`. Com `authenticated`, todas dão `permission denied` (A2).
- **Ordem da porta** (sessão, versão, segundo passo): **ok** em `salon_gate`, `gate_ok`,
  `has_role`, `establishment_ids_for`, `require_salon_member`, `salon_viewer`,
  `client_record_access`, `require_review_member`, `my_staff_member_ids` e
  `membership_for_owner`.
  - Todas as políticas das tabelas do salão passam por essas funções.
  - As funções das specs 004 a 009 que leem `memberships` sem a porta são estas:
    - `get_my_access` e `list_my_establishments`, de propósito;
    - os gatilhos;
    - as exportações e a exclusão;
    - `accept_invitation` e `accept_invitation_link`;
    - `can_read_review_media` (B6).
  - Fora da porta, por desenho, ficam o admin, o suporte (`has_support_access`) e as funções da
    pessoa. M2 mostra o efeito disso na saída global.
- **Códigos e segredos do segundo fator só com hash**: **ok**. Os códigos ficam em bcrypt, e o
  segredo do TOTP fica no Auth, nunca no banco.
- **Trava sem jeito de contornar**: **não**. A trava se contorna pelo Auth direto (M1). A
  contagem em si não é alcançável pela API (A2).
- **Convite**: **ok**.
  - O token tem 244 bits e só o `sha256` fica guardado. Vence em 7 dias, e o reenvio cancela o
    antigo.
  - Só aceita quem tem o e-mail confirmado igual ao do convite (A10).
  - Fora de `pending`, a tela mostra só o nome do salão.
  - O cenário 33 dá um vencedor em cada corrida.
- **"Sair de todos os lugares" recusa as sessões antigas na hora**: **só no salão** (A8). O app
  da cliente, o admin, `create_recovery_codes` e o aviso no navegador continuam (M2, B2).
- **Aviso no navegador**: **ok** com B1, B2 e M3.
  - Só a dona, a gerência e a profissional do horário recebem, e nunca quem fez a ação.
  - O canal nasce desligado.
  - `endpoint`, `p256dh` e `auth` não saem para ninguém: a tabela não tem GRANT, e
    `web_push_targets` só serve a `service_role`.
- **Nada pessoal no log, no Sentry, no `audit_log`, no e-mail e no aviso**: **não**, por M4. O
  resto está ok:
  - os logs das functions levam só códigos;
  - o Sentry usa lista branca;
  - os e-mails escapam o HTML e levam só links com UUID;
  - o aviso leva só tipo, data, fuso e serviço;
  - os convites no `audit_log` vão mascarados.
- **Exclusão da conta**: **ok**.
  - `erase_access_of_profile` apaga códigos, tentativas, pedidos de reset, sessões
    compartilhadas, saída global, inscrições e pulos (A9).
  - `get_account_deletion_summary` mostra `second_factor` e `web_push_devices`.
  - `private.account_data_export` traz `negocios_access`.
  - O `account-cleanup` apaga os fatores no Auth (passo `second_factor`, idempotente).
- **`config.toml` e seed sem chave**: **ok** (N5).
- **Cabeçalhos e `sessionStorage`**: **ok** nos cabeçalhos, com B7, e com o desvio de B4 no
  `sessionStorage`.
  - A CSP não tem `unsafe-inline` nem `unsafe-eval`; só `wasm-unsafe-eval`.
  - `frame-src` é só `challenges.cloudflare.com`, e `frame-ancestors 'none'` vale para todas as
    páginas, `turnstile.html` incluída.
  - `turnstile.html` não tem script em linha e confere a `sitekey`.
  - `push-sw.js` monta o link localmente, com UUIDs conferidos.
  - O `sessionStorage` existe, mas ainda não está ligado no app (B4).

## Veredito

**Não pode enviar.** Antes do push, pedir à frente do banco:

- **M2**: `session_is_live` no admin e em `create_recovery_codes`, e a decisão sobre o app da
  cliente;
- **M4**: o e-mail em claro no histórico.

As duas correções cabem numa migration nova sobre M1 a M9.

**M1** precisa de uma decisão do dono: a marca da function no banco, ou o risco aceito escrito
no ADR-0038.

**M3** é das functions e tem de estar corrigido antes de ligar o canal `web_push` (T116 e
seguintes). Não segura o banco.

Os baixos podem seguir para depois do envio, com dono e tarefa.

---

## Reconferência de 08/12/2026

**Alvo**:

- o banco em `origin/fix/010-db-follow-ups` (F93, `HEAD` = `6eac0d2f`), sobre
  `origin/feat/010-db-access`. São dez migrations, `20261205120900` a `20261205121800`, e o pgTAP
  novo `191_security_review`;
- as funções, o `horelia_auth` e a ferramenta em `origin/fix/010-functions-security` (F95), os
  commits `677e0be2` a `70575e27`.

Cada ramo foi lido e rodado num `git worktree` separado, contra a pilha local. Só leitura, nada
na nuvem.

A migration `20261205121900` (o `plan_usage` sem limite quando não há plano ativado) chegou
depois, em `72f7ddee`. Ela foi conferida à parte, no fim desta seção.

### O que rodou

| Verificação | Resultado |
|---|---|
| `db reset` (até `20261205121800`) | ok |
| `test db` | 98 arquivos, **3465 testes, PASS** |
| `db lint --schema public,private --fail-on error` | sem erro |
| Disputa, cenários 1 a 33 | 168 checagens, 0 falhas, um vencedor em cada cenário; cenário 33 com as mesmas 8 checagens verdes |
| `deno fmt --check`, `deno lint`, `deno check --frozen` (F95) | ok |
| `deno test --frozen --allow-env` (F95) | **200 passed, 0 failed** |
| `deno test` em `tools/web_push` | 7 passed, 1 ignorado |
| `flutter test` em `packages/horelia_auth` (F95) | 82 verdes |
| `dart test` em `tools/catalog_import` (F95) | 164 verdes |
| Ataques A1 a A13 de novo, mais os grupos novos R1 a R5 | abaixo |

Os testes das funções usam banco, Auth e serviço de push falsos. Não há teste que ligue a
function ao banco da F93. A ligação entre as duas pontas (a function grava a marca, a porta a
exige) foi conferida lendo o código e com os ataques R1 no banco.

### Achados da primeira rodada

| Achado | Situação | Prova |
|---|---|---|
| **M1** (trava contornável pelo Auth direto) | **corrigido** | `private.second_step_sessions` e `record_second_step_session` (só `service_role`). `second_step_ok` passa a exigir a marca da sessão do token, e a function grava a marca depois de um `verify` que passou pela trava. R1: com `aal2` e TOTP de agora, mas sem a marca, a resposta é `second_step_required` e o RLS dá 0 linhas. A marca de outra sessão também dá 0 linhas. Com a marca, passa. A cliente chamando `record_second_step_session` recebe `permission denied`. O `horelia_auth` passa a verificar pela function (`second-step/verify`) e recebe a sessão nova dela. |
| **B3** (reset sem encerrar o `aal2`) | **corrigido** | `reset_second_factor` apaga as marcas. R1: depois do reset, `second_step_required`. |
| **M2** (saída global fora do salão) | **corrigido no painel; aceito no app da cliente** | `session_is_live` agora vale em `is_platform_admin`, `create_recovery_codes`, `mark_shared_device_session`, `accept_invitation` e `register_web_push_subscription`. `create_recovery_codes` passa a exigir `second_step_ok`. R2, com a sessão encerrada: o admin lê 0 linhas do `audit_log`, e `admin_extend_trial` e `approve_establishment` dão `forbidden`. Os códigos de recuperação, a inscrição de aviso e o aceite do convite dão `session_ended`. O app da cliente segue funcionando por até 1 hora, como o dono aceitou (comentário da `20261205121300`). Ver R-N1. |
| **B2** (aviso sem a porta) | **corrigido** | `sign_out_everywhere` apaga as inscrições da pessoa (R2: 0 depois). `web_push_targets` só serve a quem passa pela porta (`passes_door_offline`). Isso foi lido no código, não provado com envio. |
| **M3** (SSRF no endereço do aviso) | **corrigido** | No banco, `private.is_known_push_endpoint`. R3 recusa `169.254.169.254`, `fcm…@evil`, a porta `:8443`, `fcm.googleapis.com.evil.example` e `…notify.windows.com.example.org`, e aceita `wns2-…notify.windows.com`. Na function, `isPushServiceEndpoint` faz a mesma lista, sem porta e sem usuário, e o envio usa `redirect: "manual"` com no máximo 5 em paralelo. O banco guarda no máximo 10 inscrições por pessoa. |
| **B1** (tomada da inscrição) | **corrigido** | R3: `push_subscription_taken` quando as chaves são outras. |
| **M4** (e-mail em claro no `audit_log`) | **corrigido** | O gatilho mascara (`d***@gmail.com`), e as linhas antigas foram reescritas. A varredura dá 0 e-mails em claro no `audit_log`. |
| **B5** (`UPDATE` direto) | **corrigido em parte** | `latitude`, `longitude` e `listed` dão `permission denied` (R5). Ver R-N2. |
| **B6** (fotos sem a porta) | **corrigido** | `can_read_review_media` usa `private.has_role`. Isso foi lido no código, sem prova com arquivo no Storage. |
| **B7**, ferramenta | **corrigido** | `browserCommand` só abre `https` (ou `http` local) e não usa shell. O gerador VAPID grava a chave privada num arquivo `0600` (`createNew`), fora da tela. |
| **B4** e a parte web do **B7** | **pendentes, com a F90** | Ver "O que falta" abaixo. |

Os ataques A1 a A13 da primeira rodada deram o mesmo resultado ou passaram a ser recusados. Só
três linhas mudaram, todas para mais fechado:

- A6, controle com token feito à mão: agora dá 0 linhas, porque o token não tem a marca da
  function. É o esperado depois do M1.
- A11: `UPDATE` direto de latitude passou a dar `permission denied`.
- A12 e A13: viraram recusa.

A10 continua igual: `invitation_email_mismatch` e `other_email` com o e-mail mascarado.

### Notas da reconferência (sem correção pedida antes do envio)

- **R-N1.** A FR-029 (`spec.md:740`) ainda diz "no Negócios e no app da cliente na consulta
  seguinte", e a linha 978 diz que vale para os dois apps. A decisão do dono (até 1 hora no app
  da cliente) está só no comentário da migration e em `decisions.md`. Sugiro alinhar o texto da
  spec, frente de specs.
- **R-N2.** Continuam abertos para escrita direta da dona:
  - em `establishments`: `slug`, `name` e `timezone`;
  - as quatro colunas de `establishments_private`.

  R5 mostra que `slug` e `contact_email` passam. A validação (`establishments_validate`) e o
  histórico, agora mascarado, continuam valendo. O que se perde é só a recusa
  `slug_unavailable` com a mensagem certa e o registro `establishment.registration_updated`.
  Fica baixo.
- **R-N3.** `save_establishment_registration` ainda aceita `latitude` e `longitude` vindos da
  dona. A P1-A ("a Horélia põe o ponto") vale pela tela, não pelo banco. Parece de propósito,
  para quando o mapa existir. Se não for, tirar as duas chaves da lista da função.
- **R-N4.** Na recuperação por código (`/recover`), a function grava a marca da sessão (ainda
  `aal1`) e depois zera o fator. Se a pessoa cadastrar um fator novo na mesma sessão chamando o
  Auth direto, a marca já existe e a porta passa sem a trava. Só chega aqui quem acabou de usar
  um código de recuperação válido, então o risco é baixo. Para fechar, gravar a marca só no
  `verify`, ou apagar as marcas no reset que vem do `/recover`.
- **R-N5.** A disputa entre `/verify` em paralelo (todos leem a trava antes do primeiro erro ser
  contado) continua. Com códigos de 6 dígitos, isso dá algumas tentativas a mais por rajada.
  Fica como nota.

### O que falta para B4 e a parte web do B7 (F90)

- **B4.**
  - Ligar a `PanelSessionStorage` no `bootstrap.dart` do Negócios e chamar `useSharedDevice`
    na tela de entrar, antes do pedido do código.
  - Recusar a sessão que chega das outras abas pelo `BroadcastChannel` numa aba de computador
    do salão.
  - Decidir o que fazer com o `sessionStorage` que o navegador devolve em "reabrir aba"
    (desistir dele ou apoiar no limite de 8 horas do servidor) e registrar na spec.
- **B7 web.**
  - `Strict-Transport-Security` com `includeSubDomains` quando houver domínio próprio.
  - `Cross-Origin-Opener-Policy: same-origin`.
  - A checagem `check_negocios_csp.sh` exigindo `X-Content-Type-Options`, `Referrer-Policy` e
    `Permissions-Policy`.

### Veredito da reconferência

- **Banco da 010 (até `6eac0d2f`): pode enviar.** Os quatro médios e os baixos de banco estão
  corrigidos e provados na pilha. As notas R-N1 a R-N5 não seguram o envio. A `20261205121900`
  não foi revisada: se entrar no mesmo push, precisa de uma leitura antes.
- **Funções da 010 (até `70575e27`): pode enviar.** O canal `web_push` continua desligado até a
  T116.

### A `20261205121900` (commit `72f7ddee`)

A migration recria duas funções:

- `private.plan_usage`: o limite e o próximo plano vêm nulos até o plano ser ativado;
- `public.get_salon_summary`: `max_active_staff` nulo e `over_limit` falso até a ativação.

As duas continuam `SECURITY DEFINER`, com `search_path = ''` e nomes qualificados.
`plan_usage` está fechada para todos os papéis da API. `get_salon_summary` está aberta só para
`authenticated` e passa pela porta (`salon_door`), ou pelo admin, que agora exige sessão viva.
Nenhum dado pessoal entra: só código e nome do plano, contagens e datas.

| Verificação | Resultado |
|---|---|
| `db reset` (até `20261205121900`) | ok |
| `test db` | 98 arquivos, **3467 testes, PASS** |
| `db lint` | sem erro |
| Disputa | 168 checagens, 0 falhas, um vencedor em cada cenário |
| `get_salon_summary`: `anon`, cliente, dona de outro salão, gerência, profissional | `permission denied`, `not_found`, `not_found`, `forbidden`, `forbidden` |
| `get_salon_summary`: dona com sessão encerrada; dona sem o segundo passo, com a chave ligada | `session_ended`; `second_step_required` |
| `private.plan_usage` chamada pela dona | `permission denied` |
| Dona do Lírio, em teste e sem plano ativado | `"plan": {"code": "flor", "max_active_staff": null}` |

**Veredito da `20261205121900`: pode enviar.** Com ela, o banco da 010 completo, até
`72f7ddee`, **pode enviar**.

---

## Reconferência do B4 e do B7 web (08/12/2026)

**Alvo**: `origin/integ/010-negocios-ready` em `c63f73ed`, lido num `git worktree`. O topo
anunciado, `1b10a49a`, **ainda não estava no `origin`** quando conferi e **não foi revisado**.
Só leitura, nada na nuvem.

### B4: sessão só nesta aba

O que está ligado no código:

- `apps/negocios/lib/app/bootstrap.dart:54-68`: a mesma `PanelSessionStorage` vai para o
  Supabase e para o DI, então a escolha da tela de entrar muda o armazenamento que o Supabase
  usa de fato;
- `sign_in_view_model.dart`: `useSharedDevice` é chamado antes de `requestEmailCode`;
- `panel_session_repository.dart`: grava `horelia.tab-only` na aba antes do código;
- `apps/negocios/web/tab_guard.js`: carrega antes do app (`index.html`), e o
  `flutter_bootstrap.js` espera o `start` antes do `load`. Ele faz três coisas:
  - corta o `BroadcastChannel` `sb-*-auth-token` nas duas direções numa aba do computador do
    salão;
  - esquece a sessão na cópia de uma aba viva;
  - esquece a sessão na aba que reabre depois de fechada, quando não é recarga.

  O arquivo só apaga chaves e nunca lê o conteúdo da sessão. Está com `no-cache` no `_headers`
  e é servido pelo próprio site, então `script-src 'self'` basta.

O que rodou:

| Verificação | Resultado |
|---|---|
| `node --test apps/negocios/test/web/tab_guard_test.cjs` | 6 de 6 |
| Prova minha no Chromium (Playwright), só com o `tab_guard.js` numa página de teste | ver abaixo |

Resultado da prova no Chromium:

- a aba do salão não recebe o login de outra aba, e a outra aba não recebe o dela (0 mensagens
  nos dois sentidos);
- a cópia aberta por `window.open` sai sem sessão;
- a recarga mantém a sessão;
- sair da aba para outra página e voltar com "voltar" esquece a sessão.

Não provado:

- o Ctrl+Shift+T de verdade e a restauração depois de travar o navegador. O Playwright não
  reabre aba fechada. Com o navegador travado, o `pagehide` não roda e a sessão pode voltar,
  mas o limite de 8 horas do servidor (`shared_device_sessions`) continua valendo. Esse risco
  já foi aceito.
- o app inteiro no Chromium. A F90 diz que provou; eu não refiz.

**Nota**: no computador do salão, quem sai do painel na mesma aba (um link aberto ali mesmo) e
volta com "voltar" precisa entrar de novo. Falha para o lado seguro, é só incômodo.

**B4: fechado.**

### B7 web: cabeçalhos

Os cabeçalhos estão no `_headers`:

- `Cross-Origin-Opener-Policy: same-origin`;
- `X-Content-Type-Options: nosniff`;
- `Referrer-Policy: strict-origin-when-cross-origin`;
- `Permissions-Policy: camera=(), microphone=(), geolocation=()`;
- HSTS de um ano sem `includeSubDomains`, com o comentário dizendo que ele entra junto com o
  domínio próprio.

A checagem, porém, **ainda não exige** os três cabeçalhos. `tools/quality/check_negocios_csp.sh`
não procura `X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy` nem
`Cross-Origin-Opener-Policy`. Prova: um `_headers` sem a linha `nosniff` passa com "Cabeçalhos
do Negócios em ordem". Os testes da checagem (`check_negocios_csp_test.sh`) e a checagem do
arquivo do repositório passam.

**B7 web: os cabeçalhos estão no lugar. A checagem dos três fica pendente**, a não ser que ela
venha no `1b10a49a`, que não revisei. Isso é só proteção contra regressão, não deixa nada
aberto hoje.

### Veredito

- **B4: pode enviar.**
- **B7 web: pode enviar.** Os cabeçalhos valem. Fica a pendência baixa de a checagem exigir
  `X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy` e, de preferência, a COOP.

---

## Reconferência das notas R-N2 a R-N5 (F97, 08/12/2026)

**Alvo**: os 7 commits de `origin/fix/f97-db-functions-follow-ups` sobre
`origin/integ/010-db-ready`, de `19da8e2e` a `0b7924a0`. São as migrations `20261205122000` a
`20261205122300`, a function `second-step`, o cenário de disputa 35 e o app da cliente
(`get_merge_request`). Foram lidos e rodados num `git worktree`, contra a pilha local. Só
leitura, nada na nuvem.

### O que rodou

| Verificação | Resultado |
|---|---|
| `db reset` (até `20261205122300`) | ok |
| `test db` | 98 arquivos, **3489 testes, PASS** |
| `db lint --schema public,private --fail-on error` | sem erro |
| Disputa inteira | 180 checagens, 0 falhas, um vencedor em cada cenário |
| Cenário 35 (dez códigos errados ao mesmo tempo) | 5 permitidos, 5 recusados, contagem parada em 5, trava de 15 minutos |
| Cenário 33 (aceite do convite) | verde |
| `deno fmt --check`, `deno lint`, `deno check --frozen` | ok |
| `deno test --frozen --allow-env` | **206 passed, 0 failed** |

Os testes do app da cliente desta frente não rodaram aqui; ficam com o CI.

### Nota por nota

| Nota | Situação | Prova |
|---|---|---|
| **R-N2** (`UPDATE` direto do cadastro) | **fechada** | `20261205122100` revoga `slug`, `name` e `timezone` de `establishments` e as quatro colunas de `establishments_private`. Ataques T1: a dona recebe `permission denied` em `slug`, `name`, `timezone`, `latitude` e `listed` e nas colunas de contato e documento. `description`, que é da identidade (spec 009), continua gravável, como deve. |
| **R-N3** (latitude e longitude no cadastro) | **fechada** | `save_establishment_registration` recusa as duas chaves com `invalid_request` (T2). Salvar o nome continua passando. |
| **R-N4** (marca gravada no `/recover`) | **fechada** | No `/recover`, a function não chama mais `recordSession`, e o reset apaga as marcas antigas. A marca nasce só no `/verify` que deu certo, depois de `clearAttempts`. |
| **R-N5** (disputa entre `/verify` em paralelo) | **fechada** | `claim_second_step_attempt` conta a tentativa antes de conferir o código, numa só instrução e com `for update`. `release_second_step_attempt` só devolve a tentativa quando o Auth não chegou a conferir o código (falha no `challenge` ou erro diferente de `mfa_verification_failed`). As duas são `SECURITY DEFINER`, com `search_path = ''`, as `private.*` fechadas para todos e as `public.*` só para `service_role`. Ataque T3: `anon` e `authenticated` recebem `permission denied`. O cenário 35 está acima. |
| `20261205122000` (`get_merge_request`) | **ok** | Acrescenta só dados públicos do salão: endereço (nulo para quem atende em casa), iniciais e cor. A função e o GRANT não mudam. T4: `anon` recebe `permission denied`, e outra conta com id aleatório recebe `not_found`. |

### Notas novas (sem correção pedida)

- **R-N6.** Algumas colunas do endereço e do contato público continuam abertas à escrita
  direta pela dona: `street`, `street_number`, `district`, `city`, `state`, `postal_code`,
  `address_complement`, `kind` e `whatsapp_e164`. Isso passa ao largo do registro
  `establishment.registration_updated`. A validação (`establishments_validate`) e o histórico do
  gatilho continuam valendo, e nada disso é segredo. Fica baixo, para quando a tela "Dados do
  salão" for a única via.
- **R-N7.** O `release_second_step_attempt` depende de o Auth responder
  `mfa_verification_failed` para todo código errado. Se uma versão nova do Auth mudar esse
  código, o código errado passaria a ser devolvido, e a trava deixaria de contar. Os testes da
  function prendem o nome do erro, mas só com o Auth falso. Vale um teste de ponta a ponta na
  bancada, ou trocar a lógica para "devolve só nos erros conhecidos de antes da conferência".

### Veredito

**Os 7 commits da F97 podem enviar**, junto com o banco da 010 ou logo depois.

---

## Reconferência da `20261205122400` (F99, 08/12/2026)

**Alvo**: `origin/fix/f99-010-close`, commits `e785ddcc` (a migration `20261205122400` e o
pgTAP 182) e `a1b6c71c` (a resposta `list_team_access.awaiting.json`). O ramo foi lido e rodado
num `git worktree`, contra a pilha local, com todas as migrations até `20261205122300`. Só
leitura.

**O que muda**:

- `list_team_access` passa a trazer, dentro de `invitation`, `acceptor_name` e
  `acceptor_email` (o e-mail inteiro);
- isso vem da função nova `private.invitation_acceptor`, que só responde quando o convite está
  `awaiting_confirmation` e tem `accepted_by`;
- o resto de `list_team_access` é igual à versão da M5.

| Verificação | Resultado |
|---|---|
| `db reset` (até `20261205122400`) | ok |
| `test db` | 98 arquivos, **3496 testes, PASS** |
| `db lint --schema public,private --fail-on error` | sem erro |
| Catálogo | as duas funções são `SECURITY DEFINER`, com `search_path=""`. `invitation_acceptor` não tem `EXECUTE` para nenhum papel da API; `list_team_access` só para `authenticated`, como antes. |
| Dona do Lírio, com um convite por link aguardando e outro pendente | o aguardando traz o nome e o e-mail de quem aceitou; o pendente e as linhas sem convite não trazem nada |
| Gerência e profissional | `forbidden` |
| Dona de outro salão e a própria conta que aceitou | `not_found` |
| `anon` | `permission denied` |
| Dona com a sessão encerrada; dona sem o segundo passo (chave ligada) | `session_ended`; `second_step_required` |
| `private.invitation_acceptor` chamada pela dona | `permission denied` |
| E-mail em claro no `audit_log` | 0 linhas (a função só lê) |

O e-mail inteiro de quem aceitou aparece só para a dona do salão, só enquanto o convite espera
a confirmação dela, e só para reconhecer a pessoa (US-103, cenário 5). Isso é do contrato. A
resposta de exemplo traz só uma conta de teste da pilha local (`@horelia.test`).

**Veredito: a `20261205122400` pode enviar**, junto com o banco da 010.

---

## Reconferência das notas R-N6 e R-N7 (F102, 15/12/2026)

**Alvo**: `origin/fix/f102-010-review-notes`, sobre `integ/main-F`:

- `10f867d2`: a migration `20261205122500` e os pgTAP 030, 050, 060 e 183;
- `964fdff3`: a `second-step` com a lista fechada `BEFORE_THE_CHECK`.

Para a pilha subir, apliquei `8a886133` (`fix/seed-closed-days`) só no `git worktree` local, sem
push. Sem ele, o seed quebra com `agenda_conflict`. Só leitura, nada na nuvem. O Docker do
container tinha sido refeito: o `containerd` precisou subir à parte, e as imagens vieram de novo
do `mirror.gcr.io` (o `pg_prove` também).

### O que rodou

| Verificação | Resultado |
|---|---|
| `db reset` (até `20261205122500`, com o seed corrigido) | ok |
| `test db` | 98 arquivos, **3500 testes, PASS** |
| `db lint --schema public,private --fail-on error` | sem erro |
| Disputa inteira | 180 checagens, 0 falhas, um vencedor em cada cenário; o cenário 35 com as 4 checagens verdes |
| `deno fmt --check`, `deno lint`, `deno check --frozen` | ok |
| `deno test --frozen --allow-env` | **211 passed, 0 failed** |

### R-N6: fechada

A `20261205122500` só faz `revoke update` de nove colunas de `public.establishments` para
`authenticated`: `street`, `street_number`, `district`, `city`, `state`, `postal_code`,
`address_complement`, `kind` e `whatsapp_e164`. Não cria tabela nem função, então as regras de
RLS, `search_path` e GRANT de função não se aplicam. A revogação está numa migration própria.

Ataques V1, como a dona do Jasmim pela Data API:

- as nove colunas dão `permission denied`;
- as colunas da identidade (spec 009) continuam graváveis: `tagline`, `initials`,
  `description`, `instagram_handle`, `amenities`, `payment_methods` e `goes_to_client`. O
  `accent_color` passa da permissão e para na regra de contraste (`invalid_accent_color`);
- o GRANT de `UPDATE` que sobra é exatamente esse: `accent_color`, `amenities`, `description`,
  `goes_to_client`, `initials`, `instagram_handle`, `payment_methods` e `tagline`.

**Nenhum caminho legítimo deixou de gravar.**

- O único `update` direto em `establishments` nos apps é o do Negócios
  (`salon_identity_service.dart`). O `IdentityMapper.draft` manda só as colunas da identidade
  acima.
- O endereço, o tipo e o WhatsApp entram por `save_establishment_registration`, que é
  `SECURITY DEFINER`. Ataque V2: a dona salva `street`, `kind` e `whatsapp_e164` pela função e
  passa.
- A importação do admin e o seed não usam o papel `authenticated`.

### R-N7: fechada

O que a `second-step` faz agora:

- **Antes de chamar o Auth**, a tentativa é contada.
- **Falha no `challenge`**, qualquer que seja: a tentativa é devolvida. O `challenge` não
  confere código.
- **Falha no `verify`**: a tentativa só é devolvida se o `error_code` estiver em
  `BEFORE_THE_CHECK`. A lista é `bad_json`, `validation_failed`, `no_authorization`, `bad_jwt`,
  `session_not_found`, `mfa_factor_not_found`, `mfa_challenge_expired`,
  `mfa_ip_address_mismatch`, `mfa_totp_verify_not_enabled` e `over_request_rate_limit`.
- **Qualquer outra resposta conta**: `mfa_verification_failed`, um código novo ou renomeado,
  4xx sem nome, 5xx e falha de rede. Sem a trava, a 5xx e a rede respondem 503; o resto, como
  código errado. O Sentry recebe só o código interno.

**A lista não deixa devolver uma tentativa depois da conferência.**

- Todos os erros da lista são de etapas que o Auth roda antes de comparar o TOTP: o corpo do
  pedido, o token e a sessão, o fator, o prazo do desafio, o IP do desafio, a chave do TOTP e o
  limite por IP.
- Depois da comparação, o Auth só responde `mfa_verification_failed` (código errado), sucesso
  ou erro interno. Os dois que não são sucesso agora contam.
- Quem ataca também não escolhe o erro do `verify`: o `challenge` e o `verify` saem da própria
  function, com o mesmo IP, um logo depois do outro. Então ninguém força `challenge_expired` nem
  `ip_address_mismatch`.

A ordem das etapas do Auth foi conferida pela leitura do comportamento do GoTrue, **não** pelo
código-fonte da `v2.198.0`, que não estava disponível aqui. Se uma versão nova do Auth passar a
responder um desses erros depois da comparação, o teste "a known pre-check refusal gives the try
back" não pega isso, porque usa o Auth falso. Vale lembrar dessa lista a cada troca de versão do
Auth.

Nos testes da function, cinco respostas desconhecidas seguidas travam como cinco códigos
errados.

### Veredito

**Os dois commits da F102 podem enviar.** O `8a886133` (seed) não faz parte desta revisão: ele
só tira as marcações do seed dos dias fechados e das folgas, e precisa estar na `main` antes do
próximo `db reset` no CI.
