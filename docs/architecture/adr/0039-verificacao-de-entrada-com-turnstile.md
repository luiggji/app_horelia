# ADR-0039: Verificação de entrada com o Turnstile

- Status: aceito
- Data: 07/12/2026
- Origem: plano da spec 010 (Horélia Negócios: acesso, primeiros passos e publicação),
  aprovado pelo dono em 03/12/2026; research R7; prova curta T006, itens (b) e (d)
- Completa: ADR-0011 (login por código de e-mail) e a spec 003 ("sem CAPTCHA no beta")
- Pacote novo, no app da cliente: `webview_flutter` **4.14.1** (regra das versões do
  ADR-0035; tabela abaixo). Entra com a tarefa T060 da spec 010, não com este ADR

## Contexto

O pedido do código por e-mail é a porta de entrada dos três clientes da Horélia: o Negócios
na web, o app da cliente e a ferramenta do admin. Aberto a robôs, ele gasta a cota diária de
e-mails do Resend (ADR-0011) e serve para mandar e-mail a quem não pediu. A spec 010
(FR-030, SC-010) pede uma verificação que quase nunca pergunte nada à pessoa.

O Supabase Auth tem CAPTCHA embutido (`[auth.captcha]`, hCaptcha ou Turnstile), mas ligado
ele vale para o projeto inteiro: todo pedido coberto sem token é recusado, venha de onde vier.

## Decisão

**Turnstile do Cloudflare, pelo CAPTCHA do Supabase Auth** (`provider = "turnstile"`). O
Cloudflare já é a conta do Negócios (ADR-0031), e o modo "gerenciado" quase nunca mostra
desafio.

- `horelia_auth` ganha o `captchaToken` no pedido de código; os três clientes passam por ele
  (ou pelo mesmo `signInWithOtp`).
- **Negócios (web):** o script de `challenges.cloudflare.com` pelo `dart:js_interop`. A CSP
  ganha `script-src` e `frame-src https://challenges.cloudflare.com` (ADR-0031).
- **App da cliente (Android):** a página `turnstile.html`, publicada junto do Negócios (o
  widget só roda num domínio que a chave do site conhece), aberta num `WebView` invisível que
  devolve o token pelo canal `TurnstileBridge`. Pacote `webview_flutter`.
- **Ferramenta do admin:** o `login` abre a mesma página no navegador do computador, que
  mostra o token para copiar no terminal (vale 5 minutos e uma vez).
- A chave do site (pública) vai no `config/<flavor>.json` (`TURNSTILE_SITE_KEY`); **vazia
  desliga** o widget. A página vai em `TURNSTILE_PAGE_URL`, que só existe depois da
  publicação no Cloudflare. A chave secreta fica só no painel do Supabase.
- **Ordem de ligar:** os três clientes saem com o widget (chave vazia, nada muda); o dono põe
  as chaves; o app da cliente com o widget chega a quem testa; só então o dono liga o CAPTCHA
  no painel. Ligar antes deixa sem entrar quem estiver com o app antigo.
- Na pilha local, `[auth.captcha]` entra com a chave secreta de teste do Turnstile e
  `enabled = false`. Só o E75 roda com ele ligado (T112, 15/12/2026): o `tools/e2e/run.sh`
  reinicia a pilha com `SUPABASE_AUTH_CAPTCHA_ENABLED=true` no `supabase start`, roda o E75
  por último e sozinho, e reinicia sem o CAPTCHA. O `config.toml` não muda.

`turnstile.html` carrega o próprio script de um arquivo do site (`turnstile.js`) e o estilo
de `turnstile.css`, para a CSP continuar sem `'unsafe-inline'` em `script-src`; a chave do site
chega no endereço (`?sitekey=`) e é conferida pelo formato antes de ir ao widget.

## Resultado da prova curta (T006, 07/12/2026)

**(b) Quais chamadas o CAPTCHA cobre: provado** na pilha local (Auth `v2.198.0`) com
`[auth.captcha] enabled = true`, `provider = "turnstile"` e a chave secreta de teste que
sempre passa (documentação do Turnstile, "Testing"), numa cópia da configuração fora do
repositório.

| Chamada | Sem token | Cobre? |
|---|---|---|
| `POST /otp` (pedido do código) | `400 captcha_failed` ("no captcha_token found") | **sim** |
| `POST /signup`, `/magiclink`, `/recover`, `/resend` | `400 captcha_failed` | sim |
| `POST /token?grant_type=password` | `400 captcha_failed` | sim |
| `POST /verify` (conferir o código) | `403 otp_expired` com código falso; `200` com o código certo | **não** |
| `POST /token?grant_type=refresh_token` | `200` com o refresh certo | não |
| `POST /factors/{id}/challenge` e `/verify` (TOTP) | `200` | não |
| `POST /token?grant_type=id_token` (Google, Apple) | parou antes, no provedor desligado da pilha local | **não provado** |

