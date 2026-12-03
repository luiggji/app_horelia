# Research: primeiros passos, acesso da equipe e publicação

Decisões técnicas do plano, cada uma com o porquê e o que foi descartado. As regras de produto
estão na spec; as escolhas que ainda são do dono estão em
[checklists/escolhas-do-plano.md](checklists/escolhas-do-plano.md).

O que existe hoje, levantado no código em 02/12/2026, está resumido em cada decisão. O ponto de
partida mais importante: o banco já tem convites (e-mail e link, com cadastro de profissional),
papéis, a lista do que falta, o envio para análise e os números do mês; o Negócios usa só
`list_my_establishments` e `accept_invitation`. Não há convite de dona, nem e-mail de convite,
nem segundo fator, nem CAPTCHA, nem publicação (o job `negocios-web` da T132 da spec 005 não
existe no `main.yml`).

## Varredura de ambiguidades (`/speckit-clarify`, sem perguntas)

O `/speckit-clarify` rodou sem ninguém para responder. As 8 escolhas do dono já fecham as
lacunas de produto da spec. A varredura por categoria achou o seguinte, e cada ponto virou
decisão deste research (técnica) ou escolha do plano (produto):

| Categoria | Achado | Onde ficou |
|---|---|---|
| Escopo e comportamento | o ponto no mapa (US-108) depende das chaves do Google Maps, que ainda não existem | escolha P1 |
| Escopo e comportamento | "computador do salão" com a sessão presa a uma aba ou ao navegador inteiro | escolha P2 |
| Dados | o motivo da devolução só existe no `audit_log` | R6 (lido do histórico, sem coluna nova) |
| Dados | o teste "começa na aprovação": uma segunda aprovação, depois de suspensão, não reinicia | R12 |
| Interação | o que "sugere criar de novo" significa depois de usar um código de recuperação | R3 (o fator antigo é apagado; dona e gerência criam outro na hora, a profissional escolhe) |
| Não funcionais | as 5 tentativas e os 15 minutos não são do Supabase | R4 |
| Integração | CAPTCHA é do projeto inteiro do Supabase | R7 |
| Integração | avisos no navegador e o Firebase da spec 006 | R9 |
| Bordas | convite de dona para um rascunho sem dona; rascunho criado pela importação | R1 |
| Terminologia | "Sair de todos os lugares" e o token que ainda vale 1 hora | R5 |

Nada ficou como NEEDS CLARIFICATION.

## R1. Convite de dona: o rascunho nasce sem dona e o convite sai do admin

- **Decision**: `admin_create_establishment_draft(nome, tipo, e-mail)` cria o rascunho sem
  vínculo e o convite `owner` com `issued_by_platform = true`; o `check` `role <> 'owner'`
  passa a aceitar o papel só nesse caso. `admin_import_catalog` passa a aceitar um e-mail sem
  conta: cria o salão sem dona e chama `admin_invite_owner`. O aceite cria o vínculo `owner`.
- **Rationale**: escolha 1 (A). Hoje a importação exige uma conta confirmada
  (`owner_account_not_found`), o que obriga a dona a criar conta de cliente antes, e o
  `create_invitation` proíbe o papel de dona de propósito (a sócia nasce de troca de papel).
  Reaproveitar a tabela, os estados, o aceite por e-mail e o histórico é o menor passo.
- **Alternatives considered**: tabela própria de convite de dona (duplica estados e testes);
  criar a conta da dona pelo Auth admin e ligar direto (cria conta sem o aceite dela, contra a
  LGPD e os termos); deixar a dona criar o salão (`create_establishment`), que é a escolha 1 B.

## R2. E-mail do convite pela fila que já existe

