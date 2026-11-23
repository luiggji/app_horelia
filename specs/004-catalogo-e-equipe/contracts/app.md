# Contrato: o app da cliente com o catálogo real

As telas CLI-10 a CLI-25 passam a ler os dados reais pelas mesmas interfaces de
repositório da spec 002 (FR-039), no padrão do ADR-0024: a View fala com o ViewModel, o
ViewModel com o repositório, o repositório com um service que embrulha o Supabase. Nenhuma
tela é redesenhada; os estados que a V2 não desenhou usam os avisos do DS-06.

## Chave dos dados reais e "Em breve" (Q12, FR-050)

| Nome | Onde | Valor |
|---|---|---|
| `HORELIA_REAL_DATA` | `--dart-define-from-file=config/<env>.json` | `true` ou `false`; sem o campo, vale o padrão do flavor: ligada em `dev` e `stg`, desligada em `prod` |

Uma chave só para catálogo **e** agenda reais, como o plano da spec 005 assumiu: cada
`<feature>_di.dart` registra a implementação real ou a de demonstração conforme ela.

- `AppFeatures` (em `app/`) lê a chave uma vez e é registrada no get_it. Os
  `config/*.example.json` ganham o campo (`true` em `dev` e `stg`, `false` em `prod`).
- **Chave desligada**: o app fica exatamente como na spec 002 (tudo de demonstração).
- **Chave ligada**: o catálogo é real (abaixo). Até a implementação da spec 005,
  agendar num salão real mostra "Em breve"; a 005, sob a mesma chave, troca a agenda de
  demonstração pela real e tira esse estado. O `BookingViewModel` e o `WaitlistViewModel` ganham o estado `comingSoon`: o
  passo "Com quem?" (ou a lista de espera), aberto por botão ou por link, mostra o aviso
  do DS-06 "O agendamento por aqui chega em breve." com a saída para o perfil do salão.
  Os botões "Agendar" e "Agendar este serviço" continuam como estão.
- Quando a spec 005 ficar pronta, a chave liga em todos os builds e a demonstração do
  catálogo sai do app. Até lá o `tools/quality/check_no_demo.sh` continua barrando o build
  de loja (as fotos e os dados de demonstração ainda estão no app), e o `prod` não sai.

## Como a demonstração e o real convivem (chave ligada)

| Repositório | Fonte |
|---|---|
| `PlaceRepository` | `CatalogPlaceRepository`: um id ou endereço dos três salões de demonstração (`place-studio-bela-flor`, `studio-bela-flor`...; ids que não são UUID) vai para o `DemoPlaceRepository`; o resto, para o `SupabasePlaceRepository` |
| `SearchRepository` | `SupabaseSearchRepository`: só salões reais; buscas recentes no aparelho |
| `HomeRepository` | `CatalogHomeRepository`: nichos e "Perto de você" reais; saudação, próximo agendamento, "Agendar de novo", lembrete e notificações continuam da demonstração (com a ponte de sessão da spec 003, R17) |
| `FavoritesRepository` | demonstração, em memória; para salões reais, ver a pergunta P3 do plano |
| `AvailabilityRepository`, `BookingRepository`, `AppointmentsRepository` | demonstração até a spec 005 (que registra os reais pela mesma chave); salão real cai no `comingSoon` antes de chegar a eles |
| `PermissionsRepository` | a localização passa a ser real (`geolocator`, ADR-0028); notificações continuam de demonstração |

Assim os agendamentos de demonstração continuam abrindo os salões de demonstração, e o
dono vê os salões de teste da nuvem nas listas. Um endereço real igual a um dos três da
demonstração iria para a demonstração: os salões de teste da nuvem usam nomes "Teste ·"
(Q12b), e o roteamento é coberto por teste.

## Camadas novas

```text
apps/cliente/lib/
├── app/
│   ├── features.dart                     # AppFeatures (chave dos dados reais)
│   └── di/injector.dart                  # registra SupabaseClient e as fontes (só acrescenta)
├── features/establishment/data/
│   ├── services/public_catalog_service.dart   # chama as funções de public-read.md
│   ├── models/                                # DTOs freezed + json_serializable
│   ├── mappers/                               # DTO → entidade
│   └── repositories/supabase_place_repository.dart, catalog_place_repository.dart
├── features/discover/data/
│   ├── services/recent_searches_store.dart    # shared_preferences (ADR-0026)
│   └── repositories/supabase_search_repository.dart
├── features/home/data/repositories/catalog_home_repository.dart
├── features/permissions/data/
│   ├── services/device_location_service.dart  # geolocator (ADR-0028), arredonda a 3 casas
│   └── repositories/device_permissions_repository.dart
└── features/discover/ui/widgets/google_discover_map.dart   # US-030 (ADR-0028)
```

