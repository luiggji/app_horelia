# ADR-0019: `horelia_data`: acesso ao Supabase, sessão segura e tradução de erros

- Status: aceito
- Data: 16/11/2026

## Contexto

Os dois apps falam com o mesmo Supabase. A arquitetura pede que repositório nunca lance
exceção (ADR-0003), que a sessão fique em armazenamento seguro (OWASP MASVS) e que o app
só conheça a chave pública do projeto. O bloco 6 do Sprint 0 monta essa base.

## Decisão

**Pacotes.** `supabase_flutter` 2.18.3 (o cliente oficial), `flutter_secure_storage`
11.2.0 e `http` 1.6.0, este só para reconhecer o erro de rede do cliente HTTP.

**Configuração.** `SupabaseConfig.fromEnvironment()` lê `SUPABASE_URL` e
`SUPABASE_PUBLISHABLE_KEY` do `--dart-define-from-file=config/<env>.json`. O app para na
hora de subir se faltar valor, se a URL não for HTTPS (HTTP só para `localhost`,
`127.0.0.1` e `10.0.2.2`, os endereços do Supabase local) ou se a chave for secreta
(`sb_secret_…` ou JWT com papel `service_role`).

**Inicialização.** `HoreliaSupabase.initialize` liga o Supabase com a chave publicável,
o fluxo de login PKCE (o que o login com Google e Apple pede no celular) e duas peças de
armazenamento seguro: a sessão (`SecureSessionStorage`) e o verificador do PKCE
(`SecurePkceStorage`). No iPhone, os itens ficam no Keychain com
`first_unlock_this_device`: dá para renovar a sessão em segundo plano, e ela não vai para
outro aparelho por backup. No Android, o armazenamento criptografado do pacote.

**Erros.** `mapSupabaseError` traduz qualquer erro para um `AppFailure`, guardando o erro
original para log. `guardSupabase(() => ...)` faz a chamada e devolve `Result`; é o que os
repositórios usam.

| Origem | Erro | `AppFailure` |
|---|---|---|
| Rede | `SocketException`, `TimeoutException`, `ClientException`, `AuthRetryableFetchException` | `NetworkFailure` |
| Auth | sessão ausente ou vencida, `bad_jwt`, `invalid_jwt`, `no_authorization`, 401 | `UnauthenticatedFailure` |
| Auth | `otp_expired` (código errado ou vencido) | `ValidationFailure(code, invalidCode)` |
| Auth | `email_address_invalid` | `ValidationFailure(email, invalidFormat)` |
| Auth | limites de envio e de tentativas, 429 | `ConflictFailure(rate_limited)` |
| Auth | `user_banned`, 403 | `PermissionFailure` |
| Banco | `23P01`: blocos de agenda sobrepostos (ADR-0006) | `ConflictFailure(slot_unavailable)` |
| Banco | `23505` / `23503` | `ConflictFailure(already_exists)` / `ConflictFailure(missing_reference)` |
| Banco | `P0001`: regra de negócio recusada por uma RPC | `ConflictFailure(<mensagem>)` |
| Banco | `42501`: RLS ou GRANT negou | `PermissionFailure` |
| Banco | `PGRST116`, `P0002`: nenhuma linha | `NotFoundFailure` |
| Banco | `PGRST301`, `PGRST302`: token vencido ou sem acesso anônimo | `UnauthenticatedFailure` |
| Functions | 401 / 403 / 404 / 409 / 429 | sessão / permissão / não encontrado / conflito com o `code` do corpo / `rate_limited` |
| Storage | 401 / 403 / 404 / 409 | sessão / permissão / não encontrado / `already_exists` |
| Qualquer outro | | `ServerFailure(code)` ou `UnexpectedFailure` |

**Convenção para as RPCs.** Regra de negócio recusada dentro de uma função do banco usa
`RAISE EXCEPTION '<codigo_em_snake_case>'` (SQLSTATE padrão `P0001`), por exemplo
`RAISE EXCEPTION 'outside_booking_window'`. O app recebe
`ConflictFailure(code: 'outside_booking_window')` e cada tela traduz o código pelo ARB.
Os códigos conhecidos do app ficam em `ConflictCodes`, no `horelia_core`.

## Alternativas

- **Guardar a sessão no padrão do pacote (SharedPreferences):** é texto aberto no aparelho
  e vai contra o MASVS.
- **Tradução de erros dentro de cada repositório:** cada feature repetiria a tabela, com
  diferenças entre elas.
- **Erro de RPC com SQLSTATE próprio por regra:** mais códigos para manter no banco e no
  app, sem ganho sobre a mensagem com o código.

## Consequências

- Nenhuma tela vê exceção do Supabase: só `AppFailure`, e a mensagem vem do ARB.
- O `horelia_data` entra inteiro no limite de cobertura (hoje 99%), como o core.
- Na web (Negócios no beta), o armazenamento seguro usa a criptografia do navegador e é
  mais fraco que o do celular (ADR-0013); o 2FA do painel compensa em parte.
- A chave secreta nunca entra num build do app; se alguém colocar, o app não sobe.