- **Decision**: o convite por e-mail põe um aviso `invitation_sent` na fila da spec 005, com a
  audiência nova `invitee` (o endereço é o e-mail do convite, lido na hora do envio); a
  `dispatch-notifications` ganha o molde. O e-mail leva o nome do salão, quem convidou, o papel
  em palavras simples, a validade no fuso do salão e o botão para `NEGOCIOS_WEB_URL/#/invite/<id>`.
  O convite por link continua sem e-mail. Mandar de novo cria um convite novo (spec, Edge
  Cases), com o antigo cancelado e apontando para o novo.
- **Rationale**: a fila já tem limite diário, repetição, chave de deduplicação e o Resend
  (constitution IX). O e-mail apagado pela retenção (escolha 6) não quebra a fila porque o
  endereço é lido na entrega; se sumiu, a entrega termina `skipped`.
- **Sem o domínio do Resend**: o Resend só entrega para o e-mail do dono. A entrega para outro
  endereço volta com erro e termina `failed`; o Negócios mostra, no convite, "E-mail não
  enviado. Copie o link e mande pelo WhatsApp." e o "Copiar link" está sempre à mão. Nada no
  código muda quando o domínio entra.
- **Alternatives considered**: e-mail pelo Auth (`inviteUserByEmail`) cria a conta antes do
  aceite e usa o molde do Auth; function própria de convite (outro caminho de e-mail para
  manter).

## R3. Segundo fator: o TOTP do Supabase, com códigos de recuperação próprios

- **Decision**: o fator é o TOTP do Supabase Auth (`[auth.mfa.totp] enroll_enabled` e
  `verify_enabled` ligados). Criar: `mfa.enroll(totp)` devolve o QR (SVG) e a chave para digitar;
  `challenge` e `verify` levam a sessão a `aal2`. O banco confere `aal2` e a idade do `totp` no
  `amr` (30 dias) em `private.second_step_ok()`. Os 10 códigos de recuperação são do banco
  (`private.second_factor_recovery_codes`, `crypt` com `bf`), mostrados uma vez. Usar um código
  é "recomeçar o meu segundo fator": a function `second-step` confere o código, marca como usado
  e apaga os fatores da pessoa pelo Auth admin. Dona e gerência caem na tela de criar de novo
  (obrigatório); a profissional volta à agenda e vê a sugestão (spec, US-104 cenário 4).
- **Rationale**: o Supabase não tem códigos de recuperação. O `aal2` no token é o que o banco
  consegue conferir em cada chamada, sem tabela de sessão (FR-023). "Navegador novo" é sessão
  nova, que nasce `aal1`; "a cada 30 dias" sai do carimbo do `totp` no `amr`, renovado a cada
  `verify` na mesma sessão.
- **O QR**: o SVG vem pronto do Supabase, como endereço `data:image/svg+xml`. O Negócios (só
  web) mostra num `<img>` por `HtmlElementView`, o que pede `img-src data:` na CSP (imagem não
  roda código; motivo registrado no ADR-0031), e sempre oferece também a chave para digitar.
  Nenhum pacote novo (o workspace não tem `flutter_svg`, e um gerador de QR em Dart seria
  dependência a mais só para isso).
- **Alternatives considered**: TOTP próprio no banco (segredo a cifrar, relógio, janela, tudo a
  manter); dois fatores TOTP como "recuperação" (a pessoa perde os dois com o celular); código
  por e-mail como segundo fator (é o mesmo canal do primeiro, não protege a conta de e-mail
  invadida); WebAuthn (chaves de acesso) ainda não está no Supabase Auth para o segundo fator.

## R4. Cinco erros, quinze minutos

- **Decision**: o Negócios confere o código do app pela function `second-step`
  (`POST /verify`), que lê e grava `private.second_factor_attempts`: com 5 erros seguidos,
  recusa `second_step_locked` com o fim da trava, sem chamar o Auth; com acerto, zera. A function
  chama o `verify` do Auth com o token da própria pessoa (não com a chave de serviço), e o token
  `aal2` volta para o app. Os códigos de recuperação passam pela mesma contagem.
