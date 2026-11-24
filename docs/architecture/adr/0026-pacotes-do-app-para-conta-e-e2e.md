# ADR-0026: Pacotes do app para a conta e os testes de ponta a ponta

- Status: aceito
- Data: 24/11/2026
- Origem: plano da spec 003 (conta e acesso), research R13 a R16, R20, R22 e a tabela
  "Dependências novas", aprovado pelo dono em 24/11/2026

## Contexto

A spec 003 troca a entrada de demonstração pela de verdade: Google e Apple com a janela do
aparelho, código por e-mail, sessão que sobrevive ao app fechado, links para os Termos e a
Política, e testes de ponta a ponta da entrada. O ADR-0011 já previa `google_sign_in` e
`sign_in_with_apple`, sem versão nem configuração. O `decisions.md` pede ADR para abrir
páginas do site dentro do app. O `CLAUDE.md` (seção 3) exige ADR para toda dependência
nova.

## Decisão

- **`google_sign_in`**: janela nativa do Google. O `serverClientId` é o cliente "web" do
  Google Cloud (`GOOGLE_WEB_CLIENT_ID`, que não é segredo e vai no `config/<flavor>.json`).
  Um cliente Android por flavor e por chave de assinatura. Nonce ligado; "Skip nonce
  check" desligado no Supabase. Cancelar a janela é um resultado, não um erro; aparelho
  sem os serviços do Google vira `ConflictFailure(provider_unavailable)`.
- **`sign_in_with_apple`** (fase Apple, P3 do plano): só no iPhone, com nonce (SHA-256) e o
  código de autorização enviado à Edge Function `apple-link` (ADR-0027). O nome que a Apple
  manda fica só na memória até o cadastro.
- **`crypto`** (dart-lang): o SHA-256 do nonce.
- **`shared_preferences`**: marcas do aparelho que não são segredo nem identificam ninguém:
  `horelia.installed`, `horelia.entry_choice` e `horelia.last_sign_in_method`. Na primeira
  abertura depois de instalar, o app limpa o armazenamento seguro, porque o Keychain do
  iPhone sobrevive à desinstalação.
- **`url_launcher`**: Termos, Política e, depois, Ajuda no navegador dentro do app.
- **`patrol`** e **`patrol_cli`** (desenvolvimento): E2E no emulador Android contra a pilha
  local; o código de cada passo vem do servidor de e-mail de teste (Mailpit). Workflow
  `e2e.yml` sob demanda e antes de cada release (P8), com a ação de emulador fixada pelo
  hash do commit (ADR-0022).

Versões: a estável do dia da implementação de cada pacote, fixada no `pubspec.lock` (o
`pubspec.yaml` segue a regra do ADR-0015).

## Alternativas

- Login do Google e da Apple pelo navegador (`signInWithOAuth`): precisa de link de volta
  ao app, abre fora dele, é mais lento e, na Apple, usa um segredo que vence a cada 6 meses.
- Só o armazenamento seguro para as marcas do aparelho: reinstalar no iPhone traria a
  sessão de volta.
- `cryptography` para o hash: pacote maior, sem ganho para um SHA-256.
- `webview_flutter` para os Termos: dependência maior, sem ganho.
- `integration_test` sem Patrol: não toca nas janelas do sistema (permissões, modo avião).

## Consequências

- O APK `stg` passa a ser assinado com uma chave fixa guardada no Environment `staging`,
  para o login com Google funcionar nele; sem o segredo, volta para a chave de debug e
  avisa no log.
- Cada flavor precisa do seu cliente OAuth Android no Google Cloud (lista do dono no
  plano da spec 003).
- A fase Apple só começa com a conta do Apple Developer Program.
- Os testes de ponta a ponta não rodam na máquina do dono: rodam no CI, sob demanda.
