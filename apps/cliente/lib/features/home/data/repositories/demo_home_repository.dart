import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_account.dart';
import 'package:horelia_cliente/demo/demo_data.dart';
import 'package:horelia_cliente/demo/demo_notifications.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/demo_favorites_repository.dart';
import 'package:horelia_cliente/features/home/domain/entities/home_feed.dart';
import 'package:horelia_cliente/features/home/domain/repositories/home_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [HomeRepository] of the demonstration: the Início of the V2 screens, with
/// dates relative to today. The "empty" scenario brings no place nearby.
class DemoHomeRepository implements HomeRepository {
  DemoHomeRepository(this._demo);

  final DemoController _demo;

  @override
  Future<Result<HomeFeed>> getHome() => _demo.respond(() {
    final now = _demo.clock.nowUtc();
    final saved = _demo.memory(DemoFavorites.new).placeIds;
    final signedIn = _demo.session.value == DemoSession.signedIn;
    final nearby = _demo.scenario.value == DemoScenario.empty
        ? <DemoPlace>[]
        : DemoPlaces.all;
    final places = [
      for (final place in nearby)
        place.summary(now, isFavorite: signedIn && saved.contains(place.id)),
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
      nextAppointment: AppointmentSummary(
        id: 'appointment-manicure',
        serviceName: 'Manicure em gel',
        start: _nextAt(now, hour: 16),
        placeName: DemoPlaces.studioBelaFlor.name,
        professionalName: 'Bianca',
        status: AppointmentStatus.confirmed,
        imageRef: DemoPlaces.manicurePhoto,
      ),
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
      reminder: CareReminder(
        title: 'Seus cílios estão no 18º dia',
        message:
            'O ${DemoPlaces.atelieIris.name} indica a manutenção a cada '
            '21 dias.',
        placeSlug: DemoPlaces.atelieIris.slug,
      ),
    );
  });

  /// Today at [hour] while it is still ahead; otherwise tomorrow.
  ZonedDateTime _nextAt(DateTime now, {required int hour}) {
    final today = ZonedDateTime.fromUtc(now, DemoPlaces.timeZone);
    final at = ZonedDateTime.local(
      DemoPlaces.timeZone,
      today.year,
      today.month,
      today.day,
      hour,
    );
    return today.isBefore(at) ? at : at.plusDays(1);
  }
}
