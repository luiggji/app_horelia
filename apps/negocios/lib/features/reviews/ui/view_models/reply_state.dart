import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';

part 'reply_state.freezed.dart';

/// The reply sheet and the "Apagar a resposta?" dialog (NGW-05). The text
/// stays after a failure (rule 13).
@freezed
sealed class ReplyState with _$ReplyState {
  const factory ReplyState.editing({
    @Default('') String text,
    AppFailure? failure,
  }) = ReplyEditing;

  /// Publishing: the field, closing and Esc are locked (rule 13).
  const factory ReplyState.sending({required String text}) = ReplySending;

  /// Removing the reply: the dialog is locked.
  const factory ReplyState.deleting({required String text}) = ReplyDeleting;

  /// Published or edited; [review] is the review as the server has it now.
  const factory ReplyState.saved({
    required SalonReview review,
    required bool edited,
  }) = ReplySaved;

  const factory ReplyState.deleted({required SalonReview review}) =
      ReplyDeleted;
}
