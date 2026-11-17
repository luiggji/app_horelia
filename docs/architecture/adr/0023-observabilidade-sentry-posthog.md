# ADR-0023: Observabilidade do app: Sentry e PostHog sem dado pessoal; Firebase só com o push

- Status: aceito
- Data: 17/11/2026
- Altera: bloco 10 do Sprint 0 em `docs/ROADMAP.md` (o Firebase sai dele)

## Contexto

O bloco 10 previa Sentry (erros), PostHog (eventos e flags) e Firebase (push). O dono
perguntou por que usar Firebase se o backend é Supabase. A resposta: só para entregar
push. No Android, a única forma de acordar o app com uma notificação é o Firebase Cloud
Messaging; no iPhone é o APNs, ao qual o FCM também faz ponte. O Supabase dispara o push
por uma Edge Function, mas não entrega no aparelho. Hoje nenhuma tela usa push.

## Decisão

**Pacotes.** `sentry_flutter` 10.4 e `posthog_flutter` 5.61, no `apps/cliente`.

**Configuração.** Chaves no `config/<flavor>.json`, ao lado das do Supabase:

| Chave | O que faz |
|---|---|
| `SENTRY_DSN` | endereço do projeto no Sentry |
| `POSTHOG_KEY` | chave do projeto no PostHog |
| `POSTHOG_HOST` | instância do PostHog (padrão: nuvem nos EUA) |
| `SENTRY_TEST_EVENT` | `true` manda uma mensagem de teste ao Sentry quando o app abre |

- As duas chaves são públicas por natureza: vão dentro do app.
- **Valor vazio desliga o serviço.** Um build sem as chaves roda normalmente, o que vale
  para os testes, para o CI e para quem ainda não criou as contas.

**Sentry.**
- Liga antes de tudo no `bootstrap`, para pegar também erro na hora de abrir o app.
- O ambiente (`environment`) é o flavor.
- Sem dado pessoal: `sendDefaultPii = false`, sem captura de tela e sem árvore de
  componentes.
- 10% das telas e chamadas medidas, para caber na cota gratuita.

**PostHog.**
- Perfil de pessoa só depois do login (`identifiedOnly`), identificado pelo ID da conta,
  nunca por nome, e-mail ou celular.
- Sem gravação de sessão. Registra só os eventos de abrir e fechar o app; os eventos de
  produto entram com as specs.
- Desligado na prévia web, que exigiria o script do PostHog no `index.html`.
- Início automático desligado no Android e no iPhone (`AUTO_INIT = false`): o app
  configura pelo Dart.
- As telas usam a interface `Analytics` (`track` e `isFeatureEnabled`), registrada no
  get_it. Sem chave, ela vira `DisabledAnalytics`: não registra nada e toda flag fica
  desligada.

**Firebase.** Sai do bloco 10 e entra na spec de notificações, junto com a decisão de
quais avisos vão por push, por WhatsApp e por e-mail. Assim não é preciso criar agora um
projeto Firebase com três apps Android (um por flavor) e os arquivos de configuração de
cada um.

## Alternativas

- **Ligar o Firebase agora, sem uso:** pede três `google-services.json` e o
  `GoogleService-Info.plist`, mais configuração no CI, tudo parado até a spec de
  notificações.
- **Push sem Firebase (OneSignal e similares):** no Android eles também passam pelo FCM;
  só acrescentam outro serviço e outro painel.
- **Logs e eventos no próprio Supabase:** sem agrupamento de erros, rastreio de pilha,
  funil nem flags, e tudo isso teria que ser construído.

## Consequências

- O bloco 10 fica pronto quando um erro de teste chega ao Sentry a partir do app em
  `dev`. Para isso, o dono cria as contas, preenche o `dev.json` e liga
  `SENTRY_TEST_EVENT` uma vez.
- Evento de produto novo segue a regra: nome de ação (`booking_confirmed`), propriedades
  sem dado pessoal.
- Antes do primeiro release: mandar os símbolos de ofuscação ao Sentry e revisar as
  cotas gratuitas.
