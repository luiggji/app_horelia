import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/upcoming_appointments.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/home/domain/entities/home_feed.dart';
import 'package:horelia_cliente/features/home/domain/repositories/home_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// Início with the real agenda (spec 005, contracts/app.md): the feed of the
/// catalog, with her next appointment from `upcoming()` and "Agendar de
/// novo" from the last visit that happened in `past()`.
///
/// Without [_appointments] (the demonstration of spec 002) the feed comes
/// as the home repository builds it.
class GetHomeFeed {
  GetHomeFeed(this._home, {this._appointments});

  final HomeRepository _home;
  final AppointmentsRepository? _appointments;

  Future<Result<HomeFeed>> call() async {
    final home = await _home.getHome();
    final appointments = _appointments;
    final HomeFeed feed;
    switch (home) {
      case Success(:final value):
        feed = value;
      case Failure():
        return home;
    }
    if (appointments == null || feed.isGuest) return home;
    final (upcoming, past) = await (
      appointments.upcoming(),
      appointments.past(),
    ).wait;
    // What does not load is left out, never the demonstration in its place.
    return Success(
      feed.copyWith(
        nextAppointment: switch (upcoming) {
          Success(value: UpcomingAppointments(:final appointments))
              when appointments.isNotEmpty =>
            summaryOf(appointments.first),
          _ => null,
        },
        bookAgain: [
          if (past case Success(:final value))
            if (lastDone(value) case final done?) rebookOf(done),
        ],
      ),
    );
  }

  /// The visit that happened last, of [past] (latest first).
  static Appointment? lastDone(List<Appointment> past) {
    for (final appointment in past) {
      if (appointment.status == AppointmentStatus.completed) {
        return appointment;
      }
    }
    return null;
  }

  /// [appointment] on the card of Início.
  static AppointmentSummary summaryOf(Appointment appointment) =>
      AppointmentSummary(
        id: appointment.id,
        serviceName: appointment.serviceNames.join(' · '),
        start: appointment.start,
        placeName: appointment.place.name,
        status: appointment.status,
        imageRef: _imageOf(appointment),
        professionalName: appointment.professionalNames.isEmpty
            ? null
            : appointment.professionalNames.join(', '),
      );

  /// "Agendar de novo" of [appointment]: the place opens and she chooses
  /// again, so a service or a professional that left is never carried
  /// (flow rule 14).
  static RebookSuggestion rebookOf(Appointment appointment) => RebookSuggestion(
    serviceName: appointment.serviceNames.join(' · '),
    placeName: appointment.place.name,
    placeSlug: appointment.place.slug,
    imageRef: _imageOf(appointment),
  );

  /// The photo of the first service, the logo of the place, or none.
  static String _imageOf(Appointment appointment) {
    for (final service in appointment.services) {
      if (service.imageRef case final ref?) return ref;
    }
    return appointment.place.logoRef ?? '';
  }
}
