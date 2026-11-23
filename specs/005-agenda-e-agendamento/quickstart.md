# Quickstart: como provar a agenda de verdade

Roteiro de validação da spec 005: o que rodar, onde e o que esperar. Os detalhes de cada
regra estão em [data-model.md](data-model.md) e [contracts/](contracts/); aqui só os passos.

## 1. Pré-requisitos

- Specs 001, 003 e 004 implementadas na base (migrations e seed).
- Node 22.12+ e `npm install` na raiz (CLI do Supabase 3.2.0 e `wrangler`, se a P6 seguir
  a recomendação).
- Flutter do `.fvmrc`, `melos bootstrap`, `melos run gen`.
- Docker para a pilha local. Na sessão do Claude: `dockerd` e
  `SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io`. Sem Docker, a prova do banco fica com o CI,
  e isso é avisado no relatório (`CLAUDE.md`, seção 5).

## 2. Banco local

```bash
npx supabase db start
npx supabase db reset                 # migrations das specs 001, 003, 004 e 005, mais o seed
npx supabase test db                  # pgTAP, incluindo as guardas de 000_foundation
npx supabase db lint --schema public,private --fail-on error
```

Esperado: tudo verde. O seed ganha, nos salões fictícios da 004, regras da agenda (padrões
da Q8), uma cliente de teste com dois agendamentos (um dentro e outro fora do prazo) e uma
entrada na lista de espera, só no banco local.

## 3. O que cada arquivo pgTAP prova

