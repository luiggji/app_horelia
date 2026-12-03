import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/app/config/maps_config.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/demo/demo_session_bridge.dart';
import 'package:horelia_cliente/app/di/account_backend.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/features.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_state.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_view_model.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/catalog_place_repository.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/demo_place_repository.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/profile/data/repositories/supabase_account_repository.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_view_model.dart';

import '../../helpers/catalog_fixtures.dart';
import '../../helpers/fake_account.dart';
import '../../helpers/fake_account_services.dart';
import '../../helpers/fake_supabase.dart';

void main() {
  test('registers the flavor and a new splash cubit each time', () async {
    final container = GetIt.asNewInstance();
    configureDependencies(
      registerAccount: registerFakeAccount,
      flavor: AppFlavor.stg,
      container: container,
    );

    expect(container<AppFlavor>(), AppFlavor.stg);
    expect(container<Analytics>(), isA<DisabledAnalytics>());
    expect(container<AppFeatures>(), const AppFeatures());
    final first = container<SplashViewModel>();
    final second = container<SplashViewModel>();
    expect(first, isNot(same(second)));

    await first.close();
    await second.close();
  });

  test('registers the real data switch it receives', () {
    final container = GetIt.asNewInstance();
    addTearDown(container.reset);
    configureDependencies(
      registerAccount: registerFakeAccount,
      flavor: AppFlavor.dev,
      features: const AppFeatures(realData: true),
      container: container,
    );

    expect(container<AppFeatures>().realData, isTrue);
  });

  group('the catalog (spec 004)', () {
    PlaceRepository places({required bool realData, bool withSource = true}) {
      final container = GetIt.asNewInstance();
      addTearDown(container.reset);
      configureDependencies(
        registerAccount: registerFakeAccount,
        flavor: AppFlavor.dev,
        features: AppFeatures(realData: realData),
        catalog: withSource ? FakeCatalogRpc().source : null,
        container: container,
      );
      return container<PlaceRepository>();
    }

    test('with the real data on, the real catalog beside the demo', () {
      expect(places(realData: true), isA<CatalogPlaceRepository>());
    });

    test('with it off, or without the source, all demonstration', () {
      expect(places(realData: false), isA<DemoPlaceRepository>());
      expect(
        places(realData: true, withSource: false),
        isA<DemoPlaceRepository>(),
      );
    });
  });

  group('the map of Descobrir (US-030, Q11)', () {
    Future<DiscoverOptions> options({
      required bool realData,
      MapsConfig maps = const MapsConfig(),
    }) async {
      final container = GetIt.asNewInstance();
      addTearDown(container.reset);
      configureDependencies(
        registerAccount: registerFakeAccount,
        flavor: AppFlavor.dev,
        features: AppFeatures(realData: realData),
        maps: maps,
        catalog: FakeCatalogRpc().source,
        container: container,
      );
      expect(container<MapsConfig>(), maps);
      final viewModel = container<DiscoverViewModel>();
      addTearDown(viewModel.close);
      return viewModel.state.options;
    }

    const androidKey = MapsConfig(
      hasAndroidKey: true,
      platform: MapsPlatform.android,
    );

    test('the real catalog with the key offers the real map', () async {
      final real = await options(realData: true, maps: androidKey);
      expect(real.map, isTrue);
      expect(real.realMap, isTrue);
    });

    test('the real catalog without the key shows only the list', () async {
      final real = await options(realData: true);
      expect(real.map, isFalse);
      expect(real.realMap, isFalse);
    });

    test('the demonstration keeps the illustrated map, key or not', () async {
      for (final maps in [const MapsConfig(), androidKey]) {
        final demo = await options(realData: false, maps: maps);
        expect(demo.map, isTrue);
        expect(demo.realMap, isFalse);
      }
    });
  });

  test('uses the app locator by default', () async {
    addTearDown(getIt.reset);
    configureDependencies(
      registerAccount: registerFakeAccount,
      flavor: AppFlavor.dev,
    );

    expect(getIt<AppFlavor>(), AppFlavor.dev);
  });

  test('the app registers the real account and copies its session', () async {
    final services = await FakeAccountServices.create();
    addTearDown(services.dispose);
    final container = GetIt.asNewInstance();
    addTearDown(container.reset);
    configureDependencies(
      registerAccount: supabaseAccount(
        supabase: FakeSupabase().client,
        device: services.device,
      ),
      flavor: AppFlavor.dev,
      container: container,
    );

    expect(container<AuthRepository>(), isA<SupabaseAuthRepository>());
    expect(
      container<AuthRepository>(),
      same(container<SupabaseAuthRepository>()),
    );
    expect(container<ProfileRepository>(), isA<SupabaseProfileRepository>());
    expect(container<AccountRepository>(), isA<SupabaseAccountRepository>());
    expect(container.isRegistered<DemoSessionBridge>(), isTrue);

    await container<AuthRepository>().continueAsGuest();
    await pumpEventQueue();
    expect(container<DemoController>().session.value, DemoSession.guest);
    expect(
      DemoSessionBridge.demoSessionOf(AuthSession.needsProfile),
      DemoSession.guest,
    );
  });
}
