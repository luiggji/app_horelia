import 'package:freezed_annotation/freezed_annotation.dart';

part 'push_message.freezed.dart';

/// The kinds of notice that go by push in this slice (Q1, FR-002).
enum PushKind {
  /// The reminder of an appointment.
  appointmentReminder,

  /// An appointment the place cancelled.
  appointmentCancelled,

  /// A time that opened on the waiting list.
  waitlistOpening,

  /// "Como foi?": the invitation to review a visit (spec 007), known by
  /// its appointment, with no time of its own.
  reviewInvitation,

  /// A time the salon booked for her (spec 008, FR-026).
  appointmentBookedByEstablishment,

  /// A time the salon moved (spec 008, FR-026).
  appointmentRescheduledByEstablishment,

  /// The request of a salon to join the history it typed for her (spec
  /// 008, FR-024), known by its request.
  clientMergeRequest;

  /// Whether the notice is about one appointment.
  bool get isAboutAppointment =>
      this != waitlistOpening && this != clientMergeRequest;
}

/// What a push brings to the phone (contracts/envio-push-e-sentry.md): the
/// short data the phone turns into a notification, never the service, the
/// professional or the address (Q7, FR-003). Every instant is in UTC.
@freezed
abstract class PushMessage with _$PushMessage {
  const factory PushMessage({
    /// The notice of the list of the app (`notifications.id`).
    required String notificationId,
    required PushKind kind,

    /// The device of the account it was sent to (research R5).
    required String deviceId,
    required String establishmentName,

    /// The zone of the place, where the day and the time are read.
    required String timezone,

    /// When the notification stops being useful: the start of the
    /// appointment, or the end of the day of the open time (FR-004).
    required DateTime expiresAt,

    /// When the appointment starts (reminder and cancellation).
    DateTime? startsAt,
    String? appointmentId,

    /// The reminder asks "Você vem?" while the presence is not confirmed.
    @Default(false) bool askAttendance,

    /// The day of the open time, in the zone of the place (waitlist).
    ({int year, int month, int day})? localDate,

    /// The part of the day of the open time, as the server wrote it ("de
    /// manhã").
    String? periodLabel,

    /// The request of a salon to join her history (spec 008).
    String? mergeRequestId,
  }) = _PushMessage;
}
