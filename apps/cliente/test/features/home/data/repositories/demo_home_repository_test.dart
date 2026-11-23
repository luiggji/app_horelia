import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/home/data/repositories/demo_home_repository.dart';
import 'package:horelia_cliente/features/home/domain/entities/home_feed.dart';
import 'package:horelia_core/horelia_core.dart';

HomeFeed _feedOf(Result<HomeFeed> result) =>
    (result as Success<HomeFeed>).value;

void main() {
  // 10:00 and 21:00 of a Friday in Santo Antônio da Platina.
  final morning = DateTime.utc(2026, 11, 20, 13);
  final evening = DateTime.utc(2026, 11, 21);

  DemoController demoAt(DateTime now, DemoSession session) {
    final demo = DemoController(latency: Duration.zero, clock: FixedClock(now))
      ..session.value = session;
    addTearDown(demo.dispose);
    return demo;
  }

  test('a guest sees the catalog and the places, nothing of her own', () async {
    final demo = demoAt(morning, DemoSession.guest);
    final feed = _feedOf(await DemoHomeRepository(demo).getHome());

    expect(feed.isGuest, isTrue);
    expect(feed.niches, DemoPlaces.niches);
    expect(feed.nearby.map((place) => place.name), [
      'Studio Bela Flor',
      'Espaço Dália',
      'Ateliê Íris',
    ]);
    expect(feed.nearby.any((place) => place.isFavorite), isFalse);
    expect(feed.nextAppointment, isNull);
    expect(feed.bookAgain, isEmpty);
    expect(feed.reminder, isNull);
    expect(feed.unreadNotifications, 0);
  });

  test('with an account, brings her name, appointment and reminders', () async {
    final demo = demoAt(morning, DemoSession.signedIn);
    final feed = _feedOf(await DemoHomeRepository(demo).getHome());

    expect(feed.isGuest, isFalse);
    expect(feed.firstName, 'Marina');
    expect(feed.avatarRef, DemoPlaces.avatar);
    expect(feed.unreadNotifications, 2);
    final next = feed.nextAppointment!;
    expect(next.id, DemoAppointments.nextId);
    expect(next.serviceName, 'Manicure em gel');
    expect(next.placeName, 'Studio Bela Flor');
    expect(next.professionalName, 'Bianca');
    expect(next.status, AppointmentStatus.confirmed);
    expect(next.imageRef, DemoPlaces.manicurePhoto);
    expect((next.start.day, next.start.hour), (20, 16));
    expect(feed.bookAgain, hasLength(2));
    expect(feed.reminder!.placeSlug, DemoPlaces.atelieIris.slug);
    expect(
      feed.nearby.singleWhere((place) => place.isFavorite).name,
      'Espaço Dália',
    );
  });

  test('the next appointment is the one Agendamentos has next', () async {
    final demo = demoAt(morning, DemoSession.signedIn);
    final home = DemoHomeRepository(demo);
    final appointments = DemoAppointmentsRepository(demo);
    addTearDown(appointments.dispose);

    // Cancelled there, it leaves Início: the next one comes up.
    await appointments.cancel(DemoAppointments.nextId, acceptLate: true);
    var next = _feedOf(await home.getHome()).nextAppointment!;
    expect(next.id, DemoAppointments.blowDryId);
    expect(next.serviceName, 'Escova modelada');
    expect(next.professionalName, 'Ana Paula');
    expect(next.imageRef, DemoPlaces.blowDryPhoto);
    expect((next.start.day, next.start.hour), (23, 15));

    // Her presence confirmed there shows here too.
    await appointments.confirmAttendance(DemoAppointments.blowDryId);
    next = _feedOf(await home.getHome()).nextAppointment!;
    expect(next.status, AppointmentStatus.attendanceConfirmed);

    // With none left, Início has no card for it.
    await appointments.cancel(DemoAppointments.blowDryId, acceptLate: true);
    next = _feedOf(await home.getHome()).nextAppointment!;
    expect(next.id, DemoAppointments.browsId);
    expect(next.status, AppointmentStatus.confirmed);
    expect(next.imageRef, DemoPlaces.browsPhoto);
    await appointments.cancel(DemoAppointments.browsId, acceptLate: true);
    expect(_feedOf(await home.getHome()).nextAppointment, isNull);
  });

  test('dates never fall in the past', () async {
    final demo = demoAt(evening, DemoSession.signedIn);
    final feed = _feedOf(await DemoHomeRepository(demo).getHome());

    // 21:00: the 16:00 appointment and today's free times are tomorrow.
    expect(feed.nextAppointment!.start.day, 21);
    for (final place in feed.nearby) {
      expect((place.nextFreeSlot!.day, place.nextFreeSlot!.hour), (21, 9));
    }
  });

  test('in the morning, the free times are today or tomorrow', () async {
    final demo = demoAt(morning, DemoSession.guest);
    final feed = _feedOf(await DemoHomeRepository(demo).getHome());
    final slots = {
      for (final place in feed.nearby)
        place.slug: (place.nextFreeSlot!.day, place.nextFreeSlot!.hour),
    };

    // The first free time of anyone of the team: this morning is taken.
    expect(slots, {
      'studio-bela-flor': (20, 16),
      'espaco-dalia': (20, 16),
      'atelie-iris': (21, 9),
    });
  });

  test('the time on the card follows the agenda of the team', () async {
    final demo = demoAt(morning, DemoSession.signedIn);
    final booked = demo.memory(() => DemoAppointments(morning)).appointments;
    // Take 16:30 today from Ana Paula and Bianca, the two free then.
    final start = ZonedDateTime.local(
      DemoPlaces.timeZone,
      2026,
      11,
      20,
      16,
      30,
    );
    final model = booked.firstWhere(
      (appointment) => appointment.id == DemoAppointments.blowDryId,
    );
    booked.add(
      model.copyWith(
        id: 'taken',
        start: start,
        end: start.add(const Duration(hours: 2)),
        services: [
          for (final service in model.services)
            service.copyWith(start: start, durationMinutes: 120),
        ],
      ),
    );

    final feed = _feedOf(await DemoHomeRepository(demo).getHome());
    final studio = feed.nearby.firstWhere(
      (place) => place.slug == 'studio-bela-flor',
    );

    expect(
      studio.nextFreeSlot,
      ZonedDateTime.local(DemoPlaces.timeZone, 2026, 11, 21, 9),
    );
  });

  test('the "empty" scenario has no place nearby', () async {
    final demo = demoAt(morning, DemoSession.guest)
      ..scenario.value = DemoScenario.empty;
    final feed = _feedOf(await DemoHomeRepository(demo).getHome());

    expect(feed.nearby, isEmpty);
    expect(feed.niches, isNotEmpty);
  });

  test('the "empty" scenario has no appointment, as Agendamentos', () async {
    final demo = demoAt(morning, DemoSession.signedIn)
      ..scenario.value = DemoScenario.empty;
    final feed = _feedOf(await DemoHomeRepository(demo).getHome());

    expect(feed.nextAppointment, isNull);
  });

  test('fails as the scenario says', () async {
    final demo = demoAt(morning, DemoSession.guest)
      ..scenario.value = DemoScenario.error;

    expect(
      await DemoHomeRepository(demo).getHome(),
      const Failure<HomeFeed>(ServerFailure()),
    );
  });
}