- Toda chamada passa por `guardSupabase` (ADR-0019). `PostgrestException` com `P0001`
  vira `ConflictFailure(code)`; leitura que volta nula vira `NotFoundFailure`.
- O service monta os endereços das fotos com `storage.from('catalog-media').getPublicUrl`.
- `json_annotation` e `json_serializable` entram no app (já decididos na seção 3 do
  `CLAUDE.md`, sem ADR novo).
- O app não guarda o catálogo entre aberturas (FR-063): só o cache de imagens em memória
  do Flutter, que some com o app.

## O que muda nas entidades

As mudanças da tabela da spec ("O que muda nas interfaces da spec 002") e as que o plano
acrescenta (marcadas). Cada uma muda junto com a tela que a usa, no mesmo commit.

| Entidade | Muda | Tela que ajusta |
|---|---|---|
| `PlaceSummary`, `Place` | `distanceMeters` passa a `int?`: sem localização o cartão e o topo escondem a distância (Q10a) | cartão do lugar, topo do perfil, aba Sobre |
| `PlaceAddress` | `street` passa a `String?`; ganha `city` | aba Sobre; "Como chegar" some no `home_service` (FR-047) |
| `PlaceIdentity` | `tagline` passa a `String?` | topo do perfil, aba Sobre |
| `Place` | ganha `closedDays` (dias locais fechados dos próximos 14 dias): o plano escolhe trazer os fechamentos, e `openStatus(nowUtc)` passa a considerá-los (FR-028) | topo do perfil, aba Sobre |
| `DayHours` (**acrescentado pelo plano**) | troca `opensAt` e `closesAt` por `ranges` (uma ou mais faixas), porque o horário tem pausa de almoço (FR-023; US-023, cenário 2: 12h30 fechado, "abre às 13:00") | aba Sobre ("09:00 às 12:00 e 13:00 às 18:00"), topo do perfil |
| `Place` | ganha `goesToClient` (Q7) | aba Sobre |
| `Place` (**acrescentado pelo plano**) | ganha `hasServices`: o salão aprovado sem serviço visível abre com "sem serviços no momento" (Q9d) | aba Serviços, topo do perfil |
| `Service` | `imageRef` recebe a imagem do nicho quando o serviço não tem foto (FR-012) | nenhuma (já é obrigatório) |
| `Professional` | `role` e `bio` podem vir vazios, e a tela esconde o que vier vazio | aba Equipe, página da profissional |
| `PortfolioItem` | `serviceId` vem vazio quando o serviço saiu do ar ou ela deixou de fazê-lo | foto do portfólio: sem "Agendar este serviço" |
| `PlacePhoto` | `description` recebe o texto automático quando o salão não escreveu (FR-033) | nenhuma |
| `Niche`, `ServiceSuggestion` | `Niche.id` é o código do nicho da Horélia; `ServiceSuggestion.name` é o nome do tipo de serviço | nenhuma |
| `SearchResults` (**acrescentado pelo plano**) | ganha `locationKnown`: sem localização, "Mais perto" e "Distância de você" ficam desligados, com o convite para ligar (Q10a) | Descobrir, filtros |
| `SearchFilters` (**acrescentado pelo plano**) | ganha `area` (centro e raio) opcional, para "Buscar nesta área" no mapa real (US-030) | mapa do Descobrir |

Sem mudança de forma, com outra origem: `rating` e `reviewCount` (avaliações; vazios),
`nextFreeSlot` (spec 005; vazio), `freeCancelHours` e `lateToleranceMinutes` (spec 005;
vazios), `isFavorite` (favoritos; demonstração).

**Texto automático das fotos** (CHK013), do ARB, montado no mapper:

| Foto | Texto |
|---|---|
| galeria e capa | "Foto {n} de {total} do {salão}" |
| serviço | "Foto do serviço {serviço}" |
| profissional | "Foto de {nome}" |
| portfólio | "{título}, trabalho de {nome}" |

## Busca, localização e mapa

- **Localização**: a tela de permissão do fluxo A passa a pedir a permissão de verdade
  (Android: aproximada e precisa, aceitando a aproximada; iPhone: "durante o uso"). O
  `DeviceLocationService` lê a posição com tempo máximo de 5 s e arredonda a três casas
  antes de qualquer uso. Nada de localização vai para o Sentry, o PostHog, os logs ou o
  aparelho (FR-046, SC-011). Negada ou desligada: busca pela cidade padrão (Q10a).
