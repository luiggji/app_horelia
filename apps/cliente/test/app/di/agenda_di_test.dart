import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/features.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/features/appointments/appointments_di.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/supabase_appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/booking/data/repositories/demo_availability_repository.dart';
import 'package:horelia_cliente/features/booking/data/repositories/demo_booking_repository.dart';
import 'package:horelia_cliente/features/booking/data/repositories/routed_agenda_repositories.dart';
import 'package:horelia_cliente/features/booking/data/services/agenda_service.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/availability_repository.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/booking_repository.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_view_model.dart';
import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:horelia_cliente/features/notifications/data/repositories/demo_notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/data/repositories/supabase_notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/catalog_fixtures.dart';
import '../../helpers/fake_account.dart';
import '../../helpers/fake_supabase.dart';
import '../../helpers/flow_d_fixtures.dart';

void main() {
  GetIt configure({
    required bool realData,
    SupabaseClient? supabase,
    CatalogSource? catalog,
  }) {
    final container = GetIt.asNewInstance();
    addTearDown(container.reset);
    configureDependencies(
      registerAccount: registerFakeAccount,
      flavor: AppFlavor.dev,
      features: AppFeatures(realData: realData),
      supabase: supabase,
      catalog: catalog,
      container: container,
    );
    return container;
  }

  test('the real data switch on registers the real agenda', () {
    final container = configure(
      realData: true,
      supabase: FakeSupabase().client,
    );

    expect(usesRealAgenda(container), isTrue);
    expect(container<SupabaseClient>(), isA<SupabaseClient>());
    expect(container<AgendaService>(), isA<AgendaService>());
    expect(container<HoreliaRealtime>(), isA<HoreliaRealtime>());
    expect(
      container<AppointmentsRepository>(),
      isA<SupabaseAppointmentsRepository>(),
    );
    // Each draft goes to the agenda of its salon.
    expect(
      container<AvailabilityRepository>(),
      isA<RoutedAvailabilityRepository>(),
    );
    expect(container<BookingRepository>(), isA<RoutedBookingRepository>());
    expect(
      container<NotificationsRepository>(),
      isA<SupabaseNotificationsRepository>(),
    );
    // The demonstration places still read the demonstration agenda until
    // the catalog of spec 004 is real in this app.
    expect(
      container<DemoAppointmentsRepository>(),
      isA<DemoAppointmentsRepository>(),
    );
  });

  test('the switch off keeps the demonstration of spec 002', () {
    final container = configure(
      realData: false,
      supabase: FakeSupabase().client,
    );

    expect(usesRealAgenda(container), isFalse);
    expect(container.isRegistered<AgendaService>(), isFalse);
    expect(
      container<AppointmentsRepository>(),
      isA<DemoAppointmentsRepository>(),
    );
    expect(
      container<AvailabilityRepository>(),
      isA<DemoAvailabilityRepository>(),
    );
    expect(container<BookingRepository>(), isA<DemoBookingRepository>());
    expect(
      container<NotificationsRepository>(),
      isA<DemoNotificationsRepository>(),
    );
  });

  test('without a Supabase client it is the demonstration too', () {
    final container = configure(realData: true);

    expect(usesRealAgenda(container), isFalse);
    expect(container.isRegistered<SupabaseClient>(), isFalse);
    expect(
      container<AppointmentsRepository>(),
      isA<DemoAppointmentsRepository>(),
    );
  });

  test('the shared backend is registered once', () {
    final container = configure(
      realData: true,
      supabase: FakeSupabase().client,
    );
    final service = container<AgendaService>();

    registerAgendaBackend(container);

    expect(container<AgendaService>(), same(service));
  });

  group('real ids end to end', () {
    BookingDraft draftAt(String placeId) =>
        fridayDraft.copyWith(place: fridayDraft.place.copyWith(id: placeId));
    const realId = '7d3b5f0e-1c2a-4b6d-9e8f-0a1b2c3d4e5f';

    test(
      'a real salon goes to the database, a demonstration one does not',
      () async {
        final supabase = FakeSupabase()
          ..respond = (_) async => json200({
            'year': 2026,
            'month': 11,
            'today': '2026-11-11',
            'has_previous': false,
            'has_next': true,
            'days': <Object>[],
          });
        final container = configure(
          realData: true,
          supabase: supabase.client,
          catalog: FakeCatalogRpc().source,
        );
        final availability = container<AvailabilityRepository>();

        final real = await availability.daysWithSlots(
          draftAt(realId),
          year: 2026,
          month: 11,
        );
        expect(real, isA<Success<MonthAvailability>>());
        expect(supabase.requests, hasLength(1));
        expect(supabase.last.url.path, endsWith('/rpc/get_availability_month'));
        expect(supabase.lastBody['p_establishment_id'], realId);

        // The demonstration salon stays in the demonstration memory.
        await availability.daysWithSlots(
          draftAt(fridayDraft.place.id),
          year: 2026,
          month: 11,
        );
        expect(supabase.requests, hasLength(1));
      },
    );

    test(
      'the real catalog without the database refuses a real salon',
      () async {
        final container = configure(
          realData: true,
          catalog: FakeCatalogRpc().source,
        );

        final result = await container<BookingRepository>().book(
          draftAt(realId),
        );

        expect(
          (result.failureOrNull! as ConflictFailure).code,
          ConflictCodes.establishmentUnavailable,
        );
      },
    );
  });

  test('"Horário hoje" and "Quando" come with the real agenda', () async {
    final real = configure(
      realData: true,
      supabase: FakeSupabase().client,
      catalog: FakeCatalogRpc().source,
    );
    final catalogOnly = configure(
      realData: true,
      catalog: FakeCatalogRpc().source,
    );

    final withAgenda = real<DiscoverViewModel>();
    final withoutAgenda = catalogOnly<DiscoverViewModel>();
    addTearDown(withAgenda.close);
    addTearDown(withoutAgenda.close);

    expect(withAgenda.state.options.freeTime, isTrue);
    expect(withoutAgenda.state.options.freeTime, isFalse);
  });
}
