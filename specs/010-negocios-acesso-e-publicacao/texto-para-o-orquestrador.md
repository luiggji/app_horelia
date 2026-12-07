# Texto para o orquestrador aplicar (spec 010, T104)

Frente F83, ramo `docs/010-proof-adrs-publication`, 07/12/2026. Cada bloco diz o arquivo, onde
entra e o texto exato. Nada aqui decide as duas regras de produto abertas (limite de
profissionais no teste grátis; base da taxa de cancelamento em cima da hora) nem a T008
("Sair de todos os lugares" em até 1 hora no app da cliente): onde elas aparecem, o texto diz
que esperam o dono.

---

## 1. `CLAUDE.md`

### Seção 2 (Estado atual), no fim do parágrafo da fase, antes de "O teste de ponta a ponta…"

> Da 010 estão prontos num ramo a prova curta (T006: TOTP, CAPTCHA e sessão na aba provados
> na pilha local; Web Push provado no Chromium com a entrega simulada; Turnstile no `WebView`
> do Android espera a bancada no celular), os ADR-0038, 0039 e 0040, o site do Negócios
> (`_headers` com a CSP do contrato, `push-sw.js`, `offline.html`, `turnstile.html` e o
> `flutter_bootstrap.js` próprio) e o job `negocios-web` do `main.yml`, que só publica com a
> conta e o token do Cloudflare.

### Seção 3 (Stack), três linhas

Trocar a linha **Push** por:

> | Push | Firebase Cloud Messaging (só push, sem Analytics), mensagens só de dados mostradas pelo app com `flutter_local_notifications`; Android desde a spec 006, iPhone depois (ADR-0033). No Negócios na web, Web Push padrão com a chave VAPID e o service worker próprio `push-sw.js`, sem o Firebase (ADR-0040) | decidido |

Trocar a linha **Login** por:

> | Login | Supabase Auth: Google, Apple (só no iPhone) e código por e-mail; sem SMS (ADR-0011). Segundo fator TOTP para dona, gerência e admin no painel (ADR-0038). Verificação de entrada com o Turnstile no pedido do código (ADR-0039) | decidido |

Trocar a linha **Negócios no beta** por:

> | Negócios no beta | Flutter Web, o mesmo código do app, instalável na tela inicial, publicado no Cloudflare Pages pelo job `negocios-web` (ADR-0031); Android e iOS depois do beta (ADR-0013) | decidido |

### Seção 4 (Estrutura), na linha de `tools/`

Trocar `ci/ (o que o CI roda em cada push)` por:

> `ci/ (o que o CI roda em cada push, o preenchimento do `_headers` do Negócios e o `wrangler` fixado em `ci/wrangler`)`

### Seção 5 (Comandos), um bloco novo depois de "Checagem das permissões do Android"

````markdown
Site do Negócios na web (spec 010; o `main.yml` roda no job `negocios-web`):

```bash
bash tools/quality/check_negocios_csp_test.sh   # testes da checagem do _headers
bash tools/quality/check_negocios_csp.sh        # o _headers do repositório (com os marcadores)
node --test tools/quality/push_sw_test.mjs      # o service worker dos avisos e da página sem internet
```
````

### Seção 12 (CI/CD), no item "Push na `main`"

Trocar por:

> - **Push na `main`:** tudo acima + build Android `stg` (com a checagem das permissões do manifesto final, `tools/quality/check_android_permissions.sh`, desde a spec 006) + migrations e functions em **staging** + o Negócios na web no Cloudflare Pages (job `negocios-web`, desde a spec 010; sem a conta e o token do Cloudflare, só confere o `_headers` e o `push-sw.js` e avisa) + distribuição interna.

### Seção 13 (Segurança e LGPD), trocar o item "Login (ADR-0011)" por

> - Login (ADR-0011): **Google**, **Apple** (botão só no iPhone, porque a Apple exige quando há login do Google) e **código de 6 dígitos por e-mail** (Supabase Auth + Resend). Sem SMS e sem senha na primeira versão. No painel do salão, **segundo fator** (TOTP) para dona, gerência e admin, a cada navegador novo e a cada 30 dias (ADR-0038). O pedido do código passa pela verificação do **Turnstile** nos três clientes, ligada no Auth por último, pelo dono (ADR-0039).

E trocar "2FA obrigatório no painel web de dona e admin." (item "Cadastro da cliente") por:

> Segundo fator obrigatório no painel web de dona, gerência e admin (ADR-0038).

---

## 2. `docs/engineering/ORQUESTRADOR.md`

### Linha da frente F83 (tabela das frentes)

