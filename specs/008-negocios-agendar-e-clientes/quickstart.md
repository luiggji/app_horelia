# Quickstart: como provar marcar pelo salão e ficha da cliente

Roteiro de validação da spec 008: o que rodar, onde e o que esperar. As regras estão em
[data-model.md](data-model.md) e [contracts/](contracts/); aqui só os passos.

## 1. Pré-requisitos

- Specs 001 a 007 na base, as migrations da spec 009 (se a ordem sugerida for seguida) e as
  desta spec depois delas ([plan.md](plan.md#ordem-das-migrations)).
- Node 22.12+ e `npm install` na raiz; Flutter do `.fvmrc`, `melos bootstrap`,
  `melos run gen`; Deno 2 para as functions.
- Docker para a pilha local. Na sessão do Claude: `dockerd` e
  `SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io`. Sem Docker, a prova do banco fica com o CI, e
  isso é avisado no relatório (`CLAUDE.md`, seção 5).

## 2. Banco local

```bash
npx supabase db start
npx supabase db reset                 # migrations até a 008 e o seed
npx supabase test db                  # pgTAP: 170 a 178 e os ampliados
npx supabase db lint --schema public,private --fail-on error
supabase/tests/fixtures/generate.sh   # respostas de exemplo das funções novas
supabase/tests/concurrency/run.sh     # cenários 19 a 28
psql "$DB_URL" -f supabase/tests/bench/measure_clients.psql   # SC-003 e SC-004
```

Esperado: tudo verde; na medição, `list_salon_clients` com 5.000 fichas abaixo de 1 s no
percentil 95, `get_salon_client` com 200 agendamentos abaixo de 1,5 s, marcar e encaixar abaixo
de 2 s. O seed ganha, só no banco local, no Studio Bela Flor: a Dona Cida sem conta com 6
atendimentos e um horário futuro marcado pelo salão; a Lívia com conta e uma ficha sem conta
com o mesmo celular (para a junção); um encaixe fora da jornada; uma observação de exemplo.

## 3. O que cada arquivo pgTAP prova

O detalhe está em [policies.md](contracts/policies.md#o-que-o-pgtap-prova). Em uma linha:

| Arquivo | Prova |
|---|---|
| `170_clients_without_account` | a ficha sem conta não quebra nenhuma peça da lista do [R3](research.md#r3-tudo-o-que-lê-a-conta-da-cliente-e-o-que-muda) |
| `171_client_records` | lista, busca, papéis, nada revela conta (SC-006) |
| `172_client_notes` | observação, conflito, texto fora do histórico |
| `173_salon_booking` | marcar pelos livres, por papel, pedido repetido |
| `174_fit_in` | o que o encaixe pula e o que nunca pula; horário de verão |
| `175_salon_reschedule` | remarcar pelo salão, os dois ou nada, um registro (SC-007) |
| `176_salon_notices` | quem recebe o quê; quem faz não recebe |
| `177_client_account_effects` | exclusão, resumo, cópia e apagamento (SC-008) |
| `178_client_merge` | junção do começo ao fim |

## 4. Disputa de horário (SC-002)

`supabase/tests/concurrency/run.sh` ganha dez cenários, cada um com dez sessões ao mesmo tempo
e exatamente um vencedor (ou exatamente uma ficha):

| Cenário | O que disputa |
|---|---|
| `19_salon_vs_client_same_slot` | a recepção e a cliente no app, o mesmo horário da Juliana |
| `20_two_reception_same_slot` | duas pessoas do salão, o mesmo horário |
| `21_fit_in_vs_block` | encaixe contra um bloqueio e contra uma folga gravados no mesmo instante |
| `22_salon_reschedule_vs_app_booking` | a remarcação pelo salão e uma marcação do app no horário novo |
| `23_fit_in_vs_closing` | encaixe enquanto a dona encerra o salão: ou o encaixe entra e é cancelado pelo encerramento, ou é recusado |
| `24_fit_in_vs_deactivation` | encaixe enquanto a profissional é desativada: recusado, ou fica marcado e aparece com a marca da 005 (Q5) |
| `25_same_salon_request` | o mesmo pedido do salão dez vezes: um agendamento |
| `26_two_salons_same_professional` | encaixe no salão A e marcação no salão B, a mesma profissional com conta |
| `27_merge_vs_booking` | a cliente aceita a junção enquanto o salão marca para a ficha sem conta: ou a marcação entra antes e a junção a leva para a ficha da conta, ou espera e é recusada com `client_unavailable`; nunca fica um horário numa ficha juntada |
| `28_create_client_same_phone` | dez "Cliente nova" com o mesmo celular: uma ficha |

## 5. Ponta a ponta

| Cenário | Onde | Passos |
|---|---|---|
| E60 | Negócios no Chrome | a recepção acha a Lívia, marca uma manicure às 14h, vê na agenda; marca de novo por cima e recebe "horário indisponível" com os mais próximos |
| E61 | Negócios no Chrome | "Cliente nova" para a Dona Cida, encaixe às 8h30 de sábado com a confirmação de fora da jornada, recado interno; a agenda mostra "Encaixe" e "sem app" |
| E62 | app da cliente (Patrol) + Negócios | o salão marca e remarca para a Lívia; o app mostra "Marcado pelo salão" e o horário novo, e o aviso chega na lista |
| E63 | app da cliente (Patrol) + Negócios | a recepção pede a junção; a cliente abre a CLI-47 pelo aviso, aceita, e os horários da ficha sem conta aparecem em Agendamentos |

`bash tools/e2e/run.sh E6` roda os quatro, como o CI (`e2e.yml`).

## 6. À mão, na pilha local

1. Entrar no Negócios como a dona do Studio Bela Flor; abrir **Clientes**; buscar "cida",
   "Cída" e "9876"; abrir a ficha; escrever a observação; abrir em outra aba, mudar a
   observação, voltar e salvar: aparece "mudou esta observação enquanto você escrevia".
2. Na agenda, **Marcar** para a Dona Cida um serviço com "Sem preferência"; depois um encaixe
   às 8h30 de sábado (pede a confirmação); depois um encaixe por cima de um bloqueio (recusa
   mostrando o bloqueio); depois no passado (recusa).
3. Abrir o horário marcado e **Remarcar** para outra profissional no mesmo horário; conferir o
   histórico do horário (um registro, com as profissionais).
4. Entrar como a profissional (Juliana): a lista só tem as clientes dela; "Corrigir", "Juntar" e
   "Apagar" não aparecem; marcar só na própria agenda.
5. Entrar no app da cliente como a Lívia (prévia web ou emulador): o horário marcado pelo salão
   está em Próximos com a etiqueta; o aviso está na lista; cancelar funciona como qualquer
   horário.
6. Na ficha sem conta com o celular da Lívia, **Juntar**; no app da Lívia, abrir o aviso e
   aceitar; na ficha, "Pode ser a mesma cliente" some e o histórico fica numa ficha só.
7. Como dona, **Apagar dados da cliente** numa ficha sem conta com um horário futuro: a tela
   mostra "1 horário futuro será cancelado"; depois, a ficha não aparece na lista e o
   atendimento antigo fica sem nome na agenda.
8. No SQL local, excluir a conta da Lívia (`private.erase_account`): a observação dela some, os
   futuros marcados pelo salão são cancelados, o resumo da exclusão os contava, e a cópia dos
   dados gerada antes tinha `salon_records` com a observação.

## 7. Na nuvem (staging)

O Claude nunca aplica migration nem publica function na nuvem (`CLAUDE.md`, seção 5). Depois do
"pode enviar" do dono e do CI verde na `main`:

1. O `main.yml` aplica as migrations e publica a `dispatch-notifications` no projeto único
   (ADR-0021); conferir no painel do Supabase que as nove migrations entraram.
2. O dono abre o Negócios publicado (ADR-0031) com a conta de dona de um salão de teste e repete
   os passos 1 a 4 da seção 6.
3. Com o app `stg` no celular (Android, push da 006 ligado), o salão marca e remarca para a conta
   de teste do dono: o push chega com o app fechado e abre o horário; o e-mail chega com "Ver no
   app".
4. Junção com a conta de teste: o push abre a CLI-47; aceitar; os horários aparecem.
5. Anotar o resultado na tabela de `docs/engineering/bancada-no-celular.md`.
