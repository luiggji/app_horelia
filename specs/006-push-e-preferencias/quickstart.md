# Quickstart: como provar o push e as preferências

Roteiro de validação da spec 006: o que rodar, onde e o que esperar. As regras estão em
[data-model.md](data-model.md) e [contracts/](contracts/); aqui só os passos.

## 1. Pré-requisitos

- Spec 005 na base (migrations até `20261126121200` e a `dispatch-notifications`).
- Node 22.12+ e `npm install` na raiz; Flutter do `.fvmrc`, `melos bootstrap`, `melos run gen`;
  Deno 2 em `supabase/functions`.
- Docker para a pilha local. Na sessão do Claude: `dockerd` e
  `SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io`. Sem Docker, a prova do banco fica com o CI,
  e isso é avisado (`CLAUDE.md`, seção 5).

## 2. Banco local

```bash
npx supabase db reset                 # migrations até a spec 006, mais o seed
npx supabase test db                  # inclui 140 a 143 e os ampliados
npx supabase db lint --schema public,private --fail-on error
```

| Arquivo | Prova |
|---|---|
| `140_push_devices` | registrar, mover para outra conta com `id` novo, limite de 10, desregistrar só o próprio, `account_deleted`, nenhum papel da API lê a tabela |
| `141_notification_preferences` | padrões da Q3, uma chave por vez, chave e valor errados, conta excluída, A não lê nem muda B |
| `142_push_deliveries` | envios por tipo, canal e preferência; `no_device`; cada conferência do pegar (`account_deleted`, `preference_off`, `stale`, `expired`); códigos finais; dados curtos sem serviço, profissional, endereço nem recado; `expires_at` no fuso do salão, com horário de verão |
| `143_push_account_effects` | exclusão apaga os aparelhos; resumo conta; cópia com as quatro escolhas e sem código; tarefa dos 90 dias |

## 3. Funções

```bash
cd supabase/functions
deno fmt --check && deno lint
deno check --frozen */index.ts
deno test --frozen --allow-env
```

Esperado: os testes do push (mensagem, token de acesso, respostas por aparelho, `ttl`) e do
Sentry (lista branca, sem DSN não manda nada) passam com `fetch` falso.

Para rodar a função contra a pilha local com um celular de verdade:

```bash
npx supabase functions serve dispatch-notifications --env-file supabase/functions/.env.local
```

O `.env.local` (fora do git) leva `NOTIFICATIONS_DISPATCH_SECRET`, `FCM_SERVICE_ACCOUNT` e,
se quiser, `SENTRY_DSN`.

## 4. App

```bash
melos analyze && melos test
melos run test:coverage
cd apps/cliente
flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/dev.json
```

Sem as chaves do Firebase no `config/dev.json`, o app roda sem push e sem a oferta (FR-011).

## 5. No celular Android

Roteiro do dono, depois da seção 7 (12 passos). Celulares: um com Android 13 ou mais novo e, se
possível, um com Android 12 ou mais antigo, de outra marca (`WORKFLOW.md` 4.3). Use o
`stg` instalado pelo link do CI, ou o `dev` pelo cabo.

1. **Cadastro e permissão.** Crie uma conta nova pelo Entrar. Na "Nunca perca um horário",
   toque em "Ativar notificações" e permita. Esperado: segue para o Início; no Android 12,
   a tela nem aparece.
2. **Lembrete.** Num salão de teste, marque um horário para daqui a uma hora com o lembrete
   de 30 minutos (CLI-46). Feche o app. Esperado: a notificação "Lembrete: hoje às …
   no …" com "Você vem? Toque para confirmar.", sem o nome do serviço, na tela bloqueada e
   na bandeja; nenhuma notificação de "Horário confirmado" (Q1).
3. **Toque.** Toque na notificação. Esperado: abre o detalhe do horário, com o serviço; o
   aviso aparece lido na lista; voltar leva a Agendamentos.
4. **Cancelamento pelo salão.** Marque outro horário e cancele pelo Horélia Negócios (fora
   do silêncio das 21h às 8h). Esperado: "Horário cancelado: … no …" em menos de 2 minutos.
   Se o lembrete desse horário ainda estava na bandeja, o cancelamento toma o lugar dele, e
   só uma notificação fica (P2).
5. **Vaga.** Entre na lista de espera de um dia cheio e libere um horário pelo Negócios.
   Esperado: "Abriu uma vaga: …"; o toque abre o "Quero a vaga".
6. **Preferências.** Na CLI-62, desligue "Vagas da lista de espera" e repita o passo 5:
   nada no celular, o aviso na lista do app. Desligue "Notificação do app" e repita o
   passo 4: nada no celular. Abra a CLI-62 noutro celular com a mesma conta: as mesmas
   escolhas.
7. **Permissão negada.** Noutra conta nova, toque em "Agora não"; marque um horário; na
   oferta do "Horário marcado", toque em "Ativar notificações" e negue no pedido do
   Android. Esperado: nenhuma oferta depois; a CLI-62 mostra "desligadas no celular" e
   "Abrir ajustes"; ligue nos ajustes e volte: a tela mostra o estado novo.
8. **Duas contas no mesmo celular.** Com a conta A logada, ponha o celular em modo avião e
   toque em "Sair da conta". Entre com a conta B (com internet). Cancele pelo Negócios um
   horário de A e outro de B. Esperado: só o de B aparece.
9. **Exclusão.** Exclua a conta B. Esperado: o resumo diz que as notificações param em
   todos os aparelhos; nada mais chega.
10. **Desinstalar.** Desinstale o app com uma conta que tem horário e cancele o horário pelo
    Negócios. Esperado (no SQL Editor): o envio fica `failed` com `fcm_unregistered`, e o
    aparelho some de `push_devices`.

