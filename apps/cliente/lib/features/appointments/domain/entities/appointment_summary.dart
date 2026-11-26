import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'appointment_summary.freezed.dart';

/// Where an appointment stands, for the client.
enum AppointmentStatus {
  /// Booked: with a free time it is confirmed at once.
  confirmed,

  /// Confirmed, and the client told the place she is coming.
  attendanceConfirmed,

  /// The visit happened.
  completed,

  /// Cancelled by the client.
  cancelledByClient,

  /// Cancelled by the place (spec 005, FR-052): "Cancelado pelo salão".
  cancelledByEstablishment,

  /// She did not come, as the place recorded it (FR-052): "Não
  /// compareceu".
  noShow,

  /// The time is over and the place has not closed the visit yet (FR-055):
  /// "A confirmar pelo salão".
  awaitingClose,
}

/// The short version of an appointment, as on the card of Início (CLI-10).
/// The appointments flow has the whole of it.
@freezed
abstract class AppointmentSummary with _$AppointmentSummary {
  const factory AppointmentSummary({
    required String id,
    required String serviceName,

    /// When it starts, in the time zone of the place.
    required ZonedDateTime start,
    required String placeName,
    required AppointmentStatus status,

    /// Where the photo of the service is: an asset path or a URL.
    required String imageRef,

    /// Who attends; null when the client had no preference.
    String? professionalName,
  }) = _AppointmentSummary;
}