> | F83 | `docs/010-proof-adrs-publication` | spec 010, prova curta T006 e frente F (T098, T099, T101, T103, T104; da T100, o que não depende do ARB). **Pronta no ramo em 07/12/2026.** Prova: (a) TOTP provado (`aal2` e `totp` no `amr`, renovado a cada `verify` e não pelo `refresh`; a ordem do `amr` muda); (b) CAPTCHA cobre `/otp`, `/signup`, `/magiclink`, `/recover`, `/resend` e a senha, e **não** `/verify`, `refresh` nem o TOTP; o caminho com token só com um `siteverify` simulado (o Cloudflare é bloqueado na sessão); `id_token` do Google não provado; (c) sessão no `sessionStorage` provada (aba nova sem sessão; `window.open` copia a sessão); (d) não provado, roteiro no ADR-0039; (e) o `flutter_bootstrap.js` padrão derruba o `push-sw.js` (provado), resolvido com bootstrap próprio; notificações, `tag`, janela visível e página sem internet provadas com a entrega simulada pelo DevTools; inscrição de verdade não provada (o Chromium sem tela recusa). Rodou: checagem da CSP e o teste dela, teste do `push-sw.js` (15), testes de `tools/ci` (41), `flutter build web` do Negócios, Chromium com o `_headers` preenchido sem recusa da CSP, `melos analyze` e testes no gancho de push. Não rodou: `actionlint` (instalação recusada na sessão), o job na nuvem. Mexeu também no `checks.yml` (saída e filtro da área nova), fora da lista da frente | `session_0184huJQ4oWk3KStSiTei5dX` |

### Pendências do dono (seção 4), acrescentar ao item do Cloudflare

> Criar uma vez o projeto do Cloudflare Pages (`horelia-negocios`, "Direct Upload", branch de
> produção `main`); o job publica nele e não cria outro. Depois das chaves, a primeira
> publicação sai no próximo push que mexer no painel, ou rodando o `main.yml` à mão.

### Receitas, acrescentar

> - **Docker Hub com 429 na sessão da nuvem:** além do `postgres`, a pilha mínima do Auth pede
>   `gotrue`, `postgrest`, `kong`, `mailpit`, `realtime` e `storage-api`; todas existem em
>   `mirror.gcr.io/supabase/…` (o `kong` em `mirror.gcr.io/library/kong`), reetiquetadas para
>   `docker.io/…`.

---

## 3. `docs/product/decisions.md`

Nenhuma decisão de produto nova nesta frente. Se a tabela de decisões técnicas da spec 010
existir lá, acrescentar:

> - 07/12/2026, spec 010 (técnica, ADR-0040): o painel registra o `push-sw.js` no próprio
>   `flutter_bootstrap.js` e não registra mais o service worker do Flutter, que no mesmo
>   escopo cancelava o `push-sw.js` (provado no Chromium).
> - 07/12/2026, spec 010 (técnica, ADR-0031): sem as chaves do Cloudflare, o job
>   `negocios-web` só confere e avisa, e essa execução conta como feita para a área (não ocupa
>   uma máquina a cada push). Para o orquestrador mudar: pôr `"negocios-web": "Publish to
>   Cloudflare Pages"` em `PROOF_STEPS` do `tools/ci/changes.py` faz o job rodar a cada push
>   até a primeira publicação de verdade.

As três pendências com o dono continuam abertas e sem texto novo aqui.

---

## 4. Outras specs (tabela "Contradições e ajustes" do `plan.md`)

### `specs/001-*/spec.md`, onde diz que o convite não oferece o papel de dona

Acrescentar logo depois:

> Atualizado pela spec 010: o convite de dona existe, só emitido pelo admin
> (`issued_by_platform`), para o rascunho de salão sem dona.

### `specs/003-*/spec.md`, linhas 719 e 725 (decisões do beta)

Trocar "**Sem CAPTCHA no beta.** …" por:

> - **CAPTCHA a partir da spec 010** (ADR-0039): o pedido do código passa pelo Turnstile, no
>   app também (por um `WebView` invisível). Ligado no Auth por último, pelo dono.

Trocar "**"Sair da conta" sai só deste aparelho.** "Sair de todos os aparelhos" fica para
depois." por:

> - **"Sair da conta" sai só deste aparelho.** "Sair de todos os lugares" entra no perfil com a
>   spec 010 (FR-029). Quanto tempo leva para valer no app da cliente espera a resposta do dono
>   (T008 da spec 010).

### `specs/004-*/spec.md`, FR-059

Acrescentar depois do FR-059:

> Atualizado pela spec 010: a importação não envia mais para análise (`p_submit = true` é
> recusado com `submit_is_owner_only`) e aceita e-mail sem conta, convidando a dona.

### `specs/005-agenda-e-agendamento/tasks.md`, T132

Trocar o "Espera o dono" da T132 por:

> - Feito pela spec 010 (T101, frente F83, 07/12/2026): o job `negocios-web` está no `main.yml`;
>   sem a conta e o token do Cloudflare, só confere e avisa. A conferência de 5 minutos sobe
>   para o topo do app com a spec 010 (`AccessWatch`).

### `specs/006-*/spec.md`, onde lista os canais

Acrescentar:

> Atualizado pela spec 010: canal `web_push` (avisos do salão no navegador, ADR-0040), com
> inscrições numa tabela própria; `push_devices` continua só do Android.

### `specs/008-*/plan.md` e `specs/009-*/plan.md`

Acrescentar uma linha em cada um, na seção de dependências:

> As regras da seção "Entre as specs 008, 009 e 010" do `specs/010-negocios-acesso-e-publicacao/plan.md`
> valem para este plano (porta do salão, casca e menu, `AccessWatch`, `UnsavedChangesGuard`).

---

## 5. Nesta spec (010)

### `spec.md`, "O que o dono configura", item 7

Trocar por:

> 7. **Envio de avisos no navegador:** um par de chaves VAPID, gerado com um comando do
>    repositório, sem o Firebase (ADR-0040).

### `spec.md`, Key Entities

Trocar "**Inscrição de avisos no navegador**: pessoa, navegador, salão, quando ligou, se está
ativa." por:

> - **Inscrição de avisos no navegador**: pessoa, navegador, quando ligou, se está ativa. O
>   salão é decidido na hora do aviso, pelo papel de agora.

### `spec.md`, FR-029

**Só depois da resposta do dono na T008.** Com "sim", o texto fica:

> - **FR-029**: A pessoa DEVE poder "Sair de todos os lugares", o que termina todas as sessões
>   dela no Negócios na consulta seguinte e no app da cliente em até 1 hora.

Com "não", o FR-029 fica como está e o plano volta para a conferência em todas as leituras da
cliente.

### `plan.md`, tabela "Cada peça nasce desligada", linha "Publicação do Negócios"

Trocar "o próximo push na `main` publica" por:

> o próximo push que mexer no painel publica (ou o `main.yml` rodado à mão)

### `contracts/web-e-avisos.md`

Na tabela "Arquivos do site", acrescentar:

> | `flutter_bootstrap.js` | novo | o bootstrap do painel: registra o `push-sw.js` e não registra o service worker do Flutter, que no mesmo escopo cancelava o `push-sw.js` (ADR-0040) |
> | `turnstile.js`, `turnstile.css` | novos | o script e o estilo da `turnstile.html`, em arquivos do site para a CSP seguir sem `'unsafe-inline'` em `script-src`; o token vai ao `WebView` pelo canal `TurnstileBridge` |

Na linha do `_headers`, trocar a lista do `Cache-Control` por:

> `Cache-Control: no-cache` em `/`, `/index.html`, `/version.json`, `/flutter_bootstrap.js`, `/main.dart.js`, `/push-sw.js`, `/offline.html`, `/turnstile.html`, `/turnstile.js`

No fim de "Mensagem de Web Push", acrescentar:

> Com a página aberta, o `push-sw.js` pergunta a cada janela visível, por um `MessageChannel`,
> `{type: 'horelia.isShowingSalon', establishmentId}`; a janela que mostra aquele salão responde
> `{showing: true}` e o aviso não aparece. Sem resposta em 500 ms, aparece. O service worker não
> lê a rota porque `Client.url` não acompanha a troca do `#` (provado no Chromium). Os títulos
> são "Novo horário" e "Horário cancelado pela cliente"; o corpo é "quinta 10/12, 14:30 ·
> Escova" (ou só o dia e a hora, no cancelamento).

### `tasks.md`

- T006: "(a), (b), (c) e (e) feitos na F83 em 07/12/2026 (resultado nos ADR-0038 a 0040);
  (d) não provado: roteiro no ADR-0039 para a bancada no celular". Destrava T029, T050, T074,
  T057, T112, T058, T087 e a parte da T100 que dependia de (e); a T060 espera o roteiro (d).
- T098, T099, T101, T103 e T104: feitos no ramo da F83.
- T100: feitos `manifest.json`, `push-sw.js`, `offline.html`, `turnstile.html` (com
  `turnstile.js` e `turnstile.css`) e o teste do `push-sw.js` em Node; falta o teste que confere
  os textos contra o ARB (espera T064). A T087 precisa responder `horelia.isShowingSalon`.

---

## 6. `docs/engineering/bancada-no-celular.md`

Acrescentar uma linha à tabela das provas no aparelho:

> | Turnstile no `WebView` invisível (spec 010, T006 (d)) | depois da publicação no Cloudflare | o roteiro do ADR-0039, "Resultado da prova curta", item (d): token em até 5 s sem nada na tela; desafio forçado; chave que falha; modo avião | modelo, Android, versão do WebView, tempo até o token |