- **Buscas recentes**: até seis, só no aparelho (`shared_preferences`, ADR-0026), apagadas
  por "Limpar" e na exclusão da conta (a lista de dados do aparelho da spec 003, R16).
- **Filtros com a chave ligada**: os desta spec funcionam no servidor. "Horário hoje" e a
  seção "Quando": pergunta P2 do plano.
- **Mapa real** (US-030, Q11): `google_maps_flutter` (ADR-0028), com o estilo de mapa da
  Horélia e os pinos desenhados pelo `horelia_ui` (só tokens). Os mesmos resultados e
  filtros da lista; pino tocado em ameixa e o cartão embaixo (`padroes-ux.md`, 6);
  "Buscar nesta área" refaz a busca com `area`. Sem a chave do mapa da plataforma no
  `config/<env>.json`, a troca Lista e Mapa some com o catálogo real (cenário 4); com a
  demonstração, continua o mapa ilustrado.
- **Links do perfil**: "Como chegar", WhatsApp e Instagram abrem fora do app com o
  `url_launcher` (ADR-0026, da spec 003) quando ele já estiver no app; até lá, continua o
  aviso de link externo da spec 002.

## Testes do app

| Nível | O quê |
|---|---|
| Unitário | mappers (endereço do `home_service`, imagem do nicho, texto automático das fotos, `serviceId` vazio, opções com preços iguais e diferentes); `PublicCatalogService` (parâmetros, coordenadas arredondadas, `POST`); `CatalogPlaceRepository` (demonstração e real); `RecentSearchesStore`; `DeviceLocationService` (negada, desligada, tempo esgotado, arredondamento); `AppFeatures` (padrão por flavor e campo do config) |
| Unitário, mesma tabela do banco | `Place.openStatus` com faixas, almoço, fechamento, feriado, virada do dia e um fuso com horário de verão, com os mesmos casos de `109_open_now` |
| ViewModel (`bloc_test`) | Descobrir com e sem localização; filtros que o servidor recusa; busca sem resultado com alternativas; perfil "sem serviços no momento"; `comingSoon` no agendamento e na lista de espera; todos os estados |
| Widget | cada tela em carregando, vazio, sem internet e erro com dados no formato real; sem distância; sem rua e sem "Como chegar"; sem frase; especialidade e apresentação vazias; textos no limite de tamanho com fonte em 2× (CHK031); serviço, profissional e foto que não valem mais |
| Golden (`horelia_ui`) | pinos do mapa (normal e tocado) em fonte 1× e 2×; aviso "Em breve" |
| Golden de página (`WORKFLOW.md` 4.4a) | Início, Descobrir, busca, perfil (cada aba), serviço e página da profissional com dados no formato real e textos no limite (nome de salão de 80, serviço de 60, especialidade de 40), nos três tamanhos de celular e com fonte 1,3×: **nenhum texto com reticências** (a regra do `design-system.md`; nome, serviço, endereço e título quebram linha), nada embaixo da barra do sistema |
| Ponta a ponta (Patrol, ADR-0026) | contra a pilha local com a planilha de exemplo importada: buscar sem acento e com erro de digitação, filtrar, abrir o perfil, as abas, a página da profissional e a foto do portfólio, tocar em "Agendar este serviço" e ver "Em breve"; o mesmo com a localização negada |

## Casos do `WORKFLOW.md` 4.5

| Caso | Nesta spec |
|---|---|
| Aberta por link, sozinha | perfil, serviço, profissional e foto do portfólio abertos sem tela embaixo voltam para o perfil do salão ou para o Descobrir |
| Link com parâmetro ruim | endereço que não existe ou de salão fora do ar; serviço pausado, excluído ou tirado do ar; profissional desativada; foto tirada do ar ou apagada; aba que não existe: estado claro com saída |
| Fuso | "Aberto agora", "fecha às" e o horário de hoje com o `Clock` injetado e o fuso do salão, com o aparelho em outro fuso |
| Trocar uma escolha anterior | mudar filtro, ordem ou texto refaz a busca e limpa o lugar tocado no mapa |
| Falha da ação | busca sem internet ou com erro mantém o texto e os filtros para tentar de novo |
| Convidada e conta | coração de favorito como convidada: o mesmo da spec 002, sem mudança |
| Voltar durante a ação, toque duplo, controles durante a ação | **não se aplicam no app da cliente**: as telas desta spec só leem (a única escrita é a busca recente, local). Do lado do banco, as funções `save_*` aceitam o `id` do cliente, então gravar duas vezes não duplica |
| Disputa de horário | **não se aplica**: agendar é da spec 005 |
