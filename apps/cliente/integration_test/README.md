# Testes de ponta a ponta (Patrol)

Os cenários das specs 003 (E1 a E11), 004 (E26 e E27), 005 (E20 a E25), 007 (E40 a E44) e
008 (E62 e E63), no emulador Android, contra a pilha local do Supabase com o seed. Rodam no CI
pelo `.github/workflows/e2e.yml` (manual, pela aba Actions, sob demanda e antes de cada
release). A web do Negócios (E24, E25, E44, E50 a E53, E60 a E63 e E70 a E74) fica em
`apps/negocios/integration_test/`.

| Arquivo | Cenário |
|---|---|
| `e1_guest_test.dart` a `e11_data_copy_test.dart` | E1 a E11 do `quickstart.md` da spec 003 (o E5 voltou com os favoritos da spec 007) |
| `catalog/e26_discover_with_location_test.dart` e `catalog/e27_discover_without_location_test.dart` | E26 e E27 da spec 004 (T078): o Descobrir com a planilha de exemplo, com a localização permitida e negada |
| `agenda/e20_book_test.dart` a `agenda/e23_offline_test.dart` | E20 a E23 da spec 005 |
| `agenda/e24_e25_cross_test.dart` | lado Android do E24 e do E25, em par com o Chrome |
| `reviews/e40_favorites_two_devices_test.dart` a `reviews/e43_review_bad_links_test.dart` | E40 a E43 da spec 007 (favoritos e avaliações; o E42 ainda sem a foto, ver abaixo) |
| `reviews/e44_reply_cross_test.dart` | lado Android do E44 (resposta do salão), em par com o Chrome |
| `agenda/e62_booked_by_salon_test.dart` | lado Android do E62 da spec 008 (T100): o salão marca e remarca para a Lívia; "Marcado pelo salão", o horário novo em até 5 s e os dois avisos na lista |
| `agenda/e63_merge_request_test.dart` | lado Android do E63 da spec 008 (T101): a Lívia aceita juntar a ficha de papel, e o horário dela aparece em Agendamentos |

Do lado do Negócios, no Chrome (`apps/negocios/integration_test/`), a spec 008 tem o E60
(`e60_book_for_client_test.dart`: a recepção acha a Lívia, marca uma manicure às 14h com a
Carla, vê na agenda com "Pelo salão" e, ao marcar de novo num horário que acabou de ser
ocupado, recebe "horário indisponível" com os mais próximos), o E61
(`e61_fit_in_new_client_test.dart`: "Cliente nova" para a Dona Cida, encaixe às 8h30 de
sábado com a confirmação de fora da jornada e o recado interno; a agenda mostra "Encaixe" e
"Sem app") e o lado web do E62 e do E63 (`e62_book_and_move_test.dart` e
`e63_merge_request_test.dart`).

A spec 010 (acesso e publicação) tem cinco cenários só do Negócios, no Chrome e sem o
emulador (`bash tools/e2e/run.sh E7`; `E72` roda um só):

| Arquivo | Cenário | O que prova |
|---|---|---|
| `e70_owner_invitation_test.dart` | E70 (US-100 a US-102) | a Horélia abre um rascunho e convida a dona por e-mail; ela entra pelo botão do e-mail (código no Mailpit), aceita como "Dona", aceita os termos em nome do salão, preenche os dados nos primeiros passos e manda o salão para análise (`pending_review`, com o aviso na caixa da Horélia) |
| `e71_team_access_test.dart` | E71 (US-103) | a dona convida a gerência por e-mail e uma profissional nova por link; a gerente entra pelo convite; a profissional abre o link e espera; a dona vê o nome e o e-mail de quem aceitou o link ao lado do cadastro, confirma, troca o papel e tira o acesso; a gerente com a agenda aberta sai do salão com o aviso quando a aba volta para a frente |
| `e72_second_step_test.dart` | E72 (US-104) | "Este é o computador do salão" (a sessão só na aba e as 8 horas no banco), o segundo passo criado com o código do app autenticador (calculado no teste), os 10 códigos de recuperação, a nova aba e a aba reaberta pedindo a entrada, e o código de recuperação gasto |
| `e73_new_version_test.dart` | E73 (US-107) | com o build 7 (`--dart-define=NEGOCIOS_BUILD=7`, só neste cenário), o `version.json` responde o build 8: a faixa da versão nova aparece, nada recarrega sozinho, e "Atualizar" volta para a mesma tela com o que ela digitou |
| `e74_browser_notices_test.dart` | E74 (US-107) | a dona liga os avisos do navegador; a cliente do seed marca pelo app; o aviso não aparece com a agenda aberta e aparece com "Avisos" na tela, com o dia, a hora e o serviço, sem nome |

