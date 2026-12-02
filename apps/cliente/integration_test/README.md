# Testes de ponta a ponta (Patrol)

Os cenários das specs 003 (E1 a E11) e 005 (E20 a E25), no emulador Android, contra a
pilha local do Supabase com o seed. Rodam no CI pelo `.github/workflows/e2e.yml` (manual,
pela aba Actions, sob demanda e antes de cada release). A web do Negócios (E24 e E25) fica em
`apps/negocios/integration_test/`.

| Arquivo | Cenário |
|---|---|
| `e1_guest_test.dart` a `e11_data_copy_test.dart` | E1 a E11 do `quickstart.md` da spec 003 (o E5 está pulado, ver abaixo) |
| `agenda/e20_book_test.dart` a `agenda/e23_offline_test.dart` | E20 a E23 da spec 005 |
| `agenda/e24_e25_cross_test.dart` | lado Android do E24 e do E25, em par com o Chrome |

## Como os testes falam com a pilha

O teste roda dentro do app, então não abre conexão com o banco nem lê o Mailpit. Quem faz
isso é o `tools/e2e/bridge.dart`, um servidor pequeno no computador (porta 54399), que só
aceita a pilha local:

- SQL como `postgres` (contar contas, abrir uma vaga, excluir uma conta "por fora");
- o código de 6 dígitos do e-mail mais novo de um endereço, no Mailpit;
- os sinais entre o Android e o Chrome no E24 e no E25.

O app recebe só a chave publicável da pilha local. A chave secreta não entra em build.

"Fechar e reabrir o app" (E1, E3, E4, E6) é o `restartApp` de `support/app.dart`: a
árvore de telas, as dependências e o cliente do Supabase começam do zero, e só fica o que o
app guarda no aparelho. O processo é o mesmo, porque o teste do Patrol roda dentro dele.
Cada teste começa com o app recém-instalado (orquestrador com `clearPackageData`).

## Isolamento entre os cenários

Os cenários rodam um depois do outro na mesma pilha, sem `db reset` entre eles. Por isso
cada um cria o que usa:

- **Conta**: cada cenário cria a sua (`newEmail()`, `e2e-<aleatório>@example.test`). Só o
  E5 entra com a conta do seed, sem agendar.
- **Dias da agenda**: os cenários que marcam ou bloqueiam horário com a Marina (E20 a E25)
  olham cada um uma janela de dias própria (`AgendaWindow` em `support/agenda.dart`: E20 a
  partir de 2 dias, E21 de 6, E22 de 10, E23 de 14, E24 e E25 de 18; o lado web do E24 usa
  a mesma janela) e, dentro dela, só dias em que a agenda dela está vazia
  (`freeDays`). Assim nenhum cenário pega um dia que outro marcou ou bloqueou, na mesma
  execução ou numa anterior. Os dias são do fuso do salão (`America/Sao_Paulo`), nunca do
  aparelho nem da sessão, e valem a qualquer hora, das 21h às 8h incluídas.
- **Horário de hoje**: o E21 escreve o agendamento "daqui a umas 3 horas" na primeira hora
  inteira, de 3 a 12 horas adiante, em que a agenda da Marina está vazia.
- **Bloqueio**: o E22 libera no fim o bloqueio do dia, mesmo quando falha (`addTearDown`).

## Tempo de cada cenário

O `tools/e2e/run.sh` vigia o Patrol: cada cenário tem `E2E_SCENARIO_MINUTES` (8 minutos) a
partir do momento em que começa, e o build antes do primeiro tem `E2E_BUILD_MINUTES` (20).
Se um cenário passa disso, o log diz `e2e: TIMEOUT in <cenário>`, o Patrol é parado e os
cenários que ainda não tinham começado rodam de novo (com mais um build). A web do E24 e do
E25 tem 30 minutos. No fim, o script lista os cenários que estouraram o tempo e o resumo de
todos.

## Cenários fora por enquanto

- **E5** fica com `skip: true` até a spec 007 (favoritos e avaliações) refazer os
  favoritos: hoje o coração não volta marcado depois de entrar.

## Rodar à mão

Precisa de Docker, de um emulador Android ligado e do `patrol_cli` 4.10.0
(`dart pub global activate patrol_cli 4.10.0`). Na raiz do repositório:

1. `npx supabase start` (aplica as migrations e o seed);
2. `dart run tools/e2e/bridge.dart` num terminal à parte;
3. `config/e2e.json` nos dois apps, como o passo "Write config/e2e.json" do `e2e.yml`:
   o `SUPABASE_URL` e o `E2E_BRIDGE_URL` com `10.0.2.2` no app da cliente e
   `127.0.0.1` no Negócios, a chave publicável do `npx supabase status` e
   `HORELIA_REAL_DATA: true`;
4. um cenário, direto no Patrol: `cd apps/cliente && patrol test --flavor dev --dart-define-from-file=config/e2e.json --target integration_test/e1_guest_test.dart`;
5. um cenário com o vigia de tempo e o resumo: `bash tools/e2e/run.sh e4_saved_session`
   (roda os arquivos cujo nome contém o filtro; `e24_e25` roda o par com o Chrome);
6. tudo, como o CI: `bash tools/e2e/run.sh`.

O Chrome do E24 e do E25 precisa de um `chromedriver` da mesma versão principal dele
(`CHROMEWEBDRIVER` aponta a pasta). O CanvasKit vem do próprio Flutter
(`--no-web-resources-cdn`), então o navegador não precisa alcançar o gstatic.

Com `"E2E_CROSS": "solo"` no `config/e2e.json`, o E24 e o E25 rodam cada lado sozinho, com
o outro lado feito por chamada direta ao banco (plano B da research R24 da spec 005).
