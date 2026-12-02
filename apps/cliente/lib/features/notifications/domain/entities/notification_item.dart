import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'notification_item.freezed.dart';

/// What a notification is about. It decides the icon and where a tap goes.
enum NotificationKind {
  /// The place confirmed an appointment.
  appointmentConfirmed,

  /// A time opened for someone on the waiting list; first to confirm
  /// gets it.
  waitlistOpening,

  /// The reminder of an appointment that is coming.
  appointmentReminder,

  /// "Como foi?": the invitation to review an appointment that was
  /// attended (`review_invitation`, spec 007); it opens the review.
  reviewInvitation,

  /// The salon answered her review (`review_replied`, spec 007); it opens
  /// the reviews of the place.
  reviewReply,

  /// A service is due again ("Hora de cuidar dos cílios").
  careReminder,

  /// The place cancelled an appointment (spec 005): neutral, never the
  /// internal reason; it opens the appointment.
  appointmentCancelledByEstablishment,
}

/// One notification of the list (CLI-51). The texts are written by the back
/// end, as the ones pushed to the phone.
@freezed
abstract class NotificationItem with _$NotificationItem {
  const factory NotificationItem({
    required String id,
    required NotificationKind kind,
    required String title,
    required String body,

    /// When it was sent, in the time zone of the place it is about.
    required ZonedDateTime sentAt,
    @Default(false) bool read,

    /// The place it is about, to open its profile.
    String? placeSlug,

    /// The appointment it is about, to open its details.
    String? appointmentId,

    /// A time that opened on the waitlist, still to answer: "Quero a vaga"
    /// reads it with `NotificationsRepository.waitlistOffer` (spec 005).
    @Default(false) bool hasOffer,
  }) = _NotificationItem;
}
