import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/features.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/features/appointments/appointments_di.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/supabase_appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/booking/data/repositories/demo_availability_repository.dart';
import 'package:horelia_cliente/features/booking/data/repositories/demo_booking_repository.dart';
import 'package:horelia_cliente/features/booking/data/repositories/supabase_availability_repository.dart';
import 'package:horelia_cliente/features/booking/data/repositories/supabase_booking_repository.dart';
import 'package:horelia_cliente/features/booking/data/services/agenda_service.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/availability_repository.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/booking_repository.dart';
import 'package:horelia_cliente/features/notifications/data/repositories/demo_notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/data/repositories/supabase_notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/fake_account.dart';
import '../../helpers/fake_supabase.dart';

void main() {
  GetIt configure({required bool realData, SupabaseClient? supabase}) {
    final container = GetIt.asNewInstance();
    addTearDown(container.reset);
    configureDependencies(
      registerAccount: registerFakeAccount,
      flavor: AppFlavor.dev,
      features: AppFeatures(realData: realData),
      supabase: supabase,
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
    expect(
      container<AvailabilityRepository>(),
      isA<SupabaseAvailabilityRepository>(),
    );
    expect(container<BookingRepository>(), isA<SupabaseBookingRepository>());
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
}
