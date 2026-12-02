# Data model: Telas V2 em modo demonstração

Entidades de domínio (Dart puro, em `domain/entities` de cada feature) que as telas usam.
São as mesmas que os dados reais vão preencher. Os nomes e campos seguem o modelo de dados
da arquitetura (seção 6) quando ele já define a entidade. Dinheiro em `Money` (centavos),
tempo em UTC com o fuso do salão (`EstablishmentTimeZone`).

## Catálogo e salões (fluxos B, C)

| Entidade | Campos | Observação |
|---|---|---|
| `Niche` | `id`, `name`, `imageRef` | os nichos da Horélia (cabelo, unhas, sobrancelhas, maquiagem, estética, massagem…) |
| `PlaceSummary` | `id`, `slug`, `name`, `kind`, `neighborhood`, `distanceMeters`, `rating`, `reviewCount`, `coverRef`, `nextFreeSlot?` | cartão de lugar no Início e no Descobrir |
| `Place` | `id`, `slug`, `name`, `nicheNames`, `identity`, `photos` (a capa primeiro), `distanceMeters`, `rating?`, `reviewCount`, `about`, `address` (rua, bairro, coordenadas), `weekHours` (um `DayHours` por dia), `timeZone`, `whatsapp?`, `instagram?`, `amenities`, `paymentMethods`, `freeCancelHours?`, `lateToleranceMinutes?`, `isFavorite` | perfil do lugar; `openStatus(agora)` diz se está aberto e quando muda, no fuso do salão |
| `PlaceIdentity` | `initials`, `accentColor` (`0xAARRGGBB`), `tagline`, `logoRef?` | a cor aparece só nos detalhes previstos na DS-02; a capa é a primeira foto do lugar |
| `Service` | `id`, `placeId`, `category`, `name`, `description`, `priceMode` (fixo, a partir de, sob avaliação), `price` (`Money`), `durationMinutes`, `imageRef`, `coverRef?`, `optionsTitle?`, `options` (uma obrigatória: nome, duração e preço), `addOns` (opcionais: nome, duração e preço a mais), `preparation?` | CLI-20, CLI-21 |
| `ServiceChoice` | `service`, `optionId?`, `addOnIds` | o serviço como a cliente escolheu: preço e duração somados; `code` vai no endereço do agendamento |
| `Professional` | `id`, `placeId`, `name`, `role`, `fullRole?`, `photoRef?` (sem foto, entram as iniciais), `bio`, `serviceIds`, `portfolio` (lista de `PortfolioItem`), `nextFreeSlot?` | CLI-22, CLI-23 |
| `PortfolioItem` | `id`, `imageRef`, `largeImageRef?`, `title`, `tag?`, `description?`, `serviceId?` | "Agendar este serviço" |
| `Review` | `id`, `authorName` (nome e inicial), `rating` (1 a 5), `text`, `serviceName`, `category`, `photos`, `createdAt`, `reply?` | só a nota do salão (sem estrela por profissional, `CLAUDE.md` seção 8). **Nota (spec 007, 01/12/2026):** com as avaliações de verdade, vira `PublicReview` em `reviews/domain`: `authorInitials`, `serviceNames` (lista), `highlights` (`ReviewHighlight`, que troca o `ReviewPraise` com a mesma ordem e os mesmos valores), `photos` e `reply` (`ReviewReply`: texto, nome do salão, editada); sai `category`, porque o filtro vem do servidor (`specs/007-favoritos-e-avaliacoes/contracts/app.md`) |
| `PlaceReviews` | `average?`, `total`, `starCounts` (5 a 1 estrela), `reviews` | CLI-24: resumo e lista. **Nota (spec 007, 01/12/2026):** vira `PlaceReviewsPage`, com `summary` (`RatingSummary?`, nulo abaixo de 3 avaliações no ar), `filters`, `reviews`, `nextCursor` e `totalLive`, lida por página |
| `SearchFilters` | `nicheIds`, `maxDistanceKm?`, `minRating?`, `openNow`, `availableToday`, `sort` (mais perto, melhor avaliados…) | CLI-13 |
| `SearchSuggestion` | `text`, `kind` (serviço, lugar, recente) | CLI-14 |

## Agenda (fluxos D, E)

