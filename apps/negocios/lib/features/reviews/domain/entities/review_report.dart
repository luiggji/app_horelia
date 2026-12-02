import 'package:freezed_annotation/freezed_annotation.dart';

part 'review_report.freezed.dart';

/// The reasons the salon can choose when it asks Horélia to analyse a
/// review (US-076, scenario 1), in the order of the dialog. The entry the
/// system opens by itself (`no_show_after_review`) is never one of them and
/// never reaches the salon.
enum ReviewReportReason {
  offensive,
  personalData,
  advertising,
  inappropriatePhoto,
  wrongPlace,
  other;

  /// "Outro motivo" needs a note.
  bool get needsNote => this == other;
}

/// Where a request for analysis is.
enum ReviewReportStatus {
  /// Waiting for Horélia; the review stays on the air.
  open,

  /// Horélia agreed: the review (or a photo of it) left the air.
  upheld,

  /// Horélia kept the review; the salon cannot ask again for it.
  dismissed,
}

/// The salon's request for analysis of a review and Horélia's decision.
@freezed
abstract class ReviewReport with _$ReviewReport {
  const factory ReviewReport({
    required String id,
    required ReviewReportStatus status,
    required ReviewReportReason reason,
    String? decisionReason,
    DateTime? decidedAt,
    DateTime? createdAt,
  }) = _ReviewReport;
}