E mais um no emulador, o E75 (US7, SC-010), em `e75_turnstile_test.dart`: com a chave de
teste do Turnstile que sempre falha, a tela diz que não deu para confirmar e nenhum código é
pedido (nada chega ao Mailpit); com a que sempre passa, ela entra como antes. Roda por último
e sozinho (`bash tools/e2e/run.sh E75`, ou dentro do `E7`), porque os outros cenários pedem o
código sem token. O `run.sh` reinicia a pilha com `SUPABASE_AUTH_CAPTCHA_ENABLED=true` (a
chave secreta de teste do `config.toml`, que sempre passa; nunca uma chave real), serve a
pasta `apps/negocios/web` em `127.0.0.1:54398` (o emulador chega em
`localhost:54398/turnstile.html` pelo `adb reverse`, o `TURNSTILE_PAGE_URL` do
`config/e2e.json` do app da cliente; `localhost` é um contexto seguro para a WebView, e
`10.0.2.2` em http não é) e, no fim, reinicia a pilha sem o CAPTCHA. Os dados ficam. Precisa alcançar
`challenges.cloudflare.com`: o widget vem de lá, e o Auth pergunta ao Cloudflare se o token
vale.

O que eles precisam, além da pilha e da ponte:

- **Chrome e `chromedriver`** da mesma versão principal (`CHROMEWEBDRIVER` aponta a pasta),
  e o build com `--no-web-resources-cdn` (o `run.sh` já passa).
- **Mailpit** da pilha local: o código de entrada de cada conta nova sai de lá, pela ponte.
- **Edge Functions da pilha** (`npx supabase start` sem `-x edge-runtime`): o E72 chama a
  `second-step`. Numa máquina atrás de um proxy que troca o certificado, o edge runtime não
  confia nele e a função não sobe (`invalid peer certificate: UnknownIssuer`); aí, só na
  máquina, encha o cache do Deno do volume `supabase_edge_runtime_<projeto>` antes
  (`deno cache --frozen */index.ts` com o `DENO_DIR` do volume e o certificado do proxy).
  Com um Deno 2.2 ou mais novo na máquina, isso não basta: ele não grava o `registry.json`
  de cada pacote npm, e o edge runtime (Deno 2.1) continua indo ao registro. Grave-os à mão,
  um por pacote em `npm/registry.npmjs.org/<pacote>/` dentro do volume, com o `curl` e o
  certificado do proxy (`curl --cacert <certificado> https://registry.npmjs.org/<pacote>`,
  com a `/` de um pacote com escopo escrita `%2f`), e reinicie o contêiner
  `supabase_edge_runtime_<projeto>`. A função subiu quando responde com o JSON dela, e não
  com `InvalidWorkerCreation` no log do contêiner. Nada disso vai para o repositório.
- **Push falso** no E74: o `config/e2e.json` do Negócios precisa de uma
  `WEB_PUSH_VAPID_PUBLIC_KEY` qualquer (o `e2e.yml` gera uma por execução). O "Permitir" das
  notificações sai pelo `chromedriver`; a página assina com o `PushManager.subscribe`
  trocado, e a ponte entrega a mensagem ao service worker pelo DevTools. A cifra até o
  serviço de push de verdade é provada pelos testes da `dispatch-notifications`.
