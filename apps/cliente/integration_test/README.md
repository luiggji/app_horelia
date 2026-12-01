# Testes de ponta a ponta (Patrol)

Os cenários das specs 003 (E1 a E11) e 005 (E20 a E25), no emulador Android, contra a
pilha local do Supabase com o seed. Rodam no CI pelo `.github/workflows/e2e.yml` (manual,
pela aba Actions, sob demanda e antes de cada release). A web do Negócios (E24 e E25) fica em
`apps/negocios/integration_test/`.

| Arquivo | Cenário |
|---|---|
| `e1_guest_test.dart` a `e11_data_copy_test.dart` | E1 a E11 do `quickstart.md` da spec 003 |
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

## Rodar à mão

Precisa de Docker, de um emulador Android ligado e do `patrol_cli` 4.10.0
(`dart pub global activate patrol_cli 4.10.0`). Na raiz do repositório:

1. `npx supabase start` (aplica as migrations e o seed);
2. `dart run tools/e2e/bridge.dart` num terminal à parte;
3. `config/e2e.json` nos dois apps, como o passo "Write config/e2e.json" do `e2e.yml`:
   o `SUPABASE_URL` e o `E2E_BRIDGE_URL` com `10.0.2.2` no app da cliente e
   `127.0.0.1` no Negócios, a chave publicável do `npx supabase status` e
   `HORELIA_REAL_DATA: true`;
4. um cenário: `cd apps/cliente && patrol test --flavor dev --dart-define-from-file=config/e2e.json --target integration_test/e1_guest_test.dart`;
5. tudo, como o CI: `bash tools/e2e/run.sh`.

Com `"E2E_CROSS": "solo"` no `config/e2e.json`, o E24 e o E25 rodam cada lado sozinho, com
o outro lado feito por chamada direta ao banco (plano B da research R24 da spec 005).
