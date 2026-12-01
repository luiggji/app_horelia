# Textos para o orquestrador (frente D, T070)

Os arquivos abaixo são do orquestrador, e a frente D não os editou. Cada bloco traz o lugar e
o texto pronto. O que a frente D aplicou direto está no commit final da branch
`docs/006-adrs-ci`: `CLAUDE.md` (seções 2, 3, 4, 5 e 12), `docs/engineering/WORKFLOW.md`
(5.1), `docs/ROADMAP.md` (EP-07), a nota na spec 002 (`data-model.md`,
`NotificationPreferences`) e a nota no contrato de avisos da spec 005
(`contracts/avisos-e-tarefas.md`).

Na seção 2 do `CLAUDE.md`, a frase da spec 006 diz que o banco, as funções e o app estão
"integrados na `main`". Ela só vale depois que as frentes A, B e C entrarem. Se o commit
final da frente D entrar antes de alguma delas, ajuste a frase. A data da integração também
pode entrar nela.

## 1. `docs/product/decisions.md`

A 6.4 já tem a Q2, a P1 e as respostas P2 a P4. Faltam as remissões nas linhas antigas e os
ADRs.

**6.1, linha "Pedido de notificações"**: trocar a decisão por:

> Na tela "Horário marcado", uma vez, para qualquer conta que ainda não respondeu
> (23/11/2026). **Substituída em 01/12/2026 (6.4):** no cadastro, logo depois de entrar num
> celular que ainda não respondeu para essa conta e no primeiro "Horário marcado", no máximo
> duas ofertas por conta em cada celular (spec 006, Q2 e P1).

**6.2, linha "Sentry nas funções do servidor"**: somar no fim:

> **Entrou na spec 006 (01/12/2026, ADR-0034):** `@sentry/deno` num módulo só, ligado pelo
> `SENTRY_DSN`, com lista branca de campos e projeto próprio ("horelia-functions"), na
> `dispatch-notifications` e na `account-cleanup`.

**6.4, linha "Projeto do Firebase"**: somar no fim:

> Registrado no ADR-0033, que também atualiza o ADR-0023: quatro valores `FIREBASE_*` no
> `config/<flavor>.json`, sem o `google-services.json` no build.

**6.4, linha nova** (antes de "Convite em celular novo"):

| Tema | Decisão | Status |
|---|---|---|
| P1 a P4 do plano da spec 006 | Todas na opção A (01/12/2026): convite logo depois de entrar num celular novo (P1); o cancelamento toma o lugar do lembrete na bandeja (P2); a notificação some sozinha no início do horário (P3); sem botão de teste (P4). Detalhe técnico da P2 e da P3 no ADR-0033 (identidade da notificação e `timeoutAfter`). | ✅ |

## 2. `docs/engineering/ORQUESTRADOR.md`

**Seção 2 (o que está na nuvem e na `main`)**, depois da integração:

> Spec 006 na `main`: ADR-0033 (push no Android pelo Firebase) e ADR-0034 (Sentry nas
> functions) aceitos; nota no ADR-0023; `chaves-e-segredos.md`, `supabase/README.md` e
> `ARCHITECTURE.md` (seção 8.6) em dia; checagem das permissões do manifesto no build `stg`
> do `main.yml` (`tools/quality/check_android_permissions.sh`, com teste). O canal `push` fica
> desligado na nuvem até o dono ligar.

**Seção 4 (o que depende do dono)**, itens novos, na ordem do `quickstart.md`, seção 7:

> - Criar o projeto "horelia-staging" no Firebase, sem Google Analytics, com os apps
>   `br.com.horelia.cliente.dev` e `br.com.horelia.cliente.stg`; guardar os dois
>   `google-services.json` fora do repositório; copiar os quatro valores para o
>   `config/<flavor>.json` e criar as quatro variáveis `FIREBASE_*` no Environment `staging`
>   (7.1).
> - Gerar a chave privada da conta de serviço e guardar como `FCM_SERVICE_ACCOUNT` nos
>   segredos das Edge Functions; apagar o arquivo baixado (7.2).
> - Criar o projeto "horelia-functions" no Sentry e guardar `SENTRY_DSN` e
>   `SENTRY_ENVIRONMENT=staging` nos segredos das Edge Functions (7.3).
> - Trocar o `SUPABASE_ACCESS_TOKEN` do Environment `staging` por um token com **Edge
>   Functions: Read-write** (7.4). Sem ele, nenhum push sai da nuvem.
> - Primeira prova no celular e ligar o canal: `select private.set_notification_channel('push', true);` (7.5).

**Seção 5a (frentes em andamento)**, frente D:

> Frente D (documentos e CI) entregue em `docs/006-adrs-ci`: ADRs primeiro, depois um commit
> por tarefa (T064 a T068) e, por último, o commit do T070. T069 não foi feito: só entra se
> T003 escolher a saída (o plugin do Gradle).

**Seção 3 ou 6 (o que falta / próximas frentes)**, três pendências que a frente D não pôde
fechar:

> - **Filtro do job `android` no `checks.yml`:** hoje ele só olha `apps/cliente/**`,
>   `packages/**`, `pubspec.lock`, `.fvmrc` e `main.yml`. Uma mudança só em
>   `tools/quality/check_android_permissions*.sh` ou em `tools/quality/fixtures/**` não roda o
>   build `stg` nem a checagem. Somar `tools/quality/check_android_permissions*.sh` e
>   `tools/quality/fixtures/**` ao filtro `android` (o `checks.yml` estava fora da lista da
>   frente D).
> - **Lista do manifesto contra o build real:** a lista de permissões permitidas veio do
>   research R16 e não foi conferida num build, porque a sessão da frente não alcança o
>   Google Maven nem o Android SDK (`dl.google.com` recusado pelo proxy). Depois de T039
>   integrado, conferir no primeiro `main.yml` (ou num build local do `stg`) a linha
>   "Permissões do Android em ordem" do log. Se o Firebase ou outro pacote somar uma
>   permissão normal que não está na lista (por exemplo `VIBRATE` ou
>   `RECEIVE_BOOT_COMPLETED`), decidir se ela fica e somar na lista do script.
> - **Nota do resultado da prova no ADR-0033:** o fim do ADR diz "Pendente". Quando T003
>   sair, escrever ali o caminho que valeu e o celular. Se for a saída, fazer T040 e T069 (o
>   nome do segredo já está no `chaves-e-segredos.md`: `FIREBASE_STG_GOOGLE_SERVICES_JSON`).

## 3. Pedido de ajuste da prancha CLI-06 (design)

Para o canvas "Horélia · telas do app da cliente", página V2, e para a cópia em
`docs/design/fontes/claude-design-v2/`:

> Na CLI-06 ("Nunca perca um horário"), o exemplo de notificação traz hoje o serviço:
> "Lembrete: amanhã às 14:30. Manicure em gel no Studio Bela Flor". Com a Q7 da spec 006 (a
> notificação mostra só a hora e o salão), o exemplo passa a ser
> **"Lembrete: amanhã às 14:30 no Studio Bela Flor"**. Nada mais muda na prancha. Depois
> do ajuste, renderizar de novo com `node tools/design/render_v2.cjs CLI-06` e atualizar a
> cópia no Figma, se ela for mantida.