- **Rationale**: a trava por pessoa (FR-025) não existe no Supabase; o gancho de verificação de
  MFA do Auth existe só nos planos Team e Enterprise. Quem chamasse o Auth direto, sem a
  function, ainda esbarra no limite de verificações por IP do Auth (`token_verifications`,
  conferido no painel), e precisa já ter o código do e-mail. Esse resto fica registrado como
  risco aceito no ADR do segundo fator.
- **Alternatives considered**: contar no app (qualquer um contorna); gancho de MFA do Auth
  (plano pago); travar a conta inteira (pior para a dona que errou e não protege mais).

## R5. A porta do salão: sessão viva, computador do salão e "Sair de todos os lugares"

- **Decision**: `private.require_salon_member` (por onde passam todas as funções do salão) e
  `private.establishment_ids_for` e `has_role` (por onde passam as políticas) passam a conferir,
  nesta ordem: a sessão do token ainda existe em `auth.sessions`; se for de computador do salão,
  não passou de 8 horas; o painel não é mais velho que o `min_build`; e o segundo passo, para
  dona e gerência. "Sair de todos os lugares" é `signOut(scope: global)`, que apaga as linhas de
  `auth.sessions`; a próxima chamada de qualquer sessão no Negócios é recusada
  (`session_ended`), sem esperar o token de 1 hora vencer.
- **Computador do salão**: o tempo de sessão do Supabase (`timebox`, `inactivity_timeout`) é
  recurso pago e vale para o projeto inteiro. As 8 horas ficam em
  `private.shared_device_sessions`, gravadas por `mark_shared_device_session()` logo depois da
  entrada. "Fechar o navegador encerra": nesse modo o Negócios guarda a sessão no
  `sessionStorage` em vez do `localStorage` (um `SessionStorage` a mais no `horelia_data`, com o
  mesmo `dart:js_interop` do ADR-0031); ao sair, limpa os dois, o cache de imagens e as
  preferências da agenda. Consequência: no computador do salão, outra aba pede a entrada de novo
  (escolha P2).
- **App da cliente**: "Sair de todos os lugares" encerra as sessões dele também (o `refresh`
  falha), mas as leituras da cliente não passam pela porta do salão: lá a sessão antiga dura no
  máximo o token de 1 hora. Fica registrado como diferença com o FR-029 (consulta seguinte no
  Negócios; até 1 hora no app da cliente).
- **Alternatives considered**: tabela de sessões própria com "segundo passo feito" (refaz o que
  o `aal2` já dá); sessão do Supabase com tempo limitado (plano pago, e prenderia o celular da
  dona em 8 horas também); 30 minutos sem uso (escolha 4 B, recusada).

## R6. Primeiros passos e análise: o banco calcula, a tela só mostra

- **Decision**: `get_onboarding_state` agrupa as 11 chaves de `missing_requirements` em quatro
  grupos (dados do salão, catálogo, horário, identidade), calcula os recomendados no banco e lê o
  último motivo de devolução do `audit_log`. A tela recarrega ao voltar de cada tela de cadastro
  (rota de volta) e ao voltar para a aba. Os e-mails de envio (para a Horélia), aprovação e
  devolução (para o e-mail de contato do salão) vão pela fila. O "pular" fica em
  `onboarding_skips`, por dona. O fim da exceção da spec 004 (FR-059 de lá) é feito no banco: a
  importação recusa `p_submit` (migration 2, na única recriação dela) e `admin_set_listed` só aceita moderação com motivo.
- **Rationale**: FR-009 (nunca uma conta feita na tela) e regra 17. Uma coluna de motivo
  duplicaria o histórico, que já guarda o motivo com autor e data.
- **Alternatives considered**: guardar o progresso numa tabela (fica velho quando a spec 009
  muda um serviço); sinal ao vivo na lista (recarregar ao voltar basta, constitution IX).

## R7. CAPTCHA: Turnstile ligado no projeto, nos três clientes de uma vez

