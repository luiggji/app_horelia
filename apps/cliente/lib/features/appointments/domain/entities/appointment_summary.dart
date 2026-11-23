import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'appointment_summary.freezed.dart';

/// Where an appointment stands, for the client.
enum AppointmentStatus {
  /// Sent to a place that approves each request; not confirmed yet.
  pending,

  /// Confirmed by the place.
  confirmed,

  /// Confirmed, and the client told the place she is coming.
  attendanceConfirmed,

  /// The visit happened.
  completed,

  /// Cancelled by the client.
  cancelledByClient,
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
