import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/demo_place_repository.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/review.dart';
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
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/page_golden.dart';

class _Place extends MockCubit<PlaceState> implements PlaceViewModel;

class _Services extends MockCubit<ServicesState> implements ServicesViewModel;

class _Team extends MockCubit<TeamState> implements TeamViewModel;

class _Reviews extends MockCubit<ReviewsState> implements ReviewsViewModel;

class _Service extends MockCubit<ServiceDetailState>
    implements ServiceDetailViewModel;

class _Professional extends MockCubit<ProfessionalState>
    implements ProfessionalViewModel;

/// 10:00 of a Friday in Santo Antônio da Platina.
final Clock _clock = FixedClock(DateTime.utc(2026, 11, 20, 13));

/// [cubit] showing [state], as the ViewModel the provider asks for.
C _showing<C extends Cubit<Object?>>(MockCubit<Object?> cubit, Object? state) {
  when(() => cubit.state).thenReturn(state);
  when(() => cubit.isClosed).thenReturn(false);
  return cubit as C;
}

T _value<T>(Result<T> result) => (result as Success<T>).value;

/// The pages of flow C (CLI-20 to CLI-25), compared side by side with
/// `node tools/design/render_v2.cjs V2-CLI-2` (spec 002, T037).
void main() {
  late Place place;
  late List<Service> services;
  late List<Professional> team;
  late PlaceReviews reviews;
  late Place newPlace;

  setUpAll(() async {
    final demo = DemoController(latency: Duration.zero, clock: _clock)
      ..session.value = DemoSession.signedIn;
    final places = DemoPlaceRepository(demo);
    place = _value(await places.getPlace('studio-bela-flor'));
    services = _value(await places.getServices(place.id));
    team = _value(await places.getTeam(place.id));
    reviews = _value(await places.getReviews(place.id));
    demo.scenario.value = DemoScenario.empty;
    newPlace = _value(await places.getPlace('atelie-iris'));
  });

  Service service(String name) =>
      services.firstWhere((item) => item.name == name);

  Widget profile({
    Place? of,
    PlaceTab tab = PlaceTab.services,
    List<ServiceChoice> selection = const [],
    ReviewsState? reviewsState,
    bool collapsed = true,
    double scrolled = 0,
  }) => MultiBlocProvider(
    providers: [
      BlocProvider<PlaceViewModel>.value(
        value: _showing(
          _Place(),
          PlaceState.success(place: of ?? place, selection: selection),
        ),
      ),
      BlocProvider<ServicesViewModel>.value(
        value: _showing(_Services(), ServicesState.success(services: services)),
      ),
      BlocProvider<TeamViewModel>.value(
        value: _showing(_Team(), TeamState.success(team)),
      ),
      BlocProvider<ReviewsViewModel>.value(
        value: _showing(
          _Reviews(),
          reviewsState ?? ReviewsState.success(reviews: reviews),
        ),
      ),
    ],
    child: PlaceContent(
      clock: _clock,
      initialTab: tab,
      loadOnOpen: false,
      ownsTabViewModels: false,
      startCollapsed: collapsed,
      initialTabScroll: scrolled,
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

  group('flow C pages', () {
    pageGolden('cli_20_place_services', page: () => profile(collapsed: false));

    pageGolden(
      'cli_20_place_services_selected',
      page: () => profile(
        selection: [
          ServiceChoice(service: service('Escova modelada')),
          ServiceChoice(service: service('Manicure em gel')),
        ],
      ),
    );

    pageGolden(
      'cli_21_service',
      page: () => BlocProvider<ServiceDetailViewModel>.value(
        value: _showing(
          _Service(),
          ServiceDetailState.success(
            choice: ServiceChoice(
              service: service('Progressiva'),
              optionId: 'medio',
            ),
          ),
        ),
        child: const ServiceDetailContent(
          placeName: 'Studio Bela Flor',
          loadOnOpen: false,
        ),
      ),
    );

    pageGolden('cli_22_place_team', page: () => profile(tab: PlaceTab.team));

    pageGolden(
      'cli_23_professional',
      page: () => professional(
        ProfessionalContent(
          slug: 'studio-bela-flor',
          clock: _clock,
          loadOnOpen: false,
        ),
      ),
    );

    pageGolden(
      'cli_23_portfolio_photo',
      page: () => professional(
        const PortfolioPhotoContent(
          slug: 'studio-bela-flor',
          itemId: 'ana-3',
          loadOnOpen: false,
        ),
      ),
    );

    pageGolden(
      'cli_24_place_reviews',
      page: () => profile(tab: PlaceTab.reviews),
    );

    pageGolden(
      'cli_24_place_reviews_empty',
      page: () => profile(
        of: newPlace,
        tab: PlaceTab.reviews,
        reviewsState: const ReviewsState.empty(),
      ),
    );

    pageGolden('cli_25_place_about', page: () => profile(tab: PlaceTab.about));

    pageGolden(
      'cli_25_place_about_scrolled',
      page: () => profile(tab: PlaceTab.about, scrolled: 582),
    );
  });

  // What is fixed at the bottom, on phones whose system bar is not the 34
  // of the V2 frames.
  group('flow C pages on Android', () {
    pageGolden(
      'cli_20_place_services_selected_android',
      insets: androidInsets,
      page: () => profile(
        selection: [
          ServiceChoice(service: service('Escova modelada')),
          ServiceChoice(service: service('Manicure em gel')),
        ],
      ),
    );

    pageGolden(
      'cli_23_portfolio_photo_android_gesture',
      insets: androidGestureInsets,
      page: () => professional(
        const PortfolioPhotoContent(
          slug: 'studio-bela-flor',
          itemId: 'ana-3',
          loadOnOpen: false,
        ),
      ),
    );
  });
}
