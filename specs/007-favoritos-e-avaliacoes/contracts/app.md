# Contrato: os dois apps

Arquitetura do `CLAUDE.md`, seção 6 (MVVM por feature, Cubit como ViewModel, `Result` com
`AppFailure`, estados `sealed` + `freezed`, `guardSupabase`, textos no ARB, tokens do
`horelia_ui`) e regras de fluxo 13 a 17. As telas da cliente são as da spec 002, sem
redesenho, com os ajustes que dependem das pranchas listadas em [plan.md](../plan.md#dependências-de-design).

## App da cliente (`apps/cliente`)

### Feature `favorites` (existe; passa a ser de verdade)

| Peça | Muda para |
|---|---|
| `FavoritesRepository` (domínio) | `choose(String placeId, {required bool favorite}) → Future<Result<bool>>` no lugar de `toggle`; `list({int offset})` com o total; `changes()` igual |
| `SupabaseFavoritesRepository` (data, novo) | `set_favorite` e `list_my_favorites`; junta toques do mesmo lugar (300 ms, o último vence) e emite a mudança otimista em `changes()` **antes** da resposta; se falhar, emite a volta e devolve a falha (FR-003; research R1) |
| `FavoritesService` (data, novo) | chamadas ao Supabase pelo `guardSupabase` |
| `CatalogFavoritesRepository` | sai; o `DemoFavoritesRepository` continua no modo demonstração |
| `FavoritesViewModel` | estados `loading`, `success(places, total)`, `empty`, `failure`, `guest`; "Desfazer" por 4 s depois de tirar (FR-005), que chama `choose(favorite: true)`; carrega mais ao rolar |
| `FavoritesView` (CLI-50) | título com o total ("3 lugares"), cartão da busca, vazio com "Descobrir lugares", convite para entrar quando convidada (US-071, cenário 4) |

O coração do Início, do Descobrir (lista e mapa) e do perfil do lugar usa o mesmo
`choose` e ouve `changes()`; nenhuma dessas telas recarrega ao mudar (FR-002).

**Convidada (FR-007, regra 16):** o toque guarda a intenção (`PendingFavorite(placeId)`) na
memória do ViewModel da tela e abre o fluxo de entrada da spec 003 pela rota de origem; ao
voltar logada (e com o cadastro completo), o ViewModel conclui `choose(favorite: true)`.
Fechar o convite descarta a intenção. Nada vai ao servidor antes (spec, "Decisões técnicas").

### Feature `reviews` (nova)

Nasce dentro do app da cliente (só ela usa; o Negócios tem a dele, regra de extração do
`CLAUDE.md`, seção 4).

```text
lib/features/reviews/
├── domain/
│   ├── entities/        review_context.dart, my_review.dart, review_draft.dart,
│   │                    review_photo_draft.dart, place_reviews_page.dart, review_highlight.dart
│   ├── repositories/    reviews_repository.dart, store_review_repository.dart
│   └── use_cases/       submit_review.dart, maybe_ask_store_review.dart
├── data/
│   ├── models/          DTOs freezed das respostas do rpc-cliente.md
│   ├── mappers/         review_mapper.dart (DTO → entidade; datas no fuso do salão)
│   ├── services/        reviews_service.dart (RPCs), review_photo_service.dart
│   │                    (escolher, reduzir, enviar), store_review_service.dart
│   └── repositories/    supabase_reviews_repository.dart, demo_reviews_repository.dart,
│                        play_store_review_repository.dart, disabled_store_review_repository.dart
└── reviews_di.dart
```

`ReviewsRepository`:

| Método | RPC | Falhas |
|---|---|---|
| `context(String appointmentId) → Result<ReviewContext>` | `get_review_context` | `NotFoundFailure`, `UnauthenticatedFailure` |
| `uploadPhoto(ReviewPhotoDraft) → Result<UploadedPhoto>` | Storage `review-media` | `ValidationFailure(review_photo_too_large | review_photo_format)`, `NetworkFailure` |
| `submit(ReviewDraft) → Result<MyReview>` | `submit_review` | `ConflictFailure(review_window_closed | review_already_exists | review_not_allowed | photo_authorization_required | review_photo_invalid | account_deleted)` |
| `delete(String reviewId) → Result<void>` | `delete_my_review` | `NotFoundFailure` |
| `placeReviews(String placeId, {ReviewFilter filter, String? cursor}) → Result<PlaceReviewsPage>` | `get_public_place_reviews` | `NotFoundFailure`, `NetworkFailure` |

`SubmitReview` (use case, porque junta fotos e envio e tem regra): sobe as fotos que ainda não
subiram, uma por uma, com o progresso de cada uma; só com todas no ar chama `submit` com o
`requestId` do rascunho (gerado uma vez quando a tela abre, para o toque duplo e a nova
tentativa caírem na mesma avaliação, regra 13). Uma foto que falha deixa o rascunho como está,
com as outras já enviadas (FR-019; US-073, cenário 6).

`MaybeAskStoreReview` (use case): com `store_prompt_eligible`, chama
`StoreReviewRepository.claim(reviewId)` (`claim_store_review_prompt`) e, com `true`, pede o
quadro ao sistema; qualquer falha é engolida e registrada sem dado pessoal (FR-037, FR-038).
`DisabledStoreReviewRepository` (web, iPhone, `STORE_REVIEW_ENABLED = false`) nunca chama nada
(US-077, cenário 5).

Fotos (`ReviewPhotoService`): `image_picker` para galeria e câmera (ADR-0035) com
`maxWidth`/`maxHeight` 2048 e qualidade 82; a versão pequena de 800 px é feita com o pacote
`image` num isolate (já usado no workspace pela ferramenta de catálogo). Origem acima de 15 MB
ou formato fora de JPEG, PNG e WebP é recusada antes de reduzir. Permissão negada mostra onde
liberar e a avaliação continua sem foto (US-073, cenário 7).

### Telas da cliente

| Tela | ViewModel | O que muda |
|---|---|---|
| CLI-44 Avaliar (`appointments/ui/views/review_view.dart`) | `ReviewViewModel` (novo, troca o atual) | abre por `context` e mostra cada `state` (rpc-cliente.md); nota com a palavra de cada estrela; destaques; texto com contador de 500; até 3 fotos com progresso, tentar de novo e tirar; a declaração "Tenho autorização de quem aparece nestas fotos" só com foto (tirar todas esconde e desmarca); "Enviar avaliação" desligado sem nota ou sem a declaração, com o motivo; durante o envio, `PopScope(canPop: false)`, controles travados e anel no botão; falha mantém tudo com o aviso do DS-06; "Você já avaliou" com "Apagar avaliação" e confirmação |
| CLI-40 Anteriores (`appointments_view.dart`) e detalhe | `AppointmentsViewModel` | "Avaliar" por `can_review`; "Você avaliou" com a nota; "Substituída pela sua avaliação de …"; "A sua avaliação foi tirada do ar" com o motivo |
| CLI-24 aba Avaliações (`establishment/ui/widgets/reviews_tab.dart`) | `ReviewsViewModel` (passa a paginar) | média, número, barras e "As clientes destacam" só com 3 ou mais; filtros "Todas", "Com fotos" e nichos; vazio de filtro com "Ver todas"; esqueleto de linhas ao carregar mais; resposta do salão com a borda na cor do salão (`accentColor` pelos tokens do DS-02, escurecida quando falta contraste); fotos em tela cheia com descrição |
| Cartões de lugar (Início, Descobrir, mapa, Favoritos) | os atuais | "4,9 (128)" quando há nota; nada quando não há (FR-026) |
| CLI-13 Filtros | `FiltersViewModel` | "Melhor avaliados" de verdade; a linha "Nota" com os chips "4 ou mais" (`minRating: 4.0`) e "4,5 ou mais" (`4.5`), um de cada vez, que vira `p_min_rating` da busca (resposta P1; lugar sem nota não passa) |
| CLI-51 Notificações | `NotificationsViewModel` | os dois tipos novos, com o ícone e a rota de cada um ([avisos.md](avisos.md)) |
| CLI-62 Preferências | `NotificationPreferencesViewModel` (spec 006) | a chave "Como foi o atendimento" |
| CLI-64 Excluir conta | `DeleteAccountViewModel` | "As suas N avaliações continuam no ar, sem o seu nome. As fotos delas são apagadas." |

### Entidades que mudam

| Entidade | Mudança |
|---|---|
| `Appointment` | `rating` passa a vir do servidor; ganha `review` (`MyReviewSummary?`: situação, nota, data, motivo, data da substituta), `canReview` e `reviewDeadline` (o getter `canReview` calculado no app sai, regra 17) |
| `Review` (spec 002) | vai para `reviews/domain` como `PublicReview`: `authorInitials`, `serviceNames` (lista), `highlights`, `photos`, `reply` (`ReviewReply`: texto, nome do salão, editada); sai `category` (o filtro vem do servidor) |
| `PlaceReviews` | vira `PlaceReviewsPage` com `summary` (`RatingSummary?` nulo abaixo de 3), `filters`, `reviews`, `nextCursor`, `totalLive` |
| `ReviewPraise` | vira `ReviewHighlight` em `reviews/domain`, mesma ordem e valores |
| `NotificationPreferences` (spec 006) | `reviewInvitation` |
| `SearchFilters` (spec 004) | `minRating` (`null`, `4.0` ou `4.5`; resposta P1) |
| `AppointmentsRepository.review` | sai; a escrita é do `ReviewsRepository` |
| `PlaceRepository.getReviews` | sai; a leitura é do `ReviewsRepository.placeReviews` |

### Rotas

Sem rota nova: `ReviewRoute` (`/appointments/:id/review`) já existe e passa a abrir sozinha
por link (regra 15); `PlaceRoute` (`/places/:slug?tab=reviews`) já abre na aba. As duas são
alvo do toque nos avisos. A `ReviewRoute` aberta por convidada mostra o convite para entrar e
recarrega ao voltar (regra 16).

### Textos (ARB pt-BR)

| Chave | Texto |
|---|---|
| `reviewRatingWord1` a `5` | "Não gostei", "Poderia ser melhor", "Foi bom", "Gostei muito", "Adorei" |
| `reviewStarSemantics` | "{count} estrelas" / "1 estrela" |
| `reviewPhotoStatement` | "Tenho autorização de quem aparece nestas fotos" |
| `reviewPhotoStatementNeeded` | "Marque a autorização para enviar com fotos." |
| `reviewNameNotice` | "A avaliação aparece com o seu primeiro nome e a inicial do sobrenome." |
| `reviewNotYet` | "Você poderá avaliar depois do atendimento." |
| `reviewWindowClosed` | "O prazo para avaliar este atendimento terminou." |
| `reviewNotFound` | "Não encontramos este atendimento." |
| `reviewAlreadyDone` | "Você já avaliou este atendimento." |
| `reviewNoLongerAllowed` | "Este atendimento não pode mais ser avaliado." |
| `reviewYouRated` | "Você avaliou" |
| `reviewReplaced` | "Substituída pela sua avaliação de {date}." |
| `reviewTakenDown` | "A sua avaliação foi tirada do ar: {reason}" |
| `reviewDeleteConfirm` | "Apagar a sua avaliação? Ela sai do perfil do salão." |
| `reviewsHighlightsLine` | "As clientes destacam: {list}" |
| `reviewsFilterEmpty` | "Nenhuma avaliação com este filtro." + "Ver todas" |
| `reviewsReplyFrom` | "Resposta do {name}" |
| `reviewPhotoSemantics` | "Foto {index} de {count} da avaliação de {name}" |
| `reviewPhotoTooLarge`, `reviewPhotoFormat` | "Esta foto passa de 15 MB.", "Use uma foto em JPG, PNG ou WebP." |
| `favoritesCount` | "{count, plural, =1{1 lugar} other{{count} lugares}}" |
| `favoriteRemoved` | "Lugar tirado dos favoritos" + "Desfazer" |
| `favoritesLimitReached` | "Você chegou ao limite de 500 favoritos." |
| `filtersRatingTitle`, `filtersRating4`, `filtersRating45` | "Nota", "4 ou mais", "4,5 ou mais" (CLI-13, resposta P1) |
| `notificationPrefReviewInvitation` | "Como foi o atendimento" |
| `pushReviewInvitation` | "Como foi o seu atendimento no {place}?" |

As palavras das notas seguem o tom da marca e a CLI-44 ("Adorei" no 5); o dono pode trocar
qualquer texto na revisão das pranchas.

### Medição (FR-042, ADR-0023)

Eventos do PostHog, sem texto, nome, id da conta, id do salão em claro nem foto:

| Evento | Propriedades |
|---|---|
| `favorite_set` | `favorite` (bool), `screen` (`home`, `discover`, `map`, `place`, `favorites`) |
| `review_opened` | `from` (`past`, `notification`, `push`, `link`) |
| `review_submitted` | `rating`, `highlight_count`, `has_text`, `photo_count` |
| `review_failed` | `code` |
| `review_deleted` | — |
| `store_review_requested` | — |

### Testes do app da cliente

| Nível | O que cobre |
|---|---|
| unitário | mappers com os arquivos de `supabase/tests/fixtures/rpc`; junção de toques do coração (último vence, falha volta); `SubmitReview` (ordem, falha de uma foto, toque duplo pelo `requestId`); `MaybeAskStoreReview` (nota 3, 4 e 5; `false`; web e iPhone; falha engolida) com o relógio de teste; nome e iniciais |
| ViewModel (`bloc_test`) | `FavoritesViewModel` (todos os estados, desfazer, convidada, mais páginas); `ReviewViewModel` (cada `state` do contexto, nota, declaração, fotos, envio, falha, trava, apagar, volta logada); `ReviewsViewModel` (regra das 3, filtros, páginas, erro); preferências com a chave nova |
| widget | CLI-44, CLI-24, CLI-50, CLI-40 com carregando, vazio, erro e sucesso; fonte 2,0; leitor de tela nas estrelas, destaques e fotos; área de toque 48; `PopScope` durante o envio |
| E2E (Patrol) | E40 favoritar e ver no outro "aparelho" (nova sessão); E41 convidada favorita e volta; E42 avaliar com foto e ver no perfil; E43 link de avaliar fora do prazo e de outra conta ([quickstart.md](../quickstart.md)) |

## Horélia Negócios (`apps/negocios`, web no beta)

### Feature `reviews` (nova)

```text
lib/features/reviews/
├── domain/      entities (salon_review.dart, salon_reviews_page.dart, review_report.dart),
│                repositories/salon_reviews_repository.dart
├── data/        models, mappers, services/salon_reviews_service.dart,
│                repositories/supabase_salon_reviews_repository.dart
├── ui/          views/salon_reviews_view.dart (NGW-05), widgets (cartão, folha de resposta,
│                diálogo de pedido de análise), view_models/salon_reviews_view_model.dart,
│                reply_view_model.dart, report_view_model.dart
└── reviews_di.dart
```

`SalonReviewsRepository`: `list(establishmentId, {filter, cursor})`, `saveReply(reviewId,
body)`, `deleteReply(reviewId)`, `requestAnalysis(reviewId, reason, note)`, todos pelo
[rpc-salao-e-admin.md](rpc-salao-e-admin.md), com `Result`.

| Tela | O que mostra |
|---|---|
| NGW-05 Avaliações (rota `/e/:establishmentId/reviews`, como a `/e/:establishmentId/agenda`; item novo no menu ao lado da Agenda) | nota e número do salão com a frase "As clientes veem a nota a partir de 3 avaliações" quando falta; filtro "Todas" e "Sem resposta" com o número; cartões das mais novas para as mais antigas com a marca "Sem resposta"; a resposta embaixo; "Responder", "Editar", "Apagar resposta" e "Pedir análise" só com `can_reply`; o pedido aberto ou a decisão no cartão; avaliação tirada do ar marcada com o motivo |
| Folha de resposta | campo de até 500 com contador; "Publicar resposta" com a regra 13 (trava, anel, toque duplo envia uma vez, falha mantém o texto) |
| Diálogo "Pedir análise" | os seis motivos; nota obrigatória em "Outro"; "Enviar pedido" com a regra 13 |

Estados de cada tela: carregando (esqueleto), vazio ("Ainda sem avaliações. Elas aparecem
aqui depois dos atendimentos concluídos."), erro com "Tentar de novo".

Textos no ARB do Negócios; tokens do `horelia_ui`; a cor do salão só na borda da resposta, como
na cliente.

As barras de cada número de estrelas, "As clientes destacam" e o fuso do salão vêm da leitura
pública do lugar (`get_public_place_reviews`, [rpc-cliente.md](rpc-cliente.md)), a mesma da
CLI-24, pelo `SalonReviewsRepository.publicStats`. Salão sem lugar público (encerrado, suspenso)
não mostra barras nem destaques, e o fuso vem da agenda do salão (`get_salon_agenda`), como na
NGW-03; sem nenhuma das duas, a hora de São Paulo (`fallbackSalonZone`).

### Testes do Negócios

| Nível | O que cobre |
|---|---|
| unitário | mappers com as fixtures `list_salon_reviews*.json` |
| ViewModel | lista (filtros, páginas, profissional sem resposta), resposta (publicar, editar, apagar, falha, toque duplo), pedido (motivo, "Outro" com nota, aberto devolvido) |
| widget | NGW-05 nos quatro estados, com dona e com profissional; folha e diálogo travados durante a ação |
| E2E | E44 no Chrome: a dona responde e a resposta aparece na leitura pública ([quickstart.md](../quickstart.md)) |