- **Decision**: o CAPTCHA é do Supabase Auth (`[auth.captcha] provider = "turnstile"`) e vale
  para o projeto inteiro: ligado, todo pedido de código sem `captchaToken` é recusado, venha do
  Negócios, do app da cliente ou da ferramenta do admin. Por isso:
  1. `horelia_auth` ganha o `captchaToken` em `requestEmailCode` (os três clientes passam por ele
     ou pelo mesmo `signInWithOtp`).
  2. **Negócios (web)**: o widget do Turnstile pelo script de `challenges.cloudflare.com`,
     chamado com `dart:js_interop`, no modo "gerenciado" (invisível quase sempre). A CSP ganha
     `script-src` e `frame-src https://challenges.cloudflare.com`, com o motivo no ADR-0031.
  3. **App da cliente (Android)**: uma página pequena `turnstile.html`, publicada junto do
     Negócios (o Turnstile só roda num endereço que o widget conhece), aberta num `WebView`
     invisível que devolve o token ao app. Pacote novo `webview_flutter` (ADR).
  4. **Ferramenta do admin**: o comando `login` abre a mesma página no navegador do computador,
     que mostra o token para copiar e colar no terminal (o token vale 5 minutos e uma vez).
  5. A chave do site (pública) vai no `config/<flavor>.json` (`TURNSTILE_SITE_KEY`); **vazia
     desliga** o widget, como o Sentry e o Firebase. A chave secreta vai só no painel do
     Supabase.
  6. **A ordem de ligar**: os três clientes saem com o widget primeiro (com a chave vazia, nada
     muda); o dono põe as chaves; o app da cliente com o widget chega a quem testa; e só então o
     dono liga o CAPTCHA no painel. Ligar antes deixa sem entrar quem estiver com o app antigo.
- **Testável agora**: o Turnstile tem chaves de teste públicas (uma que sempre passa e uma que
  sempre falha). A pilha local liga o CAPTCHA com a chave de teste em `config.toml`, e os testes
  provam o pedido recusado sem token (SC-010) e aceito com ele. A fase 0 confere quais chamadas
  do Auth o CAPTCHA cobre (o pedido de código, sim; a conferência do código, a conferir).
- **Na pilha local, o CAPTCHA nasce desligado**: o bloco `[auth.captcha]` entra no `config.toml`
  com a chave de teste e `enabled = false`, e só é ligado (tarefa T112) depois de o Negócios, o
  app da cliente e a ferramenta mandarem o token; ligado antes, os testes de ponta a ponta e a
  ferramenta deixariam de entrar na pilha local.
- **Alternatives considered**: CAPTCHA numa function própria antes do pedido de código (o
  `/auth/v1/otp` continuaria aberto a quem chamasse direto); hCaptcha (mesma integração, mas o
  Cloudflare já é a conta do Negócios); só o limite por IP do Auth (não pede nada à pessoa, mas
  não separa robô de gente, e a spec pede a verificação).

## R8. Novo agendamento e cancelamento no navegador: quem recebe, decidido na hora do envio

- **Decision**: os avisos do salão que a spec 005 já põe na fila
  (`establishment_new_appointment`, `establishment_appointment_cancelled`) ganham o canal
  `web_push`. Na entrega, `private.web_push_targets` escolhe as inscrições pelo papel de agora
  (escolha 7): dona e gerência, todas; profissional, só os horários do cadastro dela; fora quem
  fez a ação; fora o salão encerrado. A inscrição é da pessoa (sem `establishment_id`), então
  perder o acesso tira a pessoa da lista sem apagar nada; sair da conta e excluir a conta apagam
  a inscrição.
- **Rationale**: FR-043, FR-046 e FR-054. Escolher na entrega evita uma tabela de inscrição por
  salão que precisaria seguir cada mudança de papel.
- **Alternatives considered**: inscrição por salão (mais estados, mais testes); aviso só na
  página aberta (é o que a agenda ao vivo já faz).

## R9. Avisos no navegador pelo Web Push padrão, sem o Firebase

