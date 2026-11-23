import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_account.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_data.dart';
import 'package:horelia_cliente/demo/demo_notifications.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/demo_favorites_repository.dart';
import 'package:horelia_cliente/features/home/domain/entities/home_feed.dart';
import 'package:horelia_cliente/features/home/domain/repositories/home_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [HomeRepository] of the demonstration: the Início of the V2 screens, with
/// dates relative to today. The "empty" scenario brings no place nearby and
/// no appointment. The next appointment is read from the memory Agendamentos
/// changes, so one cancelled or moved there is not shown here as it was.
class DemoHomeRepository implements HomeRepository {
  DemoHomeRepository(this._demo);

  final DemoController _demo;

  @override
  Future<Result<HomeFeed>> getHome() => _demo.respond(() {
    final now = _demo.clock.nowUtc();
    final saved = _demo.memory(DemoFavorites.new).placeIds;
    // What the client booked takes its time from the agenda of the places.
    final booked = _demo.memory(() => DemoAppointments(now)).appointments;
    final signedIn = _demo.session.value == DemoSession.signedIn;
    final nearby = _demo.scenario.value == DemoScenario.empty
        ? <DemoPlace>[]
        : DemoPlaces.all;
    final places = [
      for (final place in nearby)
        place.summary(
          now,
          isFavorite: signedIn && saved.contains(place.id),
          booked: booked,
        ),
    ];
    if (!signedIn) {
      return HomeFeed(niches: DemoPlaces.niches, nearby: places);
    }
    final fullName =
        _demo.memory(DemoAccount.new).profile?.name.value ?? DemoData.fullName;
    return HomeFeed(
      niches: DemoPlaces.niches,
      nearby: places,
      firstName: fullName.split(' ').first,
      avatarRef: DemoPlaces.avatar,
      unreadNotifications: DemoNotifications.all(
        now,
        read: _demo.memory(DemoNotificationsMemory.new).readIds,
      ).where((notification) => !notification.read).length,
      nextAppointment: _nextAppointment(now),
      bookAgain: [
        RebookSuggestion(
          serviceName: 'Escova modelada',
          placeName: DemoPlaces.espacoDalia.name,
          placeSlug: DemoPlaces.espacoDalia.slug,
          imageRef: DemoPlaces.blowDryPhoto,
        ),
        RebookSuggestion(
          serviceName: 'Design de sobrancelhas',
          placeName: DemoPlaces.atelieIris.name,
          placeSlug: DemoPlaces.atelieIris.slug,
          imageRef: DemoPlaces.browsPhoto,
        ),
      ],
      // The lashes of the past appointment at Ateliê Íris.
      reminder: CareReminder(
        title: 'Seus cílios estão no ${_lashesDay(now)}º dia',
        message:
            'O ${DemoPlaces.atelieIris.name} indica a manutenção a cada '
            '21 dias.',
        placeSlug: DemoPlaces.atelieIris.slug,
      ),
    );
  });

  /// Whole days from the day of the past lashes at Ateliê Íris to today, in
  /// the zone of the place.
  static int _lashesDay(DateTime now) {
    final start = DemoAppointments.pastLashesStart(now);
    final today = ZonedDateTime.fromUtc(now, start.zone);
    return DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
  }

  /// The soonest appointment still to come, with its first service.
  AppointmentSummary? _nextAppointment(DateTime now) {
    if (_demo.scenario.value == DemoScenario.empty) return null;
    final upcoming = _demo.memory(() => DemoAppointments(now)).upcoming;
    if (upcoming.isEmpty) return null;
    final next = upcoming.first;
    final service = next.services.first;
    return AppointmentSummary(
      id: next.id,
      serviceName: service.name,
      start: next.start,
      placeName: next.place.name,
      professionalName: service.professionalName,
      status: next.status,
      imageRef: DemoAppointments.photoOf(service.name),
    );
  }
}