- **Limites do Auth**: o `e2e.yml` sobe os limites de e-mail e de código só no runner; à
  mão, faça o mesmo no `supabase/config.toml` local e não suba a mudança.
- Os interruptores do segundo passo (E72) e do canal `web_push` (E74), desligados no seed,
  são ligados pelo próprio cenário só enquanto ele roda. O E70, o E71 e o E72 criam contas,
  endereços e cadastros novos a cada execução; o E73 e o E74 entram com a dona do Salão
  Jasmim do seed.

## Como os testes falam com a pilha

O teste roda dentro do app, então não abre conexão com o banco nem lê o Mailpit. Quem faz
isso é o `tools/e2e/bridge.dart`, um servidor pequeno no computador (porta 54399), que só
aceita a pilha local:

- SQL como `postgres` (contar contas, abrir uma vaga, excluir uma conta "por fora");
- o código de 6 dígitos do e-mail mais novo de um endereço, no Mailpit;
- os sinais entre o Android e o Chrome no E24, no E25 e no E44;
- um atendimento passado de uma conta, já fechado pelo salão (`POST /visit`: "concluído",
  "faltou" ou ainda aberto, tantos dias atrás no fuso do salão, na primeira hora inteira
  livre da profissional), para as avaliações da spec 007;
- a planilha de exemplo da spec 004 (`POST /catalog/sample`): importada com a própria
  ferramenta (`tools/catalog_import`, `import --submit`), entrando como o admin do seed com o
  código que chega ao Mailpit, e depois aprovada e posta na busca pelas mesmas funções do
  banco que os comandos `approve` e `publish` chamam. Uma vez por execução do servidor; o
  `run.sh` pede antes dos cenários, fora do tempo de cada um.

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
- **Spec 008** (E60 a E63): a recepção é a dona do Studio Bela Flor, o único login do seed
  ali. Cada cenário olha uma janela de dias própria (`Window008` em
  `apps/negocios/integration_test/support/bela_flor.dart`: E60, E61 e E62 a partir de 20 dias,
  com a Carla ou com a Bia, e E63 a partir de 50) e, dentro dela, só dias em que a
  profissional e a Lívia não têm nada. A Dona Cida do E61 é uma ficha nova a cada execução
  (nome com a marca da execução e um celular aleatório), para nunca encontrar a do seed. O
  E63 usa a ficha de papel do seed enquanto ela não foi juntada; depois, uma ficha nova com o
  celular da Lívia (a junção apaga o celular da ficha juntada), com um horário a partir de 50
  dias, e cancela antes um pedido que uma execução anterior deixou aberto. O "horário
  indisponível" do E60 é um bloqueio da Carla escrito pela ponte entre a escolha e o "Marcar",
  e sai no fim (`addTearDown`). Os avisos da Lívia são entregues na hora pela ponte
  (`private.deliver_due_notifications`), como no E22.
- **Atendimentos passados** (E42 a E44): o `POST /visit` escreve cada um na primeira hora
  inteira, das 8h às 19h, em que a profissional não tem nada no dia; nada depende da hora
  em que o cenário roda.
- **Favoritos da conta do seed**: o E5 tira o Studio Bela Flor dos favoritos dela antes de
  começar. Os outros cenários de favoritos usam conta nova.
- **Planilha de exemplo** (E26 e E27): o seed já tem um Studio Bela Flor e um Espaço Dália
  na busca, com os mesmos nomes da planilha. Os cenários reconhecem os salões da planilha
  pelo que só ela tem: o Ateliê Íris na busca (o do seed fica fora dela) e a frase dele.
- **Localização** (E26): o Patrol põe o celular no centro de Santo Antônio da Platina
  (`setMockLocation`) e desliga no fim; o E27 nega a permissão, e cada cenário começa com
  o app recém-instalado, sem a permissão do anterior.
