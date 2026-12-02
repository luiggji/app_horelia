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
| `establishment` | `PlaceRepository` | `getPlace(slug)`, `getServices(placeId)`, `getService(id)`, `getTeam(placeId)`, `getProfessional(id)`, `getReviews(placeId)` (resumo e lista; lugar sem avaliações devolve o resumo vazio, não falha). **Nota (spec 007, 01/12/2026):** `getReviews` sai; a leitura passa a `ReviewsRepository.placeReviews` (feature `reviews`), por página | `NotFoundFailure`, `NetworkFailure`, `ServerFailure`; listas vazias (serviços, equipe, avaliações) |
| `booking` | `AvailabilityRepository` | `daysWithSlots(draft, year, month)` (o mês com a situação de cada dia), `slots(draft, day)`, `nearestSlots(draft, around, limit)` (os horários livres mais próximos de um dia lotado ou de um horário que foi pego) | dia sem horários (lista vazia), `NetworkFailure`, `ServerFailure`; convidada também consulta |
| `booking` | `BookingRepository` | `book(draft)` → `BookingOutcome` (confere de novo se o horário está livre; o agendamento aparece em Agendamentos), `joinWaitlist(request)` (um item por dia escolhido) | `ConflictFailure(slot_unavailable)`, `UnauthenticatedFailure` (convidada), `ValidationFailure` (sem horário, sem serviço, sem dia ou período), `NetworkFailure`, `ServerFailure` |
| `appointments` | `AppointmentsRepository` | `watchChanges()` (avisa quando um agendamento ou a lista de espera muda, para a lista e o detalhe recarregarem), `upcoming()` (próximos e lista de espera), `past()`, `get(id)`, `confirmAttendance(id)`, `cancel(id, reason, acceptLate)`, `rescheduleDays(id, year, month)` e `rescheduleSlots(id, day)` (calendário e horários para remarcar), `reschedule(id, start)`, `review(id, rating, praises, text, photos)`, `setReminder(id, lead)`, `leaveWaitlist(itemId)`. **Nota (spec 007, 01/12/2026):** `review` sai; avaliar, apagar a avaliação e subir as fotos passam ao `ReviewsRepository` (`context`, `uploadPhoto`, `submit`, `delete`), e `canReview` vem do servidor | lista vazia, `UnauthenticatedFailure` (convidada), `NotFoundFailure`, `ConflictFailure` (`cancel_notice_passed`: fora do prazo, cancela só com `acceptLate`; `slot_unavailable`; `invalid_appointment_status`), `NetworkFailure` |
| `favorites` | `FavoritesRepository` | `toggle(placeId)` (fluxo B), `list()` (fluxo F), `changes()` (avisa cada lugar guardado ou tirado, para os corações do Início e do Descobrir e a lista dos Favoritos nunca discordarem). **Nota (spec 007, 01/12/2026):** `toggle` vira `choose(placeId, favorite:)`, idempotente (o último toque vence), e `list` ganha a página e o total; `changes()` igual | lista vazia, `UnauthenticatedFailure` (convidada) |
| `notifications` | `NotificationsRepository` | `list()`, `markRead(id)`, `markAllRead()`, `watchUnreadCount()` (o ponto no sino do Início), `preferences()`, `savePreferences(p)` | lista vazia, `UnauthenticatedFailure` (convidada), `NetworkFailure` |
| `profile` | `AccountRepository` | `getAccount()`, `updateAccount(name, phone)`, `deletionSummary()` (o que a exclusão desfaz), `deleteAccount()` (na demonstração responde `simulated` e nada é excluído) | `UnauthenticatedFailure` (convidada), `ValidationFailure`, `NetworkFailure`, `ServerFailure` |

**Notas**

- Os códigos de `ConflictFailure` vêm de `ConflictCodes` (`horelia_core`), e as RPCs
  reais seguem a convenção do ADR-0019.
- Os métodos de escrita (`book`, `cancel`, `toggle`…) só mudam a memória da sessão na
  demonstração (FR-005).
- A lista de métodos é o mínimo para as telas V2. As specs dos épicos podem acrescentar
  métodos, mas não mudar a forma dos existentes sem atualizar as telas.