- **Decision**: o Negócios usa o Web Push do próprio navegador (Push API, chave VAPID), com um
  service worker pequeno e próprio (`web/push-sw.js`): recebe a mensagem, monta o texto a partir
  dos dados curtos, mostra a notificação com `tag = appointment_id` (o cancelamento toma o lugar
  do aviso do mesmo horário) e, no toque, abre ou foca o painel em
  `/#/e/<salão>/appointments/<horário>`. A inscrição é feita pelo `dart:js_interop`. A
  `dispatch-notifications` envia com o protocolo padrão: JWT ES256 da VAPID e a cifra
  `aes128gcm` (RFC 8291), tudo com a WebCrypto do Deno, num `_shared/web_push.ts` provado com os
  vetores de teste da RFC. Nenhum pacote no app, nenhum na function.
- **Rationale**: o mesmo caminho serve ao Chrome e ao Edge (que entregam pelo serviço deles) e
  ao iPhone com o painel na tela de início (iOS 16.4 ou mais novo, pelo serviço da Apple),
  exatamente o que o FR-045 diz. O Firebase na web pediria o SDK dele no service worker (de
  `gstatic.com`, fora da CSP) e a conta do Firebase da spec 006, que ainda espera o dono. Com a
  VAPID, a única chave é um par que o dono gera com um comando (`deno run` de um script do
  repositório, sem rede) e guarda nos segredos das functions (`WEB_PUSH_VAPID_PRIVATE_KEY`); a
  parte pública vai no `config` (`WEB_PUSH_VAPID_PUBLIC_KEY`, vazia desliga). Isso muda o item 7
  de "O que o dono configura" da spec: a chave não é do projeto do Firebase.
- **Página aberta**: com a agenda aberta e visível, o service worker não mostra a notificação
  (pergunta às janelas abertas se alguma está visível), e a agenda atualiza ao vivo como hoje
  (US-107, cenário 8). Na regra do iPhone, que exige mostrar toda mensagem recebida, o service
  worker mostra mesmo assim, uma vez.
- **O canal nasce desligado** (`web_push` em `private.notification_channels`) e o dono liga
  depois da chave e da primeira prova num celular.
- **Alternatives considered**: Firebase Cloud Messaging na web (SDK de fora, conta pendente);
  biblioteca de Web Push para Deno (dependência para ~150 linhas que a WebCrypto já faz);
  aviso sem conteúdo com o service worker buscando os dados (o service worker não tem a sessão,
  que fica na página).

## R10. Versão nova com a página aberta

- **Decision**: o build leva o número da versão (`--dart-define=NEGOCIOS_BUILD=<número do
  run do CI>`); o Flutter já publica `version.json`. O `_headers` põe `Cache-Control: no-cache`
  em `index.html`, `version.json`, `flutter_bootstrap.js`, `main.dart.js` e `push-sw.js`. O
  Negócios confere o `version.json` na conferência de 5 minutos e ao voltar para a aba (a mesma
  que a agenda já faz, levada para o topo do app, `AccessWatch`). Versão nova: a faixa
  "Nova versão do Horélia Negócios · Atualizar"; o recarregamento só acontece com o toque e
  nunca com uma ação travada (regra 13) ou um formulário com texto (o app sabe pelo
  `UnsavedChangesGuard` da 009, em que cada formulário se registra; um guarda só nas três specs).
- **Versão que não funciona mais**: o Negócios manda o cabeçalho `x-horelia-build` em toda
  chamada; quando uma migration muda o formato, ela sobe `private.app_compatibility.min_build`.
  A porta do salão recusa `client_outdated`; o app guarda o rascunho do formulário no
  `sessionStorage` (chave por rota), mostra "Atualizando o Horélia Negócios para continuar" e
  recarrega; a tela volta com o rascunho e apaga a cópia. Ao sair da conta, os rascunhos somem.
- **Rationale**: escolha 8 (A) e SC-009. O service worker do Flutter não guarda mais o app (o
  arquivo atual só se limpa), então "versão nova" é só recarregar.
