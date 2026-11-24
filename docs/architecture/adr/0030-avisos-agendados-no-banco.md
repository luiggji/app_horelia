# ADR-0030: Avisos agendados no banco, canais em ordem

- Status: aceito
- Data: 24/11/2026
- Origem: plano da spec 005 (agenda e agendamento), decisões R14 a R17 do `research.md`,
  aprovado pelo dono em 24/11/2026
- Reaproveita: ADR-0027 da spec 003 (`pg_net`, Vault e o padrão do `account-cleanup`)

## Contexto

Lembretes, confirmações, vagas da lista de espera e avisos ao salão precisam sair uma vez
só, na hora certa, sem depender do canal, com o registro de cada envio (FR-046 a FR-050).
Hoje só existe a lista de avisos do app; o e-mail depende do domínio confirmado no Resend;
WhatsApp e push vêm depois (Q2). O plano gratuito do Resend tem 100 e-mails por dia,
divididos com os códigos de entrada da spec 003.

## Decisão

**Um aviso, uma linha.** `notifications` guarda cada aviso uma vez, sem depender do canal:
para quem (cliente ou salão), de que tipo, sobre qual agendamento ou entrada da lista de
espera, **quando deve sair** (`deliver_at`) e a situação (`scheduled`, `delivered`,
`cancelled`). A chave única `dedupe_key` impede aviso repetido.

**Os triggers da agenda criam, cancelam e refazem.** Os avisos nascem de triggers em
`appointments` e `waitlist_entries`; as funções da agenda não sabem de aviso nenhum.
Cancelar ou remarcar cancela o que estava agendado e agenda o novo na mesma transação
(FR-047).

**Canal 1, a lista do app** (CLI-51). O aviso que já pode sair (o "Horário confirmado") é
entregue na mesma transação. O agendado para depois (lembrete, vaga no silêncio) é marcado
como entregue por uma tarefa do `pg_cron` a cada minuto, quando vence. Nos dois casos, o
título e o texto em pt-BR saem de `private.notification_text`, e vai o sinal para o tópico
da cliente (ADR-0029). Não precisa de Edge Function nem de chave.

**Canais de fora** (e-mail agora; WhatsApp e push depois). Para cada aviso entregue e cada
canal ligado, uma linha em `notification_deliveries`: situação, tentativas, próxima
tentativa, id do provedor e o código curto do erro, sem endereço nem texto. A Edge
Function `dispatch-notifications` pega as pendentes por `claim_notification_deliveries`
(só `service_role`, `for update skip locked`), monta o e-mail e grava o resultado por
`finish_notification_delivery`.

**Quem acorda a function.** A tarefa do minuto chama por `pg_net` só quando há envio
pendente, com o endereço e o segredo no Vault (o padrão do `account-cleanup`, ADR-0027).
Falha de um envio volta com espera crescente (1, 2, 4, 8 e 16 minutos) e vira `failed` na
sexta tentativa, sem segurar os outros canais (FR-050).

**E-mail pela API HTTP do Resend**, sem SDK, com o id do envio como chave de idempotência
do Resend: uma repetição nunca manda dois e-mails.

**Teto diário de 80 e-mails.** `private.notification_channels.daily_cap` (padrão 80) guarda
folga para os códigos de entrada, que dividem os 100 por dia do plano gratuito. Passou do
teto, o envio fica `skipped` com o código `daily_cap`, e o aviso continua na lista do app.
Os canais ligados ficam nessa mesma tabela privada, que o dono muda por um comando
documentado no `supabase/README.md`.

**Fila `pgmq` só para as vagas.** As vagas abertas da lista de espera entram na fila
`agenda_openings` (salão, dia local ou "todos os dias", motivo) por triggers; uma rodada a
cada minuto lê a fila, agrupa por salão e dia e avisa as entradas que servem (research
R16). A fila tira o cálculo pesado da transação de quem cancelou e repete sozinha se a
tarefa falhar.

**Por que a fila não serve para os envios.** O FR-050 pede o registro de cada envio, então
a tabela de envios existe de qualquer jeito; uma fila ao lado guardaria o mesmo estado duas
vezes (o mesmo raciocínio do R7 da spec 003).

**Retenção.** O registro de envio é guardado por 90 dias e depois apagado por uma tarefa
diária.

## Alternativas

- **Uma tarefa do `pg_cron` por lembrete:** milhares de tarefas, difíceis de cancelar.
- **A Edge Function decidir quando cada lembrete sai:** a regra sairia do banco.
- **`pgmq` também para os envios:** o estado ficaria em dobro, na fila e no registro.
- **Lembrete agendado no aparelho:** dependência nova, e erra quando o salão cancela com o
  app fechado.
- **SDK do Resend:** um pacote a mais para uma chamada HTTP.

## Consequências

- WhatsApp e push entram como canais novos na mesma tabela, sem mudar a agenda.
- Os textos da lista do app ficam numa função do banco e mudam por migration; os modelos
  de e-mail ficam em `supabase/functions/dispatch-notifications/templates/`.
- Nenhum aviso leva o recado, dado de outra cliente ou o motivo interno do salão (FR-049).
- O dono acompanha o volume diário do Resend e sobe de plano perto de 25 agendamentos por
  dia.
- O pgTAP prova a criação, o cancelamento e a refação de cada aviso, a `dedupe_key`, o
  teto diário e a espera crescente; o `deno test` prova a function.