- **Lugares da demonstração**: com o catálogo de verdade ligado, o app ainda mostra os três
  lugares da demonstração (T090 da spec 007), com os mesmos nomes dos três salões de teste
  do seed, e o Espaço Dália da demonstração já vem nos favoritos. O E40 conta com isso
  (comentário no começo dele).

## Tempo de cada cenário

O `tools/e2e/run.sh` vigia o Patrol: cada cenário tem `E2E_SCENARIO_MINUTES` (8 minutos) a
partir do momento em que começa, e o build antes do primeiro tem `E2E_BUILD_MINUTES` (20).
Se um cenário passa disso, o log diz `e2e: TIMEOUT in <cenário>`, o Patrol é parado e os
cenários que ainda não tinham começado rodam de novo (com mais um build). A web do E24 e do
E25 tem 30 minutos. No fim, o script lista os cenários que estouraram o tempo e o resumo de
todos.

## O que ainda falta nos cenários

- **E63 abre o pedido pelo link**: a lista de avisos do banco (`list_my_notifications`) ainda
  não traz o `merge_request_id` do aviso `client_merge_request` (o contrato manda no
  `payload`), então o aviso da lista não abre a CLI-47. O cenário confere que o aviso está na
  lista e abre o pedido por `/merge-requests/<id>`, como o push e o e-mail abrem. Quando o
  banco trouxer o id, o toque no aviso entra no lugar do link.

- **E42 sem foto**: o app ainda não escolhe fotos (T078 a T080 da spec 007, que esperam a
  prova no celular). A avaliação vai sem foto e sem a declaração; os passos da foto entram
  com essas tarefas.

## Rodar à mão

Precisa de Docker, de um emulador Android ligado e do `patrol_cli` 4.10.0
(`dart pub global activate patrol_cli 4.10.0`). Na raiz do repositório:

1. `npx supabase start` (aplica as migrations e o seed);
2. `dart run tools/e2e/bridge.dart` num terminal à parte;
3. `config/e2e.json` nos dois apps, como o passo "Write config/e2e.json" do `e2e.yml`:
   o `SUPABASE_URL` e o `E2E_BRIDGE_URL` com `10.0.2.2` no app da cliente e
   `127.0.0.1` no Negócios, a chave publicável do `npx supabase status`,
   `HORELIA_REAL_DATA: true` e, no app da cliente, o
   `TURNSTILE_PAGE_URL: http://localhost:54398/turnstile.html` do E75 (com `adb reverse tcp:54398 tcp:54398`);
4. um cenário, direto no Patrol: `cd apps/cliente && patrol test --flavor dev --dart-define-from-file=config/e2e.json --target integration_test/e1_guest_test.dart`;
5. um cenário com o vigia de tempo e o resumo: `bash tools/e2e/run.sh e4_saved_session`
   (roda os arquivos cujo nome contém o filtro; `e24_e25`, `e44`, `e62` e `e63` rodam os pares
   com o Chrome). Um número de cenário em maiúscula escolhe cenários, não texto: `E62` roda só
   o E62, e `E6` roda do E60 ao E69 (nunca o E6 do Patrol). `bash tools/e2e/run.sh E6` roda os
   quatro da spec 008, e `bash tools/e2e/run.sh E7` os seis da spec 010 (E70 a E74 no Chrome
   e o E75 no emulador, com o CAPTCHA);
6. tudo, como o CI: `bash tools/e2e/run.sh`.

O Chrome do E24, do E25, do E44, do E50 ao E63 e do E70 ao E74 precisa de um `chromedriver` da mesma versão principal dele
(`CHROMEWEBDRIVER` aponta a pasta). O CanvasKit vem do próprio Flutter
(`--no-web-resources-cdn`), então o navegador não precisa alcançar o gstatic.

Com `"E2E_CROSS": "solo"` no `config/e2e.json`, o E24, o E25, o E44, o E62 e o E63 rodam cada
lado sozinho, com o outro lado feito por chamada direta ao banco (plano B da research R24 da
spec 005).