| Entidade | Campos | Observação |
|---|---|---|
| `DaySlots` | `date`, `slots` (lista de horários em UTC), `isFull` | CLI-31, CLI-32 |
| `BookingDraft` | `place`, `lines` (um `BookingLine` por serviço: o `ServiceChoice` e a `professional?`, nula = sem preferência), `start?`, `note?` (recado para o salão) | montado ao longo do fluxo D; o total, a duração e o início de cada serviço saem dele |
| `BookingOutcome` | o `appointment` criado, já confirmado (sem aprovação no MVP) | CLI-35 |
| `WaitlistRequest` | `draft`, `days` (os dias que servem), `periods` (manhã, tarde, noite) | CLI-36 |
| `Appointment` | `id`, `place` (resumo + cor), `services`, `professional`, `start`, `end`, `status` (próximo, presença confirmada, concluído, cancelado), `freeCancelUntil`, `total` (`Money`) | CLI-40 a CLI-44 |
| `WaitlistEntry` | `placeId`, `serviceId`, `professionalId?`, `date`, `window` | CLI-36 |

## Conta (fluxos A, F)

| Entidade | Campos | Observação |
|---|---|---|
| `ClientProfile` | `name`, `phone` (`BrazilianMobilePhone`) | cadastro de nome e celular, sem CPF (ADR-0011) |
| `Account` | `name`, `phone`, `email`, `photoRef?`, `signInMethods` | a conta nas telas do perfil (CLI-60, CLI-61); o e-mail não muda no app |
| `AccountDeletionSummary` | `firstName`, `upcomingAppointments` | o que a CLI-64 diz antes da confirmação |
| `NotificationItem` | `id`, `kind` (confirmado, vaga da lista de espera, lembrete, avaliar, hora de voltar), `title`, `body`, `sentAt`, `read`, `placeSlug?`, `appointmentId?` | CLI-51; os textos vêm prontos do servidor |
| `NotificationPreferences` | `reminderLead`, `waitlist`, `careReminders`, `marketing`, `push`, `whatsapp`, `email` | CLI-62; confirmações e lembretes não desligam; novidades começam desligadas. **Nota (spec 006, 01/12/2026):** com as preferências de verdade, `careReminders` ("Hora de voltar"), `marketing` (novidades) e `whatsapp` saem da entidade (research R8 da spec 006) e voltam com as specs deles; ficam `reminderLead`, `waitlist`, `push` e `email` |
| `FavoriteChange` | `placeId`, `isFavorite` | cada lugar guardado ou tirado; a lista da CLI-50 usa o `PlaceSummary` |

## Demonstração (só `lib/demo/` e `app/`)

| Entidade | Campos | Observação |
|---|---|---|
| `DemoScenario` | normal, carregando, vazio, sem internet, erro, horário indisponível | escolhido no painel |
| `DemoSession` | convidada ou com conta (com o `ClientProfile` de demonstração) | muda com o fluxo A e o painel |
| `DemoData` | os três salões das telas (Studio Bela Flor, Espaço Dália, Ateliê Íris), com serviços, equipe, avaliações, horários e agendamentos | conjunto único, imutável |

## Regras que as telas mostram

- **Código de demonstração:** `123456`. Qualquer outro devolve
  `ValidationFailure(code, invalidCode)`.
- **Cadastro:** nome e celular validados pelos validadores do `horelia_core` (nome
  completo, celular brasileiro).
- **Confirmação:** com a agenda livre, o horário é marcado na hora, em todos os serviços (sem
  aprovação no MVP, decisão do dono em 23/11/2026). O horário marcado sai da agenda da
  profissional: os horários livres vêm dos agendamentos que ainda vão acontecer.
- **Horários livres:** os mesmos de remarcar (`DemoAvailability`): fechado aos domingos,
  poucas vagas hoje, lotado daqui a três dias. O horário é conferido de novo ao
  confirmar; se não estiver mais livre, a resposta é `slot_unavailable` (CLI-37).
- **Lembrete:** o agendamento novo nasce com a antecedência das preferências de
  notificação (CLI-62).
- **Prazo de cancelamento:** um agendamento de demonstração está dentro do prazo e outro
  fora, para mostrar as duas versões da CLI-42.
- **Datas:** relativas ao dia em que o app abre (amanhã, daqui a 3 dias…), para a
  demonstração nunca ficar "no passado".