| Arquivo | Prova |
|---|---|
| `120_booking_rules` | padrões da Q8 em salão novo e nos antigos; só dona e admin mudam; histórico com antes e depois; a regra nova não muda agendamento marcado |
| `121_agenda_blocks` | exclusão (sobreposição recusada, encostar aceito); dono da agenda com e sem login; re-chaveamento e ligação recusada; espelho das ausências da 004 e a recusa por cima de agendamento (Q5); bloqueio no passado; guarda de salão encerrado |
| `122_availability` | a tabela de casos do SC-002 (jornada, pausa, compromissos, sequência, "sem preferência", antecedência, horizonte, feriado, fechamento, limpeza, outro salão da mesma profissional, meia-noite); calendário do mês; mais próximos; salão fora de `approved` sem horário; convidada vê o mesmo sem dado de ninguém |
| `123_booking` | marcar com cada recusa (`slot_unavailable`, limite, sobreposição, recado, cadastro incompleto, salão indisponível, serviço ou profissional que saiu); pedido repetido devolve o mesmo; ficha criada no primeiro; valores congelados; "sem preferência" escolhe a menos ocupada; entrada da lista atendida |
| `124_reschedule_cancel` | remarcar dentro do prazo duas vezes, fora do prazo uma vez, terceira recusada; `reschedule_notice_passed`; cancelar dentro e fora do prazo; idempotência; lembrete refeito |
| `125_status_machine` | cada par da tabela aceito e cada par fora dela recusado; colunas congeladas; tempos (antes do início, tolerância, 7 dias); papéis |
| `126_salon_agenda` | o que dona, gerência e profissional veem; "ocupado" do outro salão sem detalhe; bloquear, liberar, cancelar com motivo, concluir, faltou, corrigir; ações permitidas calculadas |
| `127_waitlist` | entrar (uma por dia, de novo atualiza), sair, vencer no fim do dia, atendida ao marcar; rodada: todas na mesma hora, sem reservar, vagas juntas viram um aviso, a profissional escolhida, silêncio e mesmo dia |
| `128_notifications` | cada aviso da tabela do data-model, no momento certo e com o conteúdo mínimo; nenhum para horário cancelado ou mudado; lembrete pela Q8 (antecedência passada, silêncio, as duas saídas no passado); canais ligados; teto diário; `claim` e `finish` só para `service_role` |
| `129_realtime_authorization` | `can_listen_topic` e a política de `realtime.messages` para cada tópico e cada papel; payload sem dado pessoal |
| `130_time_zones` | salões de teste em `America/Santiago` e `America/New_York`: hora que não existe não é oferecida, hora repetida vale a primeira, dia de 23 e 25 h com os horários certos; cliente em outro fuso não muda nada (o cálculo nunca lê o fuso da sessão) |
| `131_account_and_closing` | conta excluída (horários futuros cancelados, salão avisado, lista e avisos tirados, recado apagado, atendimentos feitos sem nome); salão suspenso e encerrado (Q6) |
| `132_jobs` | fechamento automático no fim do dia seguinte pelo fim do horário; aviso das 21h; limpeza dos envios; tarefas sem rodar duas vezes |
| `060_audit_log` (ampliado) | cada ação desta spec gera exatamente um registro, com a condição certa (`client`, `owner`, `manager`, `professional`, `system`, `platform_admin`) |
| `070_isolation` (ampliado) | a tabela de [policies.md](contracts/policies.md#o-que-os-testes-de-isolamento-provam-seções-novas-de-070_isolation) |

## 4. Disputa de horário (SC-001)

```bash
supabase/tests/concurrency/run.sh     # usa a pilha local; recusa rodar contra outro host
```

O roteiro cria o cenário, abre 10 sessões `psql` ao mesmo tempo (cada uma com o papel e as
claims de uma pessoa, como a API) e confere o resultado. Esperado, em cada combinação:

| Combinação | Esperado |
|---|---|
| 10 clientes no mesmo horário da Ana | 1 agendamento; 9 `slot_unavailable` |
| cliente e bloqueio do salão no mesmo intervalo | 1 dos dois; o outro recusado |
| a Ana em dois salões, clientes em cada um | 1 agendamento |
| remarcar para as 16h e marcar as 16h | 1 fica com as 16h; quem remarcava continua no horário antigo |
| aviso da lista de espera e cliente comum | 1 agendamento |
| a mesma cliente, dois aparelhos, dois salões, horários sobrepostos | 1 agendamento; o outro `client_overlap` |
| o mesmo pedido (mesmo `request_id`) 10 vezes | 1 agendamento; 10 respostas iguais |

Roda também no job Supabase do CI, depois do pgTAP.

## 5. Desempenho

```bash
supabase/tests/bench/run.sh           # só local, sob demanda
```

Gera 25 salões, 10 profissionais cada, jornadas das 9h às 19h com almoço e 60 dias com 60%
da agenda ocupada (CHK023), e mede com `explain analyze`, 100 vezes cada:

| Medida | Meta (p95) |
|---|---|
| horários de um dia, um serviço e "sem preferência" com dois | < 1 s |
| calendário do mês | < 1,5 s |
| próximo horário de 20 cartões | < 1,5 s |
| marcar, remarcar, cancelar | < 2 s |

Fora da meta: plano B do research (R4 e R19) e nova medição antes de seguir.

## 6. App da cliente com a agenda real

```bash
cd apps/cliente
cp config/dev.example.json config/dev.json      # endereço da pilha local ou do projeto da nuvem
flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/dev.json
```

Com a chave de dados reais ligada (Q12 da 004), num salão do seed:

1. Como convidada: abrir o salão, escolher serviço e "sem preferência", ver o mês e os
   horários; confirmar pede para entrar e volta à revisão (regra 16).
2. Entrar, confirmar: "Horário marcado" com o nome de quem atende; o horário sumiu dos
   livres; o aviso "Horário confirmado" está na lista.
3. Agendamentos: cancelar dentro do prazo; marcar outro e remarcar; trocar o lembrete.
4. Modo avião na revisão: estado sem internet, nada marcado, escolhas mantidas (FR-032).
5. Lista de espera num dia lotado; liberar um horário pelo salão (seção 7): o aviso chega
   em até 2 min; "Quero a vaga" abre no dia.

## 7. Agenda do salão na web

```bash
cd apps/negocios
cp config/dev.example.json config/dev.json
flutter run -d chrome -t lib/main_dev.dart --dart-define-from-file=config/dev.json
```

Entrar com o e-mail da dona do seed (o código chega no servidor de e-mail de teste da pilha
local, porta 54324); escolher o salão; ver o dia por profissional. Com o app da cliente ao
lado: marcar no app e ver aparecer na web em até 5 s; cancelar pela web com motivo e ver
"Cancelado pelo salão" no app em até 5 s; bloquear e liberar um horário; concluir e marcar
"faltou" (recusado antes da tolerância).

## 8. Na nuvem

1. O orquestrador leva a cadeia para a `main` só com tudo verde no local; o CI aplica as
   migrations e publica a `dispatch-notifications` (jobs da spec 003). O Claude nunca
   aplica nem publica.
2. O dono desliga "Allow public access" em Realtime → Settings do projeto.
3. Antes do domínio, só a lista do app funciona. Depois do domínio confirmado no Resend,
   o dono cadastra os segredos da function e os dois do Vault
   ([avisos-e-tarefas.md](contracts/avisos-e-tarefas.md#edge-function-dispatch-notifications))
   e liga o canal no SQL Editor:

   ```sql
   select private.set_notification_channel('email', true, 80);
   ```

4. A web do Negócios sai pelo job `negocios-web` do `main.yml` (P6), com o `stg.json` do
   Environment `staging`.
5. Toda semana do beta, no SQL Editor: `select * from private.agenda_consistency_report(<segunda-feira>)`
   (esperado: nenhuma linha, SC-012) e `select * from private.attendance_metrics_all(<ano>, <mês>)`
   (SC-011).

## 9. Ponta a ponta (CI, `e2e.yml` da spec 003)

| Cenário | Onde | Prova |
|---|---|---|
| E20 marcar | Android (Patrol) | convidada → entrar → confirmar → "Horário marcado" → Agendamentos |
| E21 cancelar e remarcar | Android | dentro e fora do prazo, com os avisos |
| E22 lista de espera | Android | entrar; vaga aberta por chamada direta ao banco; aviso; "Quero a vaga"; marcado |
| E23 sem internet | Android | modo avião na confirmação: nada marcado, escolhas mantidas |
| E24 cruzado, cliente → salão | Android e Chrome | a web da agenda aberta (`flutter drive` no Chrome); o Patrol marca; a web mostra o horário em até 5 s |
| E25 cruzado, salão → cliente | Chrome e Android | a web cancela com motivo; o app mostra "Cancelado pelo salão" em até 5 s |

Plano B, se E24 e E25 ficarem instáveis com os dois juntos: cada lado sozinho, com o outro
feito por chamada direta às funções do banco (research R24). Roda sob demanda e antes de
cada release (P8 da spec 003).

## 10. Roteiro do dono nos aparelhos

1. Celular com o app `stg` e o computador com a agenda na web, os dois abertos: marcar,
   cancelar pelo salão, confirmar presença; cronometrar (meta: até 5 s).
2. A mesma conta em dois celulares: cancelar num, ver no outro.
3. Fechar o app, cancelar pela web, abrir o app: a situação nova já aparece.
4. Celular em outro fuso (ajuste manual do aparelho): as horas continuam as do salão.
5. Com o e-mail ligado: conferir os e-mails de confirmação, lembrete e cancelamento na
   caixa de entrada, e o do salão no contato do salão-piloto.
