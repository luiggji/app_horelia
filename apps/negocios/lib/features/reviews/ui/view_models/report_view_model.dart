import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/domain/repositories/salon_reviews_repository.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/report_state.dart';

/// "Pedir análise" (FR-033, US-076): one of the six reasons, a note
/// required for "Outro motivo", sent once (rule 13). With a request already
/// open the server answers that one, which counts as sent.
class ReportViewModel extends Cubit<ReportState> {
  ReportViewModel(this._repository, {required this.reviewId})
    : super(const ReportState.editing());

  final SalonReviewsRepository _repository;
  final String reviewId;

  static const int minNote = SalonReviewCodes.minNoteLength;
  static const int maxNote = SalonReviewCodes.maxNoteLength;

  bool get busy => state is ReportSending;

  ReviewReportReason? get reason => switch (state) {
    ReportEditing(:final reason) => reason,
    ReportSending(:final reason) => reason,
    ReportSent(:final report) => report.reason,
  };

  String get note => switch (state) {
    ReportEditing(:final note) || ReportSending(:final note) => note,
    ReportSent() => '',
  };

  /// The refusal that ended the dialog, if any; it stays while she keeps
  /// choosing.
  AppFailure? get _finalRefusal => switch (state) {
    ReportEditing(:final failure) when isFinalRefusal(failure) => failure,
    _ => null,
  };

  void choose(ReviewReportReason value) {
    final current = state;
    if (current is! ReportEditing) return;
    if (_finalRefusal != null) return;
    // The note belongs to "Outro motivo" only: a reason without it never
    // sends a note the screen no longer shows.
    emit(
      ReportState.editing(
        reason: value,
        note: value.needsNote ? current.note : '',
      ),
    );
  }

  void editNote(String value) {
    final current = state;
    if (current is! ReportEditing) return;
    if (_finalRefusal != null) return;
    emit(
      ReportState.editing(
        reason: current.reason,
        note: value,
        // The error goes away as soon as the note is long enough.
        noteError: current.noteError == null ? null : _noteError(value),
      ),
    );
  }

  /// Sends once; without a reason, or "Outro" without the note, it shows
  /// what is missing and sends nothing.
  Future<void> submit() async {
    final current = state;
    if (current is! ReportEditing) return;
    final chosen = current.reason;
    if (chosen == null || _finalRefusal != null) return;
    final error = chosen.needsNote ? _noteError(current.note) : null;
    if (error != null) {
      emit(current.copyWith(noteError: error, failure: null));
      return;
    }
    final typed = chosen.needsNote ? current.note : '';
    emit(ReportState.sending(reason: chosen, note: typed));
    final result = await _repository.requestAnalysis(
      reviewId,
      chosen,
      note: typed.trim().isEmpty ? null : typed.trim(),
    );
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => ReportState.sent(report: value),
      Failure(:final failure) => ReportState.editing(
        reason: chosen,
        note: typed,
        failure: failure,
      ),
    });
  }

  static ReportNoteError? _noteError(String note) {
    final length = note.trim().length;
    if (length == 0) return ReportNoteError.missing;
    if (length < minNote) return ReportNoteError.tooShort;
    return null;
  }
}
