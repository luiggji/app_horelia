import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';

part 'report_state.freezed.dart';

/// What is wrong with the note of "Outro motivo".
enum ReportNoteError {
  /// Empty: required when the reason is "Outro".
  missing,

  /// Shorter than 10 characters.
  tooShort,
}

/// The "Pedir análise" dialog (NGW-05). The reason and the note stay after
/// a failure (rule 13).
@freezed
sealed class ReportState with _$ReportState {
  const factory ReportState.editing({
    ReviewReportReason? reason,
    @Default('') String note,
    ReportNoteError? noteError,
    AppFailure? failure,
  }) = ReportEditing;

  /// Sending: the reasons, the note, closing and Esc are locked.
  const factory ReportState.sending({
    required ReviewReportReason reason,
    required String note,
  }) = ReportSending;

  /// Registered, or the request already open for the review.
  const factory ReportState.sent({required ReviewReport report}) = ReportSent;
}
