// The demonstration keeps working for the favorites (spec 007, T090): the
// demonstration places keep their hearts in memory, and nothing of the
// demonstration calls the database.
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/features.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/demo_favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/routed_favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/supabase_favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/favorites_di.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorite_hearts.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/catalog_fixtures.dart';
import '../helpers/fake_account.dart';
import '../helpers/fake_supabase.dart';
import '../helpers/recording_analytics.dart';

void main() {
  GetIt configure({
    required bool realData,
    SupabaseClient? supabase,
    Analytics analytics = const DisabledAnalytics(),
  }) {
    final container = GetIt.asNewInstance();
    addTearDown(container.reset);
    configureDependencies(
      registerAccount: registerFakeAccount,
      flavor: AppFlavor.dev,
      features: AppFeatures(realData: realData),
      supabase: supabase,
      catalog: FakeCatalogRpc().source,
      container: container,
      analytics: analytics,
    );
    return container;
  }

  test('without the real data, the favorites are all demonstration', () {
    final container = configure(realData: false);

    expect(usesRealFavorites(container), isFalse);
    expect(
      container<FavoritesRepository>(),
      same(container<DemoFavoritesRepository>()),
    );
    expect(container.isRegistered<SupabaseFavoritesRepository>(), isFalse);
    // The reads of the catalog add nothing of their own to the hearts.
    expect(localFavoriteChoice(container)('any'), isNull);
  });

  test('with the real data, a demonstration place never reaches the '
      'database', () async {
    final server = FakeSupabase();
    final container = configure(realData: true, supabase: server.client);
    container<DemoController>().session.value = DemoSession.signedIn;
    final favorites = container<FavoritesRepository>();
    expect(favorites, isA<RoutedFavoritesRepository>());

    final place = DemoPlaces.studioBelaFlor.id;
    expect(await favorites.choose(place, favorite: true), const Success(true));
    expect(
      await favorites.choose(place, favorite: false),
      const Success(false),
    );
    expect(await favorites.choose(place, favorite: true), const Success(true));

    expect(
      container<DemoController>().memory(DemoFavorites.new).placeIds,
      contains(place),
    );
    expect(server.requests, isEmpty);
    expect(localFavoriteChoice(container)(place), isNull);
  });

  test('the hearts of every screen tell favorite_set (FR-042)', () async {
    final analytics = RecordingAnalytics();
    final container = configure(realData: false, analytics: analytics);
    container<DemoController>().session.value = DemoSession.signedIn;

    final hearts = favoriteHeartsOf(container);
    expect(
      await hearts.tap(
        DemoPlaces.studioBelaFlor.id,
        isFavorite: false,
        screen: FavoriteScreen.map,
      ),
      FavoriteTap.done,
    );

    expect(analytics.described, ['favorite_set {favorite: true, screen: map}']);
  });
}
