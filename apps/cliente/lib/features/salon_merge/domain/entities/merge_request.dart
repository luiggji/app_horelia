import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'merge_request.freezed.dart';

/// Where a request to join her history at a salon stands (spec 008, R13).
/// The database decides it, "expired" included (rule 17).
enum MergeRequestStatus {
  /// Waiting for her answer, within the 7 days.
  pending,

  /// The 7 days went by without an answer: nothing changed.
  expired,

  /// She accepted: the history of the salon is in Agendamentos.
  accepted,

  /// She said "Agora não": nothing changed.
  declined,

  /// The salon erased the record without an account: the request is over.
  cancelled,
}

/// A request of a salon to join to her account the history it typed for her
/// on a record without an account (CLI-47; spec 008, FR-024). It shows only
/// the salon (logo, name and where it is) and how many visits and
/// appointments would move, never a detail of any of them.
@freezed
abstract class MergeRequest with _$MergeRequest {
  const factory MergeRequest({
    required String id,
    required MergeRequestStatus status,
    required String establishmentId,
    required String establishmentName,

    /// One or two letters shown while the salon has no logo.
    required String initials,

    /// The color of the ring around the logo, as 0xAARRGGBB.
    required int accentColor,

    /// The visits that happened, counted now.
    required int completedCount,

    /// The appointments still to come, counted now.
    required int upcomingCount,

    /// Until when she can answer, in the time zone of the salon.
    required ZonedDateTime expiresAt,

    /// The address of the logo of the salon; null while it has none.
    String? logoRef,

    /// Where the salon is: the street and number with the district ("Rua
    /// das Acácias, 120 · Centro"), or else the district and the city
    /// ("Centro · Santo Antônio da Platina"); null when the salon did not
    /// say.
    String? addressLine,

    /// When she answered, in the time zone of the salon; null while it waits.
    ZonedDateTime? answeredAt,
  }) = _MergeRequest;
}

/// What the database answered to her choice.
@freezed
abstract class MergeAnswer with _$MergeAnswer {
  const factory MergeAnswer({
    /// `accepted` or `declined`.
    required MergeRequestStatus status,

    /// The appointments that moved to her account (only when accepted).
    @Default(0) int movedAppointments,
  }) = _MergeAnswer;
}

/// The state another phone already gave the request, as the refusal
/// `merge_request_answered` says it. It rides as the cause of that
/// `ConflictFailure`.
final class AnsweredMergeRequest {
  const AnsweredMergeRequest(this.status);

  /// `accepted`, `declined` or, rarely, `cancelled`.
  final MergeRequestStatus status;

  @override
  String toString() => 'AnsweredMergeRequest(${status.name})';
}
