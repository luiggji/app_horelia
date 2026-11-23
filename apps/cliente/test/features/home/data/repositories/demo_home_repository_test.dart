import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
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
    expect(next.serviceName, 'Manicure em gel');
    expect(next.status, AppointmentStatus.confirmed);
    expect((next.start.day, next.start.hour), (20, 16));
    expect(feed.bookAgain, hasLength(2));
    expect(feed.reminder!.placeSlug, DemoPlaces.atelieIris.slug);
    expect(
      feed.nearby.singleWhere((place) => place.isFavorite).name,
      'Espaço Dália',
    );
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

    expect(slots, {
      'studio-bela-flor': (20, 16),
      'espaco-dalia': (20, 17),
      'atelie-iris': (21, 9),
    });
  });

  test('the "empty" scenario has no place nearby', () async {
    final demo = demoAt(morning, DemoSession.guest)
      ..scenario.value = DemoScenario.empty;
    final feed = _feedOf(await DemoHomeRepository(demo).getHome());

    expect(feed.nearby, isEmpty);
    expect(feed.niches, isNotEmpty);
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
