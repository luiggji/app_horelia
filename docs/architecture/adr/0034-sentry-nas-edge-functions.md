# ADR-0034: Sentry nas Edge Functions, com lista branca de campos

- Status: aceito
- Data: 01/12/2026
- Origem: decisão do dono de 26/11/2026 (`docs/product/decisions.md`, 6.2, "Sentry nas
  funções do servidor"); plano da spec 006, aprovado em 01/12/2026; research R12
- Pacote novo: `@sentry/deno` (npm), em `supabase/functions`, numa versão exata publicada
  há pelo menos 14 dias quando entra no repositório, conferida contra o Deno 2 do CI e
  fixada no `deno.lock` (regra das dependências, abaixo)

## Contexto

Com o push da spec 006, as funções falam com três serviços de fora: Resend (e-mail), Google
(token de acesso e envio do FCM) e PostHog. Até aqui, uma falha só aparecia no registro de
cada envio (`notification_deliveries`) e nos logs da função no painel do Supabase: sem
agrupamento, sem contagem e sem alerta. O app já manda os erros dele ao Sentry (ADR-0023).

## Decisão

**Um módulo só.** `supabase/functions/_shared/sentry.ts`, com `@sentry/deno`, usado pela
`dispatch-notifications` e pela `account-cleanup` (FR-041) e por toda função nova.

**Liga pelo `SENTRY_DSN`.** Sem ele (vazio ou ausente), o módulo não faz nada (FR-042). O
`environment` vem do `SENTRY_ENVIRONMENT` (`staging` até haver produção). Sem `release` no
beta: as functions são publicadas a cada push na `main`, e o horário do evento basta para
achar o commit.

**Configuração.** `defaultIntegrations: false` (o runtime do Supabase não tem os ganchos
globais do Deno) e sem rastreio de desempenho (`tracesSampleRate: 0`).

- **Coleta de dados desligada.** No Sentry 11 a opção `sendDefaultPii` não existe mais. As
  funções usam a equivalente, `dataCollection`, com dados do usuário, cookies, cabeçalhos,
  corpos e parâmetros de consulta todos desligados.
- **`sendClientReports: false`.** O relógio interno dos relatórios do cliente quebra no
  Deno 2.5.

**Só duas entradas.** `reportFailure` para a falha final de um passo de fora (o envio na
última tentativa, um código final, `fcm_auth`, um passo da limpeza de contas que ficou
`failed`) e `reportException` para a exceção não esperada. Nada mais vai ao Sentry.

**Sem dado pessoal, por lista branca.** Antes de sair, cada evento é montado de novo só com
os campos da lista: o `beforeSend` deixa sair só `fn`, `step`, `code`,
`deliveryId`, `deletionId`, `environment`, o tipo da exceção e a pilha. Tudo o mais é
apagado, e a mensagem da exceção passa por um filtro que troca e-mail, números longos e
textos entre aspas por `[removido]`. Uma lista branca, e não uma lista negra, garante o
FR-041 mesmo quando um erro novo traz um campo que ninguém previu.

**Agrupamento e cota.** `fingerprint = [fn, step, code]`: mil envios com o mesmo erro viram
um problema só, com a contagem. No máximo um evento por `(fn, step, code)` em cada execução.
Com o volume do beta, cabe no plano gratuito (FR-043).

**`flush` antes de responder.** A função chama `Sentry.flush(2000)` antes da resposta, porque
o runtime pode parar logo depois dela.

**Projeto próprio.** "horelia-functions", separado do projeto do app: alertas, filtros e
versões das funções não se misturam com os do Flutter.

**Regra das dependências das funções** (orquestrador, 01/12/2026). A função roda com a
chave `service_role` no ambiente, então um pacote comprometido teria acesso total ao banco.
Por isso o pacote do Sentry entra numa **versão exata** (sem faixa), publicada há **pelo
menos 14 dias** quando entra no repositório, e o `deno.lock` fixa o resto. A mesma regra
vale para toda dependência futura das Edge Functions.

## Alternativas consideradas

- **Mandar o evento à mão pela API de envelopes do Sentry, sem pacote:** menos código de
  fora, mas refaz pilha, agrupamento e envio, que o SDK já resolve.
- **Ficar só com os logs do Supabase e o registro de cada envio:** sem agrupamento nem
  alerta, e contra a decisão do dono de 26/11/2026.
- **Lista negra de campos:** mais simples de escrever, mas deixa passar o campo novo que
  ninguém previu.

## Consequências

- Toda função nova usa o módulo, com `fn` e `step` próprios.
- Atualizar o `@sentry/deno` (ou somar qualquer pacote às functions) segue a regra das
  dependências: versão exata com pelo menos 14 dias de publicada, conferindo de novo as
  opções de coleta e o `sendClientReports` na versão nova.
- O `deno test` prova a lista branca: um `fetch` falso recebe o evento e confere que só os
  campos permitidos estão lá, mesmo com uma exceção que leva e-mail e celular.
- O dono cria o projeto "horelia-functions" e guarda `SENTRY_DSN` e `SENTRY_ENVIRONMENT` nos
  segredos das Edge Functions (`docs/engineering/chaves-e-segredos.md`); sem eles, as funções
  rodam como antes.
- A cota do Sentry é a da organização, dividida com o app: revisar antes da abertura do beta.
