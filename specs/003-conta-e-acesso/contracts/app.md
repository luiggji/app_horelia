# Contrato: o que o app vê

Interfaces de domínio, falhas, eventos, rotas e o que fica no aparelho. Segue o MVVM do
ADR-0024:

- a View fala só com o ViewModel;
- o ViewModel chama o repositório;
- o repositório junta os serviços e nunca lança exceção (`Result`);
- o serviço só embrulha uma fonte (Supabase, Google, Apple, `shared_preferences`).

O contrato da spec 002 (`specs/002-telas-v2-demonstracao/contracts/repositories.md`)
permite acrescentar métodos. Onde a forma de um método muda, a tela que o usa muda junto
(marcado **muda**).

## Interfaces de domínio

### `AuthRepository` (`features/auth/domain`)

| Método | O que faz | Situação |
|---|---|---|
| `currentSession()` → `AuthSession` | `none`, `guest`, `needsProfile` ou `signedIn` (data-model, "Ciclos") | **muda**: ganha `needsProfile` |
| `watchSession()` → `Stream<AuthSession>` | cada mudança, para as telas recarregarem (regra 16) | igual |
| `sessionEnded()` → `Stream<void>` | uma vez por sessão encerrada pelo servidor, para a casca mostrar o aviso (FR-024) | novo |
| `currentAccountId()` → `String?` | o id da conta, só para o PostHog | novo |
| `signInWithGoogle()` → `SignInOutcome` | `signedIn`, `needsProfile` ou `cancelled` (janela fechada, sem erro) | **muda**: era `bool` |
| `signInWithApple()` → `SignInOutcome` | idem; guarda na memória o nome que a Apple mandou e chama `apple-link` sem esperar | **muda** |
| `requestEmailCode(email)` | pede o código (`shouldCreateUser: true`) | igual |
| `verifyEmailCode(email, code)` → `SignInOutcome` | confere; nunca `cancelled` | **muda**: era `bool` |
| `continueAsGuest()` | marca o aparelho como convidada, sem servidor | igual |
| `signOut()` | sai neste aparelho na hora, também sem internet (`scope: local`), e limpa o que a tabela de R16 diz | igual |
| `abandonSignUp()` | voltar do cadastro: encerra a sessão e leva ao Entrar (FR-019) | novo |
| `lastSignInMethod()` | o selo "Último acesso" | igual |

Depois de cada entrada, o repositório chama `accept_legal_terms()`, sem segurar a entrada
se falhar.

### `ProfileRepository` (`features/auth/domain`)

| Método | O que faz | Situação |
|---|---|---|
| `getProfile()` → `ClientProfileDraft` | nome e celular salvos, ou o nome vindo do Google ou da Apple para preencher o cadastro | **muda**: o rascunho aceita nome inválido, para a tela mostrar o erro no campo (caso de borda "uma palavra só") |
| `saveProfile(profile)` → `ClientProfile` | grava nome e celular no perfil (`update` direto, como a spec 001 permite), grava a marca "cadastro completo" e leva a sessão a `signedIn` | igual |

### `AccountRepository` (`features/profile/domain`)

| Método | O que faz | Situação |
|---|---|---|
| `getAccount()` → `Account` | nome e celular do perfil; e-mail e formas de entrar do Auth (`identities`: `email` vira código, `google`, `apple`) | igual |
| `updateAccount(name, phone)` | grava e atualiza a memória que o Início e o Perfil leem | igual |
| `deletionSummary()` → `AccountDeletionSummary` | chama `get_account_deletion_summary` | **muda**: ganha `blockingEstablishments` e `draftsToClose` |
| `requestDeletionCode()` | código para o e-mail da conta (`shouldCreateUser: false`) | novo |
| `deleteAccount(code)` → `AccountDeletion` | confere o código, chama `delete_my_account`, sai neste aparelho e limpa tudo (R16) | **muda**: recebe o código; sai o valor `simulated` |
| `requestDataCopy()` → `DataCopyRequest` | chama `request_data_copy` | novo |

### Entidades novas ou mudadas

| Entidade | Campos |
|---|---|
| `AuthSession` | `none`, `guest`, `needsProfile`, `signedIn` |
| `SignInOutcome` | `signedIn`, `needsProfile`, `cancelled` |
| `ClientProfileDraft` | `name` (texto), `phone` (texto), ambos podem vir vazios |
| `AccountDeletionSummary` | `firstName`, `upcomingAppointments`, `blockingEstablishments` (lista de nomes), `draftsToClose` (lista de nomes) |
| `AccountDeletion` | `deleted` |
| `DataCopyRequest` | `requestedAt` (UTC), `alreadyRequested` |

## Camada de dados (`data/`)

