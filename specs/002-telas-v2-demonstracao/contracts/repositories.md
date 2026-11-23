# Contratos: interfaces de repositório

As telas dependem só destas interfaces (`domain/repositories`). A demonstração as
implementa agora; a spec de cada épico implementa a versão real com o Supabase, sem mudar
a interface. Todo método devolve `Future<Result<T>>` (`horelia_core`): nunca lança
exceção, e a falha é um `AppFailure`.

| Feature | Interface | Métodos | Falhas que a tela trata |
|---|---|---|---|
| `onboarding` | nenhuma: a sessão do `AuthRepository` decide (sem sessão → boas-vindas; convidada ou com conta → Início) | | |
| `auth` | `AuthRepository` | `signInWithGoogle()`, `signInWithApple()`, `requestEmailCode(email)`, `verifyEmailCode(email, code)`, `continueAsGuest()`, `signOut()`, `currentSession()`, `watchSession()` (avisa cada mudança, para o Início e o Descobrir recarregarem) | `ValidationFailure` (e-mail, código), `NetworkFailure`, `ConflictFailure(rate_limited)` |
| `auth` | `ProfileRepository` | `saveProfile(profile)`, `getProfile()` (o cadastro do fluxo A) | `ValidationFailure`, `NetworkFailure`, `ServerFailure` |
| `permissions` | `PermissionsRepository` | `requestLocation()`, `requestNotifications()` | permissão negada como resultado, não como falha |
| `home` | `HomeRepository` | `getHome()` (saudação, nichos, próximos horários, agendar de novo, destaques) | `NetworkFailure`, `ServerFailure` |
| `discover` | `SearchRepository` | `suggestions(query)`, `search(query, filters)` (sem texto, devolve os lugares por perto), `clearRecent()` | lista vazia, `NetworkFailure`, `ServerFailure` |
| `establishment` | `PlaceRepository` | `getPlace(slug)`, `getServices(placeId)`, `getService(id)`, `getTeam(placeId)`, `getProfessional(id)`, `getReviews(placeId)` | `NotFoundFailure`, `NetworkFailure`, `ServerFailure` |
| `booking` | `AvailabilityRepository` | `daysWithSlots(draft, month)`, `slots(draft, day)` | dia sem horários, `NetworkFailure` |
| `booking` | `BookingRepository` | `book(draft)` → `BookingOutcome`, `joinWaitlist(entry)` | `ConflictFailure(slot_unavailable)`, `UnauthenticatedFailure` (convidada), `NetworkFailure` |
| `appointments` | `AppointmentsRepository` | `upcoming()`, `past()`, `get(id)`, `confirmAttendance(id)`, `cancel(id)`, `reschedule(id, start)`, `review(id, rating, text, photos)` | lista vazia, `ConflictFailure` (fora do prazo), `NetworkFailure` |
| `favorites` | `FavoritesRepository` | `toggle(placeId)` (fluxo B), `list()` (fluxo F), `changes()` (avisa cada lugar guardado ou tirado, para os corações do Início e do Descobrir e a lista dos Favoritos nunca discordarem) | lista vazia, `UnauthenticatedFailure` (convidada) |
| `notifications` | `NotificationsRepository` | `list()`, `markRead(id)`, `markAllRead()`, `watchUnreadCount()` (o ponto no sino do Início), `preferences()`, `savePreferences(p)` | lista vazia, `UnauthenticatedFailure` (convidada), `NetworkFailure` |
| `profile` | `AccountRepository` | `getAccount()`, `updateAccount(name, phone)`, `deletionSummary()` (o que a exclusão desfaz), `deleteAccount()` (na demonstração responde `simulated` e nada é excluído) | `UnauthenticatedFailure` (convidada), `ValidationFailure`, `NetworkFailure`, `ServerFailure` |

**Notas**

- Os códigos de `ConflictFailure` vêm de `ConflictCodes` (`horelia_core`), e as RPCs
  reais seguem a convenção do ADR-0019.
- Os métodos de escrita (`book`, `cancel`, `toggle`…) só mudam a memória da sessão na
  demonstração (FR-005).
- A lista de métodos é o mínimo para as telas V2. As specs dos épicos podem acrescentar
  métodos, mas não mudar a forma dos existentes sem atualizar as telas.
