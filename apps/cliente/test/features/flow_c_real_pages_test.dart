import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/establishment/data/mappers/public_catalog_mapper.dart';
import 'package:horelia_cliente/features/establishment/data/models/public_catalog_models.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/ui/place_tab.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/place_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/place_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/professional_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/professional_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/service_detail_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/service_detail_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/services_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/services_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/team_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/team_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/views/place_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/portfolio_photo_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/professional_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/service_detail_view.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/place_reviews_page.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations_pt.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/catalog_fixtures.dart';
import '../helpers/page_golden.dart';
import '../helpers/place_reviews_fixtures.dart';

class _Place extends MockCubit<PlaceState> implements PlaceViewModel;

class _Services extends MockCubit<ServicesState> implements ServicesViewModel;

class _Team extends MockCubit<TeamState> implements TeamViewModel;

class _Reviews extends MockCubit<ReviewsState> implements ReviewsViewModel {
  @override
  Future<void> loadMore() async {}
}

class _Service extends MockCubit<ServiceDetailState>
    implements ServiceDetailViewModel;

class _Professional extends MockCubit<ProfessionalState>
    implements ProfessionalViewModel;

/// 10:00 of a Friday in Santo Antônio da Platina.
final Clock _clock = FixedClock(DateTime.utc(2026, 11, 20, 13));

/// The longest texts the catalog takes (spec 004, contracts/app.md "Golden
/// de página"): the name of a salon (80), a service (60) and a specialty of
/// the team (40).
const String _longPlace =
    'Espaço de Beleza e Bem-Estar Maria Aparecida dos Santos Oliveira · '
    'Vila Operária';
const String _longService =
    'Progressiva orgânica com hidratação e cauterização dos fios.';
const String _longSpecialty = 'Trancista e cabeleireira de cabelos afro';
const String _longProfessional = 'Maria Aparecida dos Santos Oliveira Lima';

const String _staff2Id = '66666666-6666-4666-8666-666666666666';
const String _service3Id = '77777777-7777-4777-8777-777777777777';

/// The pictures of the bucket, drawn from the demonstration assets so the
/// golden loads them; everything else is the real shape of the answers.
String _assetOf(String path) => switch (path) {
  'places/flor/capa.jpg' ||
  'places/flor/capa.sm.jpg' => 'assets/demo/capa-studio-bela-flor.jpg',
  'places/flor/espaco.jpg' ||
  'places/flor/espaco.sm.jpg' => 'assets/demo/espaco-bela-flor-1.jpg',
  'places/flor/logo.jpg' ||
  'places/flor/logo.sm.jpg' => 'assets/demo/lugar-studio-bela-flor.jpg',
  'services/progressiva.jpg' ||
  'services/progressiva.sm.jpg' => 'assets/demo/servico-progressiva.jpg',
  'staff/ana.jpg' || 'staff/ana.sm.jpg' => 'assets/demo/pro-ana-paula.jpg',
  'portfolio/penteado.jpg' => 'assets/demo/portfolio-ana-3-grande.jpg',
  'portfolio/penteado.sm.jpg' => 'assets/demo/portfolio-ana-3.jpg',
  _ => 'assets/demo/nicho-cabelo.jpg',
};

final PublicCatalogMapper _mapper = PublicCatalogMapper(
  mediaUrl: _assetOf,
  l10n: AppLocalizationsPt(),
);

/// `get_public_place` of a salon with the longest name, a long street and
/// no reviews summary yet (the board fixture gives the reviews tab its own).
Place _realPlace() => _mapper.place(
  PublicPlaceDto.fromJson({
    ...placeJson(closedDays: const []),
    'name': _longPlace,
    'initials': 'EB',
    'tagline': 'Cuidado de verdade, sem pressa, para todos os tipos de cabelo.',
    'description':
        'Atendemos cabelos crespos, cacheados e lisos, unhas e sobrancelhas '
        'num espaço amplo e acessível, perto da praça da matriz.',
    'street': 'Avenida Doutor Antônio Carlos de Oliveira Mendes',
    'street_number': '1234',
    'address_complement': 'Sala 2, piso superior',
    'district': 'Vila Operária',
    'rating': 4.8,
    'review_count': 37,
  }),
);

/// "Serviço público" with the longest name, with and without options.
List<Service> _realServices() => [
  _mapper.service(
    PublicServiceDto.fromJson({
      ...serviceJson(withOptions: true, withPhoto: true, priceMode: 'from'),
      'name': _longService,
      'photo': photoJson('s1', 'services/progressiva.jpg'),
      'preparation_note':
          'Venha com o cabelo lavado e sem creme; a avaliação é no salão.',
    }),
  ),
  _mapper.service(PublicServiceDto.fromJson(serviceJson())),
  _mapper.service(
    PublicServiceDto.fromJson({
      ...serviceJson(id: _service3Id, priceMode: 'on_evaluation'),
      'niche_code': 'trancas',
      'niche_name': 'Tranças e penteados afro',
      'name': 'Box braids com cabelo sintético até a cintura e acabamento',
      'price_cents': null,
      'duration_minutes': 300,
    }),
  ),
];

