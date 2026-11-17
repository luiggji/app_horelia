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
| `Place` | resumo + `identity` (logo, capa, cor, frase), `address`, `whatsapp`, `about`, `amenities`, `paymentMethods`, `policies`, `timeZone` | perfil do lugar |
| `PlaceIdentity` | `logoRef`, `coverRef`, `accentColor` (hex validado como na DS-02), `tagline` | a cor aparece só nos detalhes previstos |
| `Service` | `id`, `placeId`, `nicheId`, `name`, `description`, `priceMode` (fixo, a partir de, sob avaliação), `price` (`Money`), `durationMinutes`, `imageRefs`, `requiresApproval` | CLI-20, CLI-21 |
| `Professional` | `id`, `placeId`, `name`, `photoRef`, `bio`, `serviceIds`, `portfolio` (lista de `PortfolioItem`) | CLI-22, CLI-23 |
| `PortfolioItem` | `id`, `imageRef`, `serviceId?`, `caption?` | "Agendar este serviço" |
| `Review` | `id`, `authorFirstName`, `rating` (1 a 5), `text`, `photoRefs`, `createdAt`, `reply?` | só a nota do salão (sem estrela por profissional, `CLAUDE.md` seção 8) |
| `SearchFilters` | `nicheIds`, `maxDistanceKm?`, `minRating?`, `openNow`, `availableToday`, `sort` (mais perto, melhor avaliados…) | CLI-13 |
| `SearchSuggestion` | `text`, `kind` (serviço, lugar, recente) | CLI-14 |

## Agenda (fluxos D, E)

| Entidade | Campos | Observação |
|---|---|---|
| `DaySlots` | `date`, `slots` (lista de horários em UTC), `isFull` | CLI-31, CLI-32 |
| `BookingDraft` | `placeId`, `serviceIds`, `professionalId?` (nulo = sem preferência), `start?` | montado ao longo do fluxo D |
| `BookingOutcome` | `confirmed` (horário marcado) ou `pendingApproval` (pedido enviado) | CLI-35 |
| `Appointment` | `id`, `place` (resumo + cor), `services`, `professional`, `start`, `end`, `status` (próximo, presença confirmada, concluído, cancelado), `freeCancelUntil`, `total` (`Money`) | CLI-40 a CLI-44 |
| `WaitlistEntry` | `placeId`, `serviceId`, `professionalId?`, `date`, `window` | CLI-36 |

## Conta (fluxos A, F)

| Entidade | Campos | Observação |
|---|---|---|
| `ClientProfile` | `fullName`, `phone` (`BrazilianMobilePhone`), `email` | cadastro de nome e celular, sem CPF (ADR-0011) |
| `NotificationItem` | `id`, `kind`, `title`, `body`, `createdAt`, `read` | CLI-51 |
| `NotificationPreferences` | lembretes, novidades por canal, horário de silêncio | CLI-62 |
| `Favorite` | `placeId` ou `professionalId` | CLI-50 |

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
- **Confirmação:** o Studio Bela Flor confirma na hora; o Espaço Dália exige aprovação,
  e a revisão termina em "pedido enviado".
- **Prazo de cancelamento:** um agendamento de demonstração está dentro do prazo e outro
  fora, para mostrar as duas versões da CLI-42.
- **Datas:** relativas ao dia em que o app abre (amanhã, daqui a 3 dias…), para a
  demonstração nunca ficar "no passado".
