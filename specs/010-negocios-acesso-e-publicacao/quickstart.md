# Quickstart: como provar a spec 010

Roteiro de validação: o que rodar, onde e o que esperar. As regras estão em
[data-model.md](data-model.md) e [contracts/](contracts/); aqui só os passos.

## 1. Pré-requisitos

- Migrations das specs 001 a 007 e as das specs 009 e 008 na base, antes das desta spec.
- Node 22.12+ e `npm install` na raiz; Flutter do `.fvmrc`, `melos bootstrap`, `melos run gen`;
  Deno 2.
- Docker para a pilha local (na sessão do Claude: `dockerd` e
  `SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io`). Sem Docker, a prova do banco fica com o CI, e
  isso é avisado no relatório.
- `supabase/config.toml` local com `[auth.mfa.totp]` ligado e `[auth.captcha]` com a chave de
  teste do Turnstile que sempre passa (é pública, da documentação do Cloudflare). Os testes que
  provam a recusa trocam pela que sempre falha.

## 2. Banco local

```bash
npx supabase db start
npx supabase db reset
npx supabase test db                   # 180 a 189 e os ampliados
npx supabase db lint --schema public,private --fail-on error
supabase/tests/fixtures/generate.sh    # respostas de exemplo novas
```

O seed ganha, só no banco local: um rascunho "Studio Bela Flor" sem dona com o convite de dona
para `marta@exemplo.test`; um salão aprovado há 10 dias com 40 agendamentos no mês (resumo); a
Júlia (gerência) e a Carla (profissional, cadastro ligado) com e sem segundo fator; a Rosa sem
login; um convite vencido há 31 dias (para a retenção do e-mail).

## 3. Functions

```bash
cd supabase/functions
deno fmt --check && deno lint
deno check --frozen */index.ts
deno test --frozen --allow-env         # second-step, dispatch-notifications (Web Push e moldes)
```

Esperado: o `_shared/web_push.ts` passa nos vetores de teste da RFC 8291; a `second-step` trava
na quinta tentativa e solta depois de 15 minutos no relógio de teste.

## 4. Negócios no navegador

```bash
cd apps/negocios
cp config/dev.example.json config/dev.json   # TURNSTILE_SITE_KEY de teste; VAPID gerada localmente
flutter run -d chrome -t lib/main_dev.dart --dart-define-from-file=config/dev.json
```

Roteiro curto, na pilha local (o Mailpit mostra os e-mails):

1. `tools/catalog_import`: `salon create --name "Studio Bela Flor" --kind salon --owner-email marta@exemplo.test`. O Mailpit mostra o convite com o nome do salão e a validade.
2. Abrir o botão do e-mail sem sessão: entrada com o e-mail preenchido; depois do código, volta ao convite; aceitar; criar o segundo fator (app autenticador de teste ou `oathtool`); guardar os códigos; aceitar os termos (publicar uma versão de teste antes com `terms publish`).
3. Primeiros passos: os itens que faltam; preencher os dados do salão; ver os itens ficarem prontos ao voltar; enviar para análise; o Mailpit mostra o aviso para a caixa da Horélia.
4. `approve --slug studio-bela-flor`: a dona vê "está no ar" uma vez; o resumo mostra "faltam 30 dias".
5. Convidar a Júlia (gerência) por e-mail e a Carla pelo cadastro dela; aceitar em outro perfil do Chrome; conferir o que cada uma vê; tirar o acesso da Carla com a agenda dela aberta: em até 5 minutos (ou na próxima ação) ela volta à escolha do salão.
6. Entrar como Júlia com "Este é o computador do salão": fechar o navegador e abrir de novo pede a entrada; no relógio de teste do banco, 8 horas depois a próxima ação é recusada.
7. Mudar o `NEGOCIOS_BUILD` e servir o build novo com a agenda aberta e um motivo digitado: a faixa aparece, nada recarrega até o toque.

## 5. Build de publicação

```bash
cd apps/negocios
flutter build web --no-web-resources-cdn -t lib/main_stg.dart --dart-define-from-file=config/stg.json
npx http-server build/web -p 8080 # ou o servidor de teste do CI, que aplica o _headers
```

Esperado: nenhuma recusa da CSP no console do Chromium (entrada com o Turnstile de teste, QR do
segundo fator, `push-sw.js` registrado); `"useLocalCanvasKit":true` no `flutter_bootstrap.js`;
o teste da CSP do CI verde.

## 6. Ponta a ponta

```bash
bash tools/e2e/run.sh e7     # E70 a E74 no Chrome, E75 no emulador
```

## 7. Aparelhos de verdade

Na bancada (`docs/engineering/bancada-no-celular.md`), depois do endereço publicado:

| # | Passo | Esperado |
|---|---|---|
| 1 | Chrome no Android: instalar na tela inicial | abre em tela própria, "Horélia Negócios", ícone da Horélia |
| 2 | ligar os avisos; marcar pelo app da cliente com a profissional | aviso em até 1 minuto com o Chrome em segundo plano; sem nome da cliente; tocar abre o detalhe |
| 3 | cancelar pelo app da cliente | o aviso de cancelamento toma o lugar do anterior |
| 4 | iPhone (iOS 16.4 ou mais novo): Safari mostra o passo a passo; depois de adicionar à Tela de Início, ligar os avisos | aviso chega com o painel fechado |
| 5 | Edge no computador | instalar e avisos |
| 6 | app da cliente com o Turnstile ligado | entrar sem nenhum desafio visível na maioria das vezes |
| 7 | modo avião com o painel instalado | "Você está sem internet", nunca a agenda velha |

## 8. Na nuvem (só o dono aplica)

Depois do "pode enviar" do dono: migrations pelo CI; `second-step` e `dispatch-notifications`
publicadas (espera o item 0 do ORQUESTRADOR, o token do CI); as chaves da tabela de
[web-e-avisos.md](contracts/web-e-avisos.md#chaves-nenhum-valor-no-repositório); e as chaves do
banco, na ordem do [plan.md](plan.md#chaves-que-esperam-o-dono).