| Peça | Embrulha |
|---|---|
| `SupabaseAuthService` | `supabase.auth`: `signInWithOtp`, `verifyOtp`, `signInWithIdToken`, `signOut`, `onAuthStateChange`, sessão e usuário atuais |
| `GoogleSignInService` | `google_sign_in`: inicializa com o `serverClientId` e um nonce, abre a janela e devolve o `idToken`. Traduz cancelar em resultado e a falta dos serviços do Google em `ConflictFailure(provider_unavailable)` |
| `AppleSignInService` (fase Apple) | `sign_in_with_apple`: nonce, credencial, `identityToken`, `authorizationCode`, nome |
| `AppleLinkService` (fase Apple) | `functions.invoke('apple-link')` |
| `ProfileService` | `profiles` (`select` e `update` da própria linha) e as RPCs desta spec |
| `DeviceEntryStore` | `shared_preferences`: as chaves da tabela abaixo |
| mappers | linha de `profiles` → `ClientProfileDraft` e `Account`; `identities` → `Set<SignInMethod>`; JSON do resumo → `AccountDeletionSummary` |
| repositórios | `SupabaseAuthRepository`, `SupabaseProfileRepository`, `SupabaseAccountRepository`, no lugar das três versões de demonstração |

Toda chamada ao Supabase passa por `guardSupabase` (ADR-0019). Os serviços do Google e da
Apple têm o seu próprio `guard`, que devolve `AppFailure`.

## Falhas e o que a tela mostra

| Ação | Falha | Tela |
|---|---|---|
| pedir código | `ValidationFailure(email)` | erro no campo; nada é enviado (US-014, cenário 2) |
| pedir código | `NetworkFailure` | sem conexão; o e-mail continua no campo |
| pedir código | `ConflictFailure(rate_limited)` ou `ServerFailure` | "Não deu para enviar o código agora", com o Google (e a Apple no iPhone) como saída; nunca "enviado" (FR-014) |
| conferir código | `ValidationFailure(code, invalidCode)` | "Código incorreto ou vencido", com o caminho para pedir outro (FR-012) |
| conferir código | `ConflictFailure(rate_limited)` | "Muitas tentativas. Espere um pouco e tente de novo." (FR-013) |
| conferir código | `NetworkFailure` | sem conexão; os dígitos continuam |
| Google ou Apple | resultado `cancelled` | volta ao Entrar, sem mensagem (FR-015) |
| Google | `ConflictFailure(provider_unavailable)` | "Entrar com Google não está disponível neste aparelho", com a sugestão do código |
| Google ou Apple | `NetworkFailure`, `ServerFailure` | erro padrão, com tentar de novo |
| salvar cadastro ou Meus dados | `ValidationFailure`, `ConflictFailure(invalid_name)`, `ConflictFailure(invalid_phone)` | erro no campo; nada salvo |
| salvar cadastro ou Meus dados | outra | "Não deu para salvar os seus dados. Nada mudou.", com o que digitou |
| excluir: resumo | `blockingEstablishments` não vazio | aviso de recusa (DS-06) com os nomes e o que fazer; sem envio de código (research R3) |
| excluir: conferir código | como no Entrar | como no Entrar, dentro da folha |
| excluir: confirmar | `ConflictFailure(sole_owner)` | recarrega o resumo e mostra o aviso de recusa |
| excluir: confirmar | `ConflictFailure(reauthentication_required)` | "O código venceu. Peça outro." na folha |
| excluir: confirmar | `NetworkFailure` ou outra | "Não deu para excluir a sua conta. Nada foi apagado." (US-019, cenário 6) |
| pedir cópia | qualquer | erro padrão, com tentar de novo; sucesso: "Pedido recebido. A cópia chega no e-mail da sua conta em até 15 dias." |
| qualquer chamada | `ConflictFailure(account_deleted)` ou `UnauthenticatedFailure` com sessão no aparelho | o repositório encerra a sessão aqui, `sessionEnded()` avisa, a tela segue como convidada |

Códigos novos em `ConflictCodes` (`horelia_core`): `accountDeleted`,
`reauthenticationRequired`, `soleOwner`, `providerUnavailable`.

Erros do Auth acrescentados ao `mapSupabaseError` (`horelia_data`, research R18):

| Código do Auth | Vira |
|---|---|
| `email_address_not_authorized` | `ServerFailure` (o envio recusou o endereço, antes do domínio) |
| `email_provider_disabled` | `ServerFailure` |
| `otp_disabled` | `UnauthenticatedFailure` |

Os textos novos entram no ARB pt-BR (`app_pt.arb`), num bloco só (WORKFLOW 2.7), com os
avisos padrão do DS-06:

- sessão terminada;
- código não enviado;
- Google indisponível;
- exclusão recusada (com o nome do salão);
- rascunho que será encerrado;
- folha final da exclusão;
- código vencido na folha;
- pedido de cópia recebido.

A contagem de "Enviar um código novo" passa de 45 s para 60 s, numa constante só
(`EmailCodePolicy.resendInterval`), igual ao `max_frequency` do Auth (FR-010, CHK021).

## Telas e ViewModels que mudam