/// "Profissional pública": the longest name and specialty, and one without
/// a photo.
List<Professional> _realTeam() => [
  _mapper.professional(
    PublicStaffDto.fromJson({
      ...staffJson(roleShort: _longSpecialty, bio: 'Há 12 anos com tranças.'),
      'display_name': _longProfessional,
      'role_long': '$_longSpecialty, box braids e nagô',
      'service_ids': [serviceId, _service3Id],
    }),
  ),
  _mapper.professional(
    PublicStaffDto.fromJson({
      ...staffJson(roleShort: 'Manicure e designer de sobrancelhas'),
      'id': _staff2Id,
      'display_name': 'Bianca Ferreira',
      'photo': null,
      'portfolio': <Object?>[],
    }),
  ),
];

/// The first page of CLI-24, with the photos of Juliana from the assets so
/// they load in the golden.
final PlaceReviewsPage _reviews = boardPage.copyWith(
  reviews: [
    juliana.copyWith(
      photos: [
        for (final name in ['avaliacao-foto-1', 'avaliacao-foto-2'])
          ReviewPhoto(
            url: 'assets/demo/$name.jpg',
            smallUrl: 'assets/demo/$name.jpg',
            width: 4,
            height: 3,
          ),
      ],
    ),
    renata,
  ],
);

/// [cubit] showing [state], as the ViewModel the provider asks for.
C _showing<C extends Cubit<Object?>>(MockCubit<Object?> cubit, Object? state) {
  when(() => cubit.state).thenReturn(state);
  when(() => cubit.isClosed).thenReturn(false);
  return cubit as C;
}

/// The pages of flow C (CLI-20 to CLI-25) with the real catalog: answers in
/// the shape of contracts/public-read.md, read by the real mapper, with the
/// longest texts, on the three phone sizes and with 1.3× text (spec 004,
/// T095, SC-010). No text may be cut on any of them.
void main() {
  final place = _realPlace();
  final services = _realServices();
  final team = _realTeam();

  test('the texts are at the limits of the catalog', () {
    expect(_longPlace.length, 80);
    expect(_longService.length, 60);
    expect(_longSpecialty.length, 40);
    expect(place.name, _longPlace);
    expect(services.first.name, _longService);
    expect(team.first.role, _longSpecialty);
  });

  Widget profile({PlaceTab tab = PlaceTab.services, bool collapsed = true}) =>
      MultiBlocProvider(
        providers: [
          BlocProvider<PlaceViewModel>.value(
            value: _showing(_Place(), PlaceState.success(place: place)),
          ),
          BlocProvider<ServicesViewModel>.value(
            value: _showing(
              _Services(),
              ServicesState.success(services: services),
            ),
          ),
          BlocProvider<TeamViewModel>.value(
            value: _showing(_Team(), TeamState.success(team)),
          ),
          BlocProvider<ReviewsViewModel>.value(
            value: _showing(
              _Reviews(),
              ReviewsState.success(page: _reviews, reviews: _reviews.reviews),
            ),
          ),
        ],
        child: PlaceContent(
          clock: _clock,
          initialTab: tab,
          loadOnOpen: false,
          ownsTabViewModels: false,
          startCollapsed: collapsed,
        ),
      );

  Widget professional(Widget child) =>
      BlocProvider<ProfessionalViewModel>.value(
        value: _showing(
          _Professional(),
          ProfessionalState.success(
            place: place,
            professional: team.first,
            services: services,
          ),
        ),
        child: child,
      );

  group('flow C pages with the real catalog at the limits', () {
    pageGolden(
      'cli_20_real_place_services',
      devices: true,
      page: () => profile(collapsed: false),
    );

    pageGolden(
      'cli_21_real_service',
      devices: true,
      page: () => BlocProvider<ServiceDetailViewModel>.value(
        value: _showing(
          _Service(),
          ServiceDetailState.success(
            choice: ServiceChoice(service: services.first, optionId: 'v2'),
          ),
        ),
        child: const ServiceDetailContent(
          placeName: _longPlace,
          loadOnOpen: false,
        ),
      ),
    );

    pageGolden(
      'cli_22_real_place_team',
      devices: true,
      page: () => profile(tab: PlaceTab.team),
    );

    pageGolden(
      'cli_23_real_professional',
      devices: true,
      page: () => professional(
        ProfessionalContent(slug: place.slug, clock: _clock, loadOnOpen: false),
      ),
    );

    pageGolden(
      'cli_23_real_portfolio_photo',
      devices: true,
      page: () => professional(
        PortfolioPhotoContent(
          slug: place.slug,
          itemId: 'f1',
          loadOnOpen: false,
        ),
      ),
    );

    pageGolden(
      'cli_24_real_place_reviews',
      devices: true,
      page: () => profile(tab: PlaceTab.reviews),
    );

    pageGolden(
      'cli_25_real_place_about',
      devices: true,
      page: () => profile(tab: PlaceTab.about),
    );
  });
}
