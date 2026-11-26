import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/upcoming_appointments.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/home/domain/repositories/home_repository.dart';
import 'package:horelia_cliente/features/home/domain/use_cases/get_home_feed.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/flow_b_fixtures.dart';
import '../../../helpers/flow_e_fixtures.dart';

class _Home extends Mock implements HomeRepository;

class _Appointments extends Mock implements AppointmentsRepository;

/// Início with the real agenda (spec 005, T110).
void main() {
  late _Home home;
  late _Appointments appointments;

  setUp(() {
    home = _Home();
    appointments = _Appointments();
    when(() => home.getHome()).thenAnswer((_) async => Success(accountFeed));
    when(() => appointments.upcoming())
        .thenAnswer((_) async => Success(upcomingList));
    when(() => appointments.past()).thenAnswer((_) async => Success(pastList));
  });

  test('her next appointment and the last visit that happened', () async {
    final feed = (await GetHomeFeed(
      home,
      appointments: appointments,
    )()).valueOrNull!;

    final next = feed.nextAppointment!;
    expect(next.id, friday.id);
    expect(next.serviceName, friday.serviceNames.join(' · '));
    expect(next.placeName, friday.place.name);
    expect(next.start, friday.start);
    expect(next.professionalName, friday.professionalNames.join(', '));
    // "Agendar de novo" opens the place: she chooses again (rule 14).
    expect(feed.bookAgain.single.placeSlug, done.place.slug);
    expect(feed.bookAgain.single.serviceName, done.serviceNames.join(' · '));
    // The catalog of the feed stays.
    expect(feed.nearby, accountFeed.nearby);
    expect(feed.firstName, accountFeed.firstName);
  });

  test('nothing to come and nothing done: neither card', () async {
    when(() => appointments.upcoming())
        .thenAnswer((_) async => const Success(UpcomingAppointments()));
    when(() => appointments.past())
        .thenAnswer((_) async => Success([cancelled]));

    final feed = (await GetHomeFeed(
      home,
      appointments: appointments,
    )()).valueOrNull!;

    expect(feed.nextAppointment, isNull);
    expect(feed.bookAgain, isEmpty);
  });

  test('what does not load is left out, never the demonstration', () async {
    when(() => appointments.upcoming())
        .thenAnswer((_) async => const Failure(NetworkFailure()));
    when(() => appointments.past())
        .thenAnswer((_) async => const Failure(NetworkFailure()));

    final feed = (await GetHomeFeed(
      home,
      appointments: appointments,
    )()).valueOrNull!;

    expect(feed.nextAppointment, isNull);
    expect(feed.bookAgain, isEmpty);
  });

  test('a guest asks nothing of the agenda', () async {
    when(() => home.getHome()).thenAnswer((_) async => Success(guestFeed));

    final feed = await GetHomeFeed(home, appointments: appointments)();

    expect(feed.valueOrNull, guestFeed);
    verifyNever(() => appointments.upcoming());
  });

  test('without the real agenda the feed comes as it is', () async {
    final feed = await GetHomeFeed(home)();

    expect(feed.valueOrNull, accountFeed);
  });

  test('a feed that does not load says why', () async {
    when(() => home.getHome())
        .thenAnswer((_) async => const Failure(NetworkFailure()));

    final feed = await GetHomeFeed(home, appointments: appointments)();

    expect(feed.failureOrNull, isA<NetworkFailure>());
  });

  test('the photo of the service, else the logo, else none', () {
    final withPhoto = friday.copyWith(
      services: [
        friday.services.first.copyWith(imageRef: 'https://media.test/a.jpg'),
      ],
    );
    expect(
      GetHomeFeed.summaryOf(withPhoto).imageRef,
      'https://media.test/a.jpg',
    );
    final withLogo = friday.copyWith(
      place: friday.place.copyWith(logoRef: 'https://media.test/logo.jpg'),
    );
    expect(
      GetHomeFeed.rebookOf(withLogo).imageRef,
      'https://media.test/logo.jpg',
    );
    expect(GetHomeFeed.summaryOf(friday).imageRef, '');
  });

  test('the last visit that happened, latest first', () {
    expect(GetHomeFeed.lastDone(pastList), done);
    expect(GetHomeFeed.lastDone(<Appointment>[cancelled]), isNull);
  });
}