| Tela | ViewModel | O que muda |
|---|---|---|
| Entrar (CLI-03) | `SignInViewModel` | `SignInOutcome`; "não enviou"; Google indisponível; links dos Termos e da Política (`url_launcher`, R20); botão do Google escondido na prévia web |
| Código (CLI-04) | `CodeViewModel` | 60 s; "Muitas tentativas"; reenvio que falha não reinicia a contagem |
| Cadastro (CLI-05) | `SignUpViewModel` | rascunho com o nome do provedor; voltar chama `abandonSignUp` |
| Perfil (CLI-60) | `ProfileViewModel` | sair real |
| Meus dados (CLI-61) | `AccountViewModel` | conta real; formas de entrar do Auth |
| Privacidade (CLI-63) | `PrivacyViewModel` | `requestDataCopy` com o aviso |
| Excluir conta (CLI-64) | `DeleteAccountViewModel` | resumo com recusa; folha final com o código; estados `codeSending`, `codeSent(secondsToResend)`, `wrongCode`, `deleting`, `refused`, `failure`, `deleted`; sai `simulated` |
| casca do app | `SessionNoticeViewModel` (novo) | ouve `sessionEnded()` e mostra o aviso uma vez |
| painel de demonstração | | perde a troca "convidada ou com conta" (R17) |

A folha final usa o `HBottomSheet`, o `HCodeField` (já aceita colar e preencher o código
automaticamente) e o botão de perigo do `horelia_ui`. Sem componente novo, sem golden novo.
Golden só se um componente do `horelia_ui` mudar.

## Rotas e regras de fluxo (regras 13 a 17)

- Sem rota nova. A volta ao ponto de origem continua no `entry_flow.dart` da spec 002.
- Tela de entrada aberta por link (regra 15):

  | Tela | Situação | Vai para |
  |---|---|---|
  | código | sem e-mail | Entrar |
  | cadastro | sem sessão | Entrar |
  | cadastro | cadastro completo | o destino |
  | Entrar | já com conta | Início |

- Excluir conta, Meus dados e Privacidade abertas por convidada mostram o convite para
  entrar (FR-002).
- Depois de excluir: `SignInRoute().go` (Entrar; as telas de boas-vindas saíram do app, decisão de 24/11/2026), sem nada da conta na pilha. Depois de sair:
  `SignInRoute().go`.
- Toda ação desta spec trava voltar (`PopScope`) e os controles enquanto espera, ignora o
  segundo toque e mantém o que foi digitado na falha (FR-039).

## Eventos de uso (FR-041)

Pela interface `Analytics` (ADR-0023). A única propriedade é o método (`google`, `apple`,
`email_code`), mais as duas marcadas.

| Evento | Quando | Propriedades |
|---|---|---|
| `sign_in_started` | toque em um dos três caminhos | `method` |
| `sign_in_code_requested` | código pedido com sucesso | `method: email_code` |
| `sign_in_completed` | entrada concluída | `method`, `account: new` ou `existing` |
| `sign_in_failed` | falha mostrada na tela (cancelar não conta) | `method`, `failure`: nome do tipo, por exemplo `network`, `rate_limited`, `invalid_code` |
| `sign_up_completed` | cadastro concluído | `method` |
| `signed_out` | "Sair da conta" | nenhuma |

A interface `Analytics` ganha `identify(accountId)` e `reset()`. Uma peça da casca
(`AnalyticsIdentityBinder`) ouve a sessão: identifica ao entrar e chama `reset` ao sair, ao
excluir e quando a sessão termina. Nenhum evento leva nome, e-mail, celular, código ou
token.

## O que fica no aparelho

| Chave (`shared_preferences`) | Valor | Apagada em |
|---|---|---|
| `horelia.installed` | marca de que o app já abriu desde a instalação; ausente, o app limpa o armazenamento seguro antes de tudo (R15) | nunca |
| `horelia.entry_choice` | `guest` ou ausente | sair, excluir |
| `horelia.last_sign_in_method` | `google`, `apple` ou `email_code` | excluir |

O armazenamento seguro guarda a sessão e o verificador do PKCE (ADR-0019) e, ao lado
deles, a marca "cadastro completo" com o id da conta a que ela se refere. Assim, entrar
com outra conta no mesmo aparelho não herda a marca. Nada de nome, e-mail, celular ou id
fica fora do armazenamento seguro. Tabela completa no research (R16).

## Testes do app

| Nível | O quê |
|---|---|
| Unitário | os três repositórios reais com os serviços falsos (`mocktail`), cada caminho de sucesso e de falha; mappers; `DeviceEntryStore`, incluindo a limpeza da primeira abertura; tradução dos novos erros do Auth no `horelia_data`; filtro do Sentry com e-mail, telefone, 6 dígitos, JWT e `sb_…` |
| ViewModel (`bloc_test`) | `SignIn`, `Code`, `SignUp`, `Account`, `DeleteAccount`, `Privacy` e `SessionNotice` em todos os estados; eventos de uso conferidos num `Analytics` falso |
| Widget | cada tela desta spec em carregando, erro, sem conexão e sucesso; os casos da 4.5 do `WORKFLOW.md` (plan.md, "Casos de borda de fluxo") |
| Golden | só se um componente do `horelia_ui` mudar |
| E2E (Patrol) | quickstart.md, seção 4 |
