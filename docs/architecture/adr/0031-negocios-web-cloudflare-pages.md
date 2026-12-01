# ADR-0031: Horélia Negócios publicado na web pelo Cloudflare Pages

- Status: aceito
- Data: 24/11/2026
- Origem: plano da spec 005 (agenda e agendamento), decisão R22 do `research.md` e pergunta
  P6, aprovados pelo dono em 24/11/2026 com a recomendação
- Completa: ADR-0013 (o Negócios só na web no beta; a hospedagem ficava para a Fase 4)

## Contexto

O ADR-0013 põe o Horélia Negócios só na web durante o beta e deixa a escolha da hospedagem
para a Fase 4. A spec 005 (Q1) antecipa a agenda do salão, que precisa de HTTPS,
cabeçalhos de segurança (CSP), um endereço antes do domínio próprio e publicação sem passo
manual.

## Decisão

**Cloudflare Pages, plano gratuito.** HTTPS e um endereço `*.pages.dev` antes do domínio,
cabeçalhos pelo arquivo `apps/negocios/web/_headers`, domínio próprio depois.

**Publicação pelo CI.** O `main.yml` ganha o job `negocios-web`:

- `flutter build web --no-web-resources-cdn`, para os recursos do Flutter (CanvasKit e
  fontes) virem do próprio site, com o `config/stg.json` montado a partir do Environment
  `staging` (só a URL e a chave publicável do Supabase, ADR-0019);
- publicação pelo `wrangler`, fixado numa versão exata no `package.json` da raiz
  (ADR-0014), com o token do Cloudflare como segredo do Environment `staging`;
- o job só roda quando `apps/negocios` ou os pacotes que ele usa mudam (ADR-0022).

**CSP** no `_headers`:

```
Content-Security-Policy: default-src 'self'; script-src 'self' 'wasm-unsafe-eval';
  connect-src 'self' https://<projeto>.supabase.co wss://<projeto>.supabase.co;
  img-src 'self' https://<projeto>.supabase.co; frame-ancestors 'none'
```

`img-src` aceita o Storage do Supabase (fotos da equipe e logo do salão). **Conferir na
implementação**: o build do Flutter web pode pedir mais alguma fonte (por exemplo, `blob:`
em imagens ou estilo embutido); o que for preciso entra no `_headers` com o motivo
registrado neste ADR, e nada além disso.

Acréscimos registrados:

- `connect-src https://<host-de-ingestão-do-sentry>` (o host do `SENTRY_DSN`, por exemplo
  `o123.ingest.us.sentry.io`), para o Sentry receber os erros do Negócios (ADR-0023;
  Frente 39, 26/11/2026). Sem o `SENTRY_DSN` o Sentry fica desligado e o host pode sair.
- O PostHog continua desligado na web: ligar exige o script dele no `index.html` e o
  host dele em `script-src` e `connect-src`, o que é uma decisão nova, não feita aqui.
- `style-src 'self' 'unsafe-inline'` (revisão de segurança T136, achado 1, 01/12/2026). O
  motor do Flutter web injeta elementos `<style>` (um deles esconde o campo nativo usado
  para digitar). Sem `style-src`, valia `default-src 'self'`, o navegador recusava os dois e
  o texto de exemplo do campo de e-mail aparecia dobrado. Hash não serve: o conteúdo dos
  blocos muda com a versão do motor, e o hash teria de ser trocado a cada Flutter novo.
  Só estilo: `script-src` **nunca** ganha `'unsafe-inline'`, porque é a CSP sem script
  embutido que segura o risco da sessão no `localStorage` (achado 5). Provado com
  `flutter build web --no-web-resources-cdn` servido com o `_headers` e aberto no Chromium:
  nenhuma recusa no console e o campo aparece uma vez só.
- `object-src 'none'`, `base-uri 'self'` e `form-action 'none'` (T136, achado 10).
  `default-src` não cobre `base-uri` nem `form-action`. O Flutter não usa `<object>` nem
  envia formulário (o Enter no campo é tratado pelo app, conferido no Chromium), e a única
  `<base>` é a do `index.html`.
- `Strict-Transport-Security: max-age=31536000` (T136, achado 10). No `*.pages.dev` não
  muda nada, porque todo `.dev` já está na lista de pré-carga de HSTS dos navegadores; vale
  para o domínio próprio quando ele entrar. Sem `includeSubDomains` e sem `preload`: isso
  prenderia outros subdomínios da Horélia e fica para quando o domínio estiver decidido.
- O build de publicação é sempre `--no-web-resources-cdn`. O padrão busca o CanvasKit em
  `https://www.gstatic.com/flutter-canvaskit`, que `script-src 'self'` recusa. O endereço
  continua escrito no `flutter_bootstrap.js` mesmo com a opção; o que prova o modo é
  `"useLocalCanvasKit":true` no `buildConfig` (T132).

**Risco aceito: a sessão do Negócios fica no `localStorage`** (T136, achado 5, 01/12/2026).
Na web, o `flutter_secure_storage` grava a sessão no `localStorage`, com a chave de cifra ao
lado: contra um script injetado, é o mesmo que texto puro, e a sessão sobrevive ao fechar a
aba. Aceito no beta porque: a CSP não deixa rodar script embutido nem de outro site (e
nunca vai deixar); o app não mostra HTML vindo do banco; o acesso a cada dado é conferido
no banco a cada chamada; e o token de acesso dura uma hora. Sair numa aba agora encerra as
outras abas do mesmo navegador: o app ouve o evento `storage` do navegador e, quando a
sessão some do `localStorage`, sai também (`apps/negocios/lib/app/session/`, com o
`dart:js_interop` do próprio SDK, sem pacote novo). Rever se o
Negócios passar a mostrar conteúdo vindo de fora ou ganhar dado sensível (anamnese).

**Instalável na tela inicial** com o `manifest.json` e os ícones gerados pelo
`tools/design/build_brand.cjs`.

## Alternativas

- **Firebase Hosting:** o mesmo trabalho, e adiantaria a conta do Firebase que o ADR-0023
  deixou para o push.
- **Netlify:** parecido, com menos minutos de build grátis.
- **GitHub Pages:** sem cabeçalhos próprios, então sem CSP.

## Consequências

- Uma conta e um token a mais para o dono (lista do dono no plano da spec 005;
  `docs/engineering/chaves-e-segredos.md` ganha o segredo).
- Uma correção no Negócios chega aos salões em minutos (ADR-0013).
- A publicação de produção espera o projeto de produção do Supabase (ADR-0021); até lá, o
  endereço `*.pages.dev` aponta para o projeto da nuvem que faz o papel de staging.
- Trocar de hospedagem depois custa só o job de publicação e o arquivo de cabeçalhos.
