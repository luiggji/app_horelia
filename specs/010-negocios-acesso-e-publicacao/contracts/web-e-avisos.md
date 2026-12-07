# Contrato: publicação, regra de segurança da página, avisos no navegador e versão nova

## Arquivos do site (`apps/negocios/web`)

| Arquivo | Novo ou muda | Conteúdo |
|---|---|---|
| `_headers` | muda | CSP abaixo; `Cache-Control: no-cache` em `/`, `/index.html`, `/version.json`, `/flutter_bootstrap.js`, `/main.dart.js`, `/push-sw.js`, `/offline.html`, `/turnstile.html`, `/turnstile.js`; `Service-Worker-Allowed` não é preciso (o `push-sw.js` fica na raiz) |
| `_redirects` | novo, só quando o domínio entrar | `https://<projeto>.pages.dev/* https://<endereço novo>/:splat 301` (FR-038) |
| `manifest.json` | muda | `id: "/"`, `start_url: "/#/establishments"`, `scope: "/"` |
| `push-sw.js` | novo | Web Push, toque, página sem internet (sem guardar nada além de `offline.html`) |
| `offline.html` | novo | marca, "Você está sem internet", "Tentar de novo"; sem script de fora |
| `turnstile.html` | novo | o widget do Turnstile para o app da cliente (WebView) e para a ferramenta do admin (mostra o token para copiar); a chave do site no endereço (`?sitekey=`) |
| `flutter_bootstrap.js` | novo | o bootstrap do painel: registra o `push-sw.js` e não registra o service worker do Flutter, que no mesmo escopo cancelava o `push-sw.js` (ADR-0040) |
| `turnstile.js`, `turnstile.css` | novos | o script e o estilo da `turnstile.html`, em arquivos do site para a CSP seguir sem `'unsafe-inline'` em `script-src`; o token vai ao `WebView` pelo canal `TurnstileBridge` |

## CSP depois desta spec

```
default-src 'self';
script-src 'self' 'wasm-unsafe-eval' https://challenges.cloudflare.com;
style-src 'self' 'unsafe-inline';
connect-src 'self' https://<projeto>.supabase.co wss://<projeto>.supabase.co https://<host-do-sentry>;
img-src 'self' https://<projeto>.supabase.co data:;
frame-src https://challenges.cloudflare.com;
worker-src 'self';
object-src 'none'; base-uri 'self'; form-action 'none'; frame-ancestors 'none'
```

| Acréscimo | Motivo (vai para o ADR-0031) |
|---|---|
| `script-src` e `frame-src https://challenges.cloudflare.com` | o widget do Turnstile (ADR-0039); sem a chave do site o script não é carregado |
| `img-src data:` | o QR do segundo fator, que o Supabase devolve como SVG em `data:` (ADR-0038) |
| `worker-src 'self'` | o `push-sw.js` (ADR-0040); explícito, para não depender do recuo para `script-src` |
| Google Maps (`maps.googleapis.com`, `maps.gstatic.com`) | **só quando a chave existir** e a escolha P1 ligar o mapa no Negócios; até lá, fora |

O envio de Web Push sai das Edge Functions, não do navegador: nada a somar em `connect-src`.
Um teste do CI lê o `_headers` do build e compara com esta lista (nenhum `'unsafe-inline'` em
`script-src`, nenhum `*`).

## Mensagem de Web Push

A `dispatch-notifications` manda, cifrada (RFC 8291, `aes128gcm`), com `TTL` até o início do
horário e `Urgency: high`:

```json
{
  "v": 1,
  "kind": "establishment_new_appointment | establishment_appointment_cancelled",
  "establishment_id": "uuid",
  "appointment_id": "uuid",
  "starts_at": "2026-12-10T17:30:00Z",
  "time_zone": "America/Sao_Paulo",
  "service_name": "Escova"
}
```

Sem nome, telefone nem recado da cliente (FR-044). O `push-sw.js` escreve "Novo horário · terça
10/12, 14:30 · Escova" ou "Horário cancelado pela cliente · terça 10/12, 14:30" com
`Intl.DateTimeFormat('pt-BR', {timeZone})`, usa `tag = appointment_id`, e no toque abre ou foca
`/#/e/<establishment_id>/appointments/<appointment_id>`, que lê a situação de agora. Os dois
textos ficam no próprio `push-sw.js` (fora do ARB, porque o service worker não roda Dart); um
teste confere que são iguais às chaves do ARB do Negócios.

Respostas do serviço de push: `201` sucesso; `404` e `410` apagam a inscrição; `429` e `5xx`
repetem pela regra da fila; o resto termina `failed`. O log leva só o id da entrega e o código.

Com a página aberta, o `push-sw.js` pergunta a cada janela visível, por um `MessageChannel`,
`{type: 'horelia.isShowingSalon', establishmentId}`; a janela que mostra aquele salão responde
`{showing: true}` e o aviso não aparece. Sem resposta em 500 ms, aparece. O service worker não
lê a rota porque `Client.url` não acompanha a troca do `#` (provado no Chromium). Os títulos
são "Novo horário" e "Horário cancelado pela cliente"; o corpo é "quinta 10/12, 14:30 ·
Escova" (ou só o dia e a hora, no cancelamento).

## Chaves (nenhum valor no repositório)

| Nome | Onde | Pública? | Sem ela |
|---|---|---|---|
| `TURNSTILE_SITE_KEY` | `config/<flavor>.json` do Negócios e do app da cliente; var do Environment `staging` | sim | widget desligado; pedido de código como hoje |
| `TURNSTILE_PAGE_URL` | `config/<flavor>.json` do app da cliente e o `.env` da ferramenta (`<endereço do Negócios>/turnstile.html`); existe só depois da publicação no Cloudflare, por isso as chaves do Turnstile esperam a publicação | sim | sem a página, o app da cliente e a ferramenta não pegam o token: a chave do site fica vazia até lá |
| segredo do Turnstile | só no painel do Supabase (Auth, CAPTCHA) | não | CAPTCHA desligado |
| `WEB_PUSH_VAPID_PUBLIC_KEY` | `config/<flavor>.json` do Negócios; var do `staging` | sim | "Ligar avisos" escondido |
| `WEB_PUSH_VAPID_PRIVATE_KEY`, `WEB_PUSH_SUBJECT` (`mailto:` da Horélia) | segredos das Edge Functions | não | canal `web_push` termina `skipped` |
| `ESTABLISHMENT_TERMS_URL` | `config/<flavor>.json` do Negócios; var do `staging` | sim | link escondido; nenhuma versão publicada, nada pedido |
| `HORELIA_OPS_EMAIL` | segredo das Edge Functions | não | avisos da audiência `platform` terminam `skipped` |
| `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID` | segredo e var do `staging` (já previstos) | não / sim | job `negocios-web` pulado com aviso |
| `NEGOCIOS_WEB_URL` | segredo das functions (já existe) | n/a | botão do e-mail sem endereço; o e-mail não sai |

O par VAPID é gerado pelo dono com `deno run tools/web_push/generate_vapid_keys.ts`, sem rede;
a parte privada vai direto para os segredos, nunca para o chat.