- **Alternatives considered**: o service worker com estratégia de atualização (mais um cache a
  depurar); avisar pelo Realtime (mais um canal, sem ganho sobre 5 minutos e a volta para a aba).

## R11. Instalar na tela inicial e sem internet

- **Decision**: o `manifest.json` já serve (nome, ícones, `standalone`); ganha `id` e
  `start_url: "/#/establishments"` (a última tela vem da sessão). No Chrome e no Edge, o
  Negócios guarda o evento `beforeinstallprompt` (`dart:js_interop`) e mostra a sugestão uma vez,
  com "Agora não" (lembrado no `localStorage`, que não é dado do salão). No iPhone (Safari, sem
  o evento), o passo a passo de "Compartilhar" e "Adicionar à Tela de Início". O `push-sw.js`
  também guarda só uma página `offline.html` (marca, "Você está sem internet", "Tentar de
  novo") e a devolve quando a navegação falha; nada da agenda é guardado (FR-041).
- **Alternatives considered**: guardar o app inteiro para abrir sem internet (fora do escopo e
  contra o FR-041); deixar o erro do navegador (FR-041 pede o aviso da Horélia).

## R12. Teste de 30 dias

- **Decision**: colunas `trial_starts_on`, `trial_ends_on` e `activated_at` em
  `subscriptions`. A primeira aprovação grava o início (o dia da aprovação no fuso do salão) e o
  fim (início + 30); uma aprovação depois de suspensão não reinicia. `admin_activate_plan` marca
  o plano como ativado (deixa de ser teste); `admin_extend_trial` estende com motivo. Uma tarefa
  diária põe `trial_ending` (7 dias antes) e `trial_ended` na fila, para a caixa da Horélia; a
  dona vê o aviso no Negócios. Nada trava (escolha 5).
- **Alternatives considered**: tabela de assinaturas com histórico (a Stripe virá depois, com o
  modelo dela, ADR-0009); calcular o teste pela data da aprovação no histórico (a extensão
  ficaria fora).

## R13. Termos do estabelecimento

- **Decision**: `private.legal_document_versions` ganha o tipo `establishment_terms` e o
  `change_summary`. O aceite da dona fica em `establishment_terms_acceptances` (por salão, por
  versão, com a versão da privacidade); a equipe aceita os termos da conta pelo
  `accept_legal_terms` da spec 003, que já existe. **Sem versão publicada, nada é pedido**: o
  texto é do advogado, e a publicação da versão (`admin_publish_legal_version`) é o último passo.
  As páginas ficam em `ESTABLISHMENT_TERMS_URL` (config), ao lado de `TERMS_URL` e `PRIVACY_URL`.
- **Alternatives considered**: guardar no `profiles` como os termos da conta (o aceite é por
  salão: a mesma pessoa pode ser dona de dois).

## R14. Ferramenta do admin

- **Decision**: o `tools/catalog_import` ganha o segundo passo (`mfa enroll` mostra a chave e o
  endereço `otpauth://` para o app autenticador; o `login` pede o código do app depois do código
  do e-mail), o token do Turnstile colado (R7) e os comandos `salon create`, `salon invite-owner`,
  `salon set-location`, `trial extend`, `plan activate`, `mfa reset` e `terms publish`. O
  `import --submit` sai. O admin é o primeiro a ter segundo fator (último passo antes de ligar
  `admin_second_step`).
- **Alternatives considered**: painel web do admin (fora do escopo da spec).

## R15. Publicação

- **Decision**: o job `negocios-web` do ADR-0031 (T132 da spec 005, ainda não escrito) entra
  nesta spec: `flutter build web --no-web-resources-cdn -t lib/main_stg.dart`, o `_headers`
  montado com o projeto e o Sentry, `wrangler pages deploy` com a versão fixada. **Sem o token
  do Cloudflare o job é pulado com aviso** (`if: vars.CLOUDFLARE_ACCOUNT_ID != ''`), e o resto do
  `main.yml` segue. O endereço provisório é o `*.pages.dev`; com o domínio, o projeto do
  Cloudflare ganha o domínio e um `_redirects` do provisório para o novo (FR-038), mantendo o
  caminho e o `#`. `NEGOCIOS_WEB_URL` (segredo das functions) muda junto, e os e-mails passam a
  usar o novo. Um teste do CI confere que o `_headers` do build tem a CSP esperada.
- **Alternatives considered**: publicar à mão (contra o ADR-0031).

## Dependências novas e ADRs

| Onde | Pacote | Por quê | ADR |
|---|---|---|---|
| `apps/cliente` | `webview_flutter` (oficial do time do Flutter; a versão estável publicada há pelo menos 14 dias na data da tarefa, conferida contra o Flutter 3.47.9 e fixada no `pubspec.lock`) | Turnstile no Android (R7) | ADR-0039 |

Nada novo no Negócios (o `dart:js_interop` é do SDK; o QR é o SVG do Supabase num `<img>`), nas
functions (WebCrypto) nem na ferramenta.

ADRs que o plano pede (os números seguem a 0035; o orquestrador confirma, porque as specs 008 e
009 planejam ao mesmo tempo):

- **ADR-0038 Segundo fator e sessão do painel**: TOTP do Supabase, `aal2` no banco, códigos de
  recuperação próprios, a trava pela function, o computador do salão no `sessionStorage` com 8
  horas no banco, "Sair de todos os lugares" pela sessão viva; riscos aceitos (o limite por IP
  para quem chamar o Auth direto; até 1 hora no app da cliente).
- **ADR-0039 Verificação de entrada com o Turnstile**: CAPTCHA do projeto, os três clientes, a
  ordem de ligar, `webview_flutter`, a página `turnstile.html`.
- **ADR-0040 Avisos no navegador e versão nova do Negócios**: Web Push padrão com VAPID sem
  Firebase, o `push-sw.js`, a página sem internet, o `version.json` e o `min_build`.
- **ADR-0031 atualizado**: acréscimos da CSP (Turnstile, Google Maps quando ligado) e o
  `Cache-Control` dos arquivos de versão.

## Casos de borda de fluxo (WORKFLOW 4.5) por ação

| Ação | Voltar e toque duplo | Falha | Por link |
|---|---|---|---|
| aceitar convite | trava; o banco recusa o segundo aceite (`invitation_not_pending`) e a tela leva ao salão se já é da equipe | fica na tela com "Tentar de novo" | NGW-30 com os 6 estados; sem sessão, entrada com o e-mail e volta sem telas de entrada na pilha |
| convidar, mandar de novo | trava; o segundo convite para o mesmo e-mail com um pendente é recusado `already_invited` (código novo) | e-mail e papel ficam | n/a |
| trocar papel no convite | trocar de profissional para gerência limpa o cadastro escolhido | n/a | n/a |
| tirar e devolver acesso, mudar papel | trava, diálogo de confirmação | motivo fica | `/e/<id>/team` de quem não é dona: "só da dona" |
| enviar para análise | trava; o segundo envio recusa `invalid_status_transition`, a tela recarrega o estado | a lista mostra o que o banco disse | `/e/<id>/start` de outro papel: mensagem do FR-013 |
| criar o segundo fator, digitar o código | trava; o código errado limpa só o código | "Código não confere"; trava de 15 min com a hora | `/second-step` sem sessão: entrada |
| aceitar os termos | trava; `terms_version_outdated` recarrega a versão | fica | n/a |
| salvar dados do salão | trava; `p_request_id` | o que foi digitado fica; o campo recusado em destaque | `/e/<id>/registration` da profissional: "só da dona" |
| aviso no navegador | n/a | n/a | horário de outro salão ou inexistente: "não encontrado"; horário que mudou: a situação de agora |
| resumo | trocar o mês recarrega os números | "Tentar de novo" | mês inválido no link: o mês atual no fuso do salão |
