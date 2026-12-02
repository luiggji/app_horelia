import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/reviews/domain/repositories/salon_reviews_repository.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/reply_state.dart';

/// Publishes, edits and removes the salon's reply to a review (FR-030,
/// FR-031). While it is sent everything is locked; a second tap does
/// nothing; a failure keeps the text (rule 13).
class ReplyViewModel extends Cubit<ReplyState> {
  ReplyViewModel(this._repository, {required this.reviewId, String? current})
    : _hadReply = current != null,
      super(ReplyState.editing(text: current ?? ''));

  final SalonReviewsRepository _repository;
  final String reviewId;
  final bool _hadReply;

  static const int maxLength = SalonReviewCodes.maxReplyLength;

  /// The text as typed.
  String get text => switch (state) {
    ReplyEditing(:final text) ||
    ReplySending(:final text) ||
    ReplyDeleting(:final text) => text,
    ReplySaved() || ReplyDeleted() => '',
  };

  /// Sending or removing: nothing changes the request until the answer.
  bool get busy => state is ReplySending || state is ReplyDeleting;

  /// The refusal that ended the sheet, if any (rule 17: the review left
  /// the air or is gone); it stays while she keeps typing.
  AppFailure? get _finalRefusal => switch (state) {
    ReplyEditing(:final failure) when isFinalRefusal(failure) => failure,
    _ => null,
  };

  /// Whether "Publicar resposta" can be sent: 1 to 500 characters, and the
  /// review still takes a reply.
  bool get canSend {
    final clean = text.trim();
    return state is ReplyEditing &&
        _finalRefusal == null &&
        clean.isNotEmpty &&
        clean.length <= maxLength;
  }

  void edit(String value) {
    if (state is! ReplyEditing) return;
    emit(ReplyState.editing(text: value, failure: _finalRefusal));
  }

  /// Publishes once; a second tap while sending does nothing.
  Future<void> publish() async {
    if (!canSend) return;
    final typed = text;
    emit(ReplyState.sending(text: typed));
    final result = await _repository.saveReply(reviewId, typed.trim());
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => ReplyState.saved(
        review: value,
        edited: _hadReply,
      ),
      Failure(:final failure) => ReplyState.editing(
        text: typed,
        failure: failure,
      ),
    });
  }

  /// Removes the reply once; the review stays as the client wrote it.
  Future<void> delete() async {
    if (state is! ReplyEditing || _finalRefusal != null) return;
    final typed = text;
    emit(ReplyState.deleting(text: typed));
    final result = await _repository.deleteReply(reviewId);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => ReplyState.deleted(review: value),
      Failure(:final failure) => ReplyState.editing(
        text: typed,
        failure: failure,
      ),
    });
  }
}
