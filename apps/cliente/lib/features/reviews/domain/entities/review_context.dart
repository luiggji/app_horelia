import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_core/horelia_core.dart';

part 'review_context.freezed.dart';

/// Whether an appointment can be reviewed now, as the database decides it
/// (contracts/rpc-cliente.md, `get_review_context`).
enum ReviewContextState {
  /// Done, hers, within the 30 days and with no review: the form.
  canReview,

  /// It already has her review, whatever its situation.
  reviewed,

  /// Still to happen.
  notYet,

  /// Cancelled, missed, or the place closed.
  notAllowed,

  /// Done more than 30 days ago, with no review.
  windowClosed,
}

/// The place of the appointment being reviewed, with what the top of the
/// screen shows.
@freezed
abstract class ReviewPlace with _$ReviewPlace {
  const factory ReviewPlace({
    required String id,
    required String slug,
    required String name,

    /// The two letters shown while the place has no logo: "BF".
    required String initials,

    /// The color of the place, as 0xAARRGGBB; only on details (DS-02).
    required int accentColor,

    /// The address of the logo; null shows the initials.
    String? logoUrl,
  }) = _ReviewPlace;
}

/// What the screen of reviewing a visit (CLI-44) needs to open by itself
/// from a link (rule 15).
@freezed
abstract class ReviewContext with _$ReviewContext {
  const factory ReviewContext({
    required String appointmentId,
    required ReviewContextState state,
    required ReviewPlace place,

    /// The names of the services, in order.
    required List<String> services,

    /// Until when the visit can be reviewed, in the time zone of the place.
    ZonedDateTime? deadline,

    /// Her review, with [ReviewContextState.reviewed].
    MyReview? review,
  }) = _ReviewContext;
}