Consequências do quadro: só o **pedido** do código precisa do token; conferir o código, renovar
a sessão e o segundo fator (inclusive a function `second-step`, que chama o `verify` do TOTP
do servidor) não pedem nada. Se o Google do app da cliente passa pelo CAPTCHA fica para
conferir quando o provedor for ligado (spec 003).

O caminho com token foi provado **com um `siteverify` simulado**: o contêiner do Auth não
alcança `challenges.cloudflare.com` (o proxy desta sessão recusa o endereço, `403`). Um
servidor HTTPS falso no lugar do Cloudflare, com um certificado de teste aceito só dentro
daquele contêiner, respondeu como as chaves de teste documentadas. Com ele:

- o Auth manda ao `siteverify` os campos `secret`, `response` e `remoteip`;
- token aceito: `POST /otp` devolve `200` e o e-mail chega ao Mailpit;
- token recusado: `400 captcha_failed` ("invalid-input-response");
- o Auth não guarda o token: o mesmo token foi aceito duas vezes porque o servidor falso
  aceitou; "uma vez só" é do Cloudflare, não do Supabase (não provado contra o real).

Não provado: a conversa com o Cloudflare de verdade, o widget rodando no Chromium (o script
de `challenges.cloudflare.com` não carrega aqui) e a taxa de "não pede nada" do SC-010.
`turnstile.html` foi aberta no Chromium com o `_headers` publicado: nenhuma recusa da CSP,
mas o widget não apareceu pelo mesmo bloqueio de rede.

**(d) Turnstile num `WebView` Android invisível: não provado.** A sessão da nuvem não tem o
SDK do Android nem emulador. Roteiro para a bancada no celular do dono
(`docs/engineering/bancada-no-celular.md`), depois da publicação no Cloudflare e com as chaves de
teste do site da documentação do Turnstile ("Testing"):

1. Um app de rascunho (fora do repositório) com `webview_flutter` 4.14.1, um `WebView` de
   1 × 1 pixel e transparente, JavaScript ligado e o canal `TurnstileBridge`, carregando
   `<endereço do Negócios>/turnstile.html?sitekey=<chave de teste que sempre passa>`.
2. Esperado: em até 5 segundos chega `{"token":"…"}` pelo canal, sem nada aparecer na tela.
3. Repetir com a chave de teste que força o desafio: anotar se o
   `WebView` invisível precisa virar visível (então o app mostra uma folha com ele).
4. Repetir com a chave de teste que sempre falha: chega `{"error":…}` e o
   app mostra o erro de verificação, sem travar.
5. Modo avião: chega `{"error":"timeout"}` ou nada em 10 segundos; o app desiste e avisa.
6. Anotar o modelo do celular, a versão do Android e do WebView do sistema e o tempo até o
   token. Com o resultado, esta seção ganha a nota da prova.

## Regra das versões

Pacote novo com versão exata, publicada no pub.dev há pelo menos 14 dias (ADR-0035).
Conferido em 07/12/2026 contra o Flutter 3.47.9 (Dart 3.13.7), num projeto de rascunho que
resolveu o `pub get`:

| Pacote | Versão | Publicada em | Dias | Pede |
|---|---|---|---|---|
| `webview_flutter` | 4.14.1 | 07/07/2026 | 153 | Dart `^3.10.0`, Flutter `>=3.38.0` |
| `webview_flutter_android` (transitivo) | 4.14.1 | 28/08/2026 | 101 | Dart `^3.12.0`, Flutter `>=3.44.0` |
| `webview_flutter_platform_interface` (transitivo) | 2.15.1 | 25/03/2026 | 257 | Dart `^3.9.0` |
| `webview_flutter_wkwebview` (transitivo) | 3.27.2 | 20/10/2026 | 48 | Dart `^3.13.0`, Flutter `>=3.47.0` |

Quem soma o pacote no app (T060) confere as datas de novo no dia e anota no commit; a checagem
das permissões do manifesto (`tools/quality/check_android_permissions.sh`) pega qualquer
permissão nova que o pacote traga.

## Alternativas

- **CAPTCHA numa function própria antes do pedido:** o `/auth/v1/otp` continuaria aberto a
  quem chamasse direto.
- **hCaptcha:** a mesma integração no Supabase; o Cloudflare já é a conta do Negócios.
- **Só o limite por IP do Auth:** não pede nada, mas não separa robô de gente.
- **Turnstile nativo no Android:** não há SDK oficial; o `WebView` é o caminho documentado.

## Consequências

- Um pacote a mais no app da cliente e uma página a mais no site do Negócios.
- O CAPTCHA do projeto liga por último, pelo dono, e desligar volta tudo ao que era.
- A ferramenta do admin pede um passo a mais (colar o token) no `login`.
- Enquanto o CAPTCHA estiver ligado, todo cliente novo do Auth (por exemplo, o E2E) precisa
  mandar o token de teste.