11. **Notificação vencida.** Deixe o lembrete do passo 2 na bandeja, sem tocar. Esperado:
    ele some sozinho na hora do início do horário, mesmo em modo avião; o aviso continua na
    lista do app (P3).
12. **Celular novo, conta antiga.** Num celular que ainda não usou a conta A (ou depois de
    limpar os dados do app), entre pelo Entrar na conta A. Esperado: a "Nunca perca um
    horário" aparece uma vez antes do Início; "Agora não" e um novo "Horário marcado" trazem
    a oferta uma última vez (P1).

Anote o tempo entre a hora prevista e a notificação em cada passo (SC-001: 95% em até
2 minutos).

## 6. Ponta a ponta

Cenários novos do Patrol, no emulador com Android 14, contra a pilha local (o `bridge.dart`
da spec 003 ganha um comando para pedir uma rodada de envio):

| Cenário | Prova |
|---|---|
| E30 | conta nova: CLI-06, permitir, aparelho registrado (pelo SQL do bridge) |
| E31 | "Agora não" no cadastro; oferta de novo no primeiro "Horário marcado"; negar; nenhuma oferta depois; conta antiga entrando com os dados do app limpos vê a oferta logo depois de entrar (P1) |
| E32 | com o app fechado, toque no lembrete abre o detalhe; toque na vaga abre o "Quero a vaga" |
| E33 | sair da conta e entrar com outra: o aparelho muda de conta e o push da primeira é descartado |

O envio de verdade pelo Firebase não roda no CI (precisa de chave e de serviço do Google).
Os cenários usam uma mensagem montada pelo teste e entregue ao handler do app; o envio real
fica no roteiro da seção 5.

## 7. Na nuvem (passo a passo do dono)

Nenhuma chave entra no repositório nem no chat. Onde cada valor fica passa para o
`docs/engineering/chaves-e-segredos.md` na implementação.

**7.1 Projeto no Firebase (Q8).**
1. Entre em console.firebase.google.com com a conta Google da Horélia e crie o projeto
   "horelia-staging". Na pergunta do Google Analytics, escolha **não ativar**.
2. Em Configurações do projeto → Geral → Seus apps, adicione um app Android com o pacote
   `br.com.horelia.cliente.dev` (apelido "Horélia Dev"). Pule os passos do SDK. Baixe o
   `google-services.json`.
3. Repita para `br.com.horelia.cliente.stg` ("Horélia Stg").
4. Guarde os dois arquivos fora do repositório (por exemplo, no seu gerenciador de senhas).
   Eles não vão para o git.
5. De cada arquivo, copie para o `apps/cliente/config/<flavor>.json`:
   `FIREBASE_API_KEY` (`client.api_key.current_key`), `FIREBASE_APP_ID`
   (`client.client_info.mobilesdk_app_id`), `FIREBASE_PROJECT_ID` (`project_info.project_id`)
   e `FIREBASE_MESSAGING_SENDER_ID` (`project_info.project_number`).
6. No GitHub, Environment `staging`, crie as quatro variáveis com os valores do `stg`. O CI
   monta o `config/stg.json` com elas.

**7.2 Chave de envio.**
1. No Firebase, Configurações do projeto → Contas de serviço → "Gerar nova chave privada".
   Baixa um arquivo JSON.
2. No painel do Supabase, Edge Functions → Secrets, crie `FCM_SERVICE_ACCOUNT` e cole o
   conteúdo inteiro do arquivo.
3. Apague o arquivo baixado do computador.

**7.3 Sentry das funções.**
1. No sentry.io, crie o projeto "horelia-functions" (plataforma Deno) na mesma organização do
   app.
2. Copie o DSN (Settings → Projects → horelia-functions → Client Keys).
3. Nos segredos das Edge Functions, crie `SENTRY_DSN` com o DSN e `SENTRY_ENVIRONMENT` com
   `staging`.
4. Crie um alerta "novo problema" por e-mail para você.

**7.4 Publicar a função.** A etapa do CI que publica as functions está falhando por falta
de permissão do token (`ORQUESTRADOR.md`, seção 4, item 0). Gere um token de acesso pessoal
do Supabase com a permissão **Edge Functions: Read-write** (passo a passo em
`docs/engineering/chaves-e-segredos.md`) e troque o segredo `SUPABASE_ACCESS_TOKEN` do
Environment `staging`. Sem isso, nenhum push sai da nuvem.

**7.5 Primeira prova e ligar o canal.**
1. Instale o `stg`, entre e permita as notificações.
2. No SQL Editor, confira que o aparelho entrou:
   `select platform, app_flavor, last_seen_at from public.push_devices order by created_at desc limit 5;`
3. Ligue o canal: `select private.set_notification_channel('push', true);`
4. Faça o passo 4 da seção 5 (cancelamento pelo Negócios) e confira o envio:
   `select status, last_error_code, attempts from public.notification_deliveries where channel = 'push' order by created_at desc limit 5;`
5. Para desligar tudo na hora: `select private.set_notification_channel('push', false);`

**7.6 Teste do Sentry.** Com o `SENTRY_DSN` salvo, troque por um momento o
`FCM_SERVICE_ACCOUNT` por um texto qualquer e repita o passo 4 da 7.5. Esperado: um problema
`dispatch-notifications · push · fcm_auth` no Sentry em até 5 minutos, sem nome, e-mail,
código de aparelho ou texto do aviso (SC-006). Volte o segredo certo.

**7.7 Google Play (quando o app for para a loja).** No formulário de segurança de dados,
declare "IDs do dispositivo ou outros IDs" para "Funcionalidade do app" (notificações),
sem compartilhamento.
