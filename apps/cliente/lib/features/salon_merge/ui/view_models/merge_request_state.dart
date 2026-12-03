import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/salon_merge/domain/entities/merge_request.dart';
import 'package:horelia_core/horelia_core.dart';

part 'merge_request_state.freezed.dart';

/// Why the request has nothing to answer (CLI-47 opened by a link, an old
/// notice or after an answer elsewhere; rule 15). Each one says why and has
/// its way out.
enum MergeRequestClosedReason {
  /// The 7 days went by: nothing changed.
  expired,

  /// It does not exist or is not hers.
  notFound,

  /// The salon erased the record, or the phone of her account is no longer
  /// the one of the record (`merge_not_suggested`): nothing changed.
  noLongerValid,
}

@freezed
sealed class MergeRequestState with _$MergeRequestState {
  /// Before anything is known.
  const factory MergeRequestState.initial() = MergeRequestInitial;

  /// Reading the request.
  const factory MergeRequestState.loading() = MergeRequestLoading;

  /// A guest: invited to sign in, it loads again when she comes back
  /// signed in (rule 16).
  const factory MergeRequestState.guest() = MergeRequestGuest;

  /// The request waits for her answer (CLI-47).
  const factory MergeRequestState.pending({
    required MergeRequest request,

    /// What she chose while it is being sent: true for "Aceitar", false for
    /// "Agora não"; null when nothing is being sent. While it is set,
    /// everything is locked (rule 13).
    bool? sending,

    /// Why the last answer did not go; the request stays to answer again.
    AppFailure? failure,

    /// What she chose last, kept after a failure so the same button is the
    /// one to try again (rule 13).
    bool? lastChoice,
  }) = MergeRequestPending;

  /// She accepted, here or on another phone: the history is in
  /// Agendamentos. [justNow] is true when she accepted on this screen.
  const factory MergeRequestState.accepted({
    required MergeRequest request,
    @Default(false) bool justNow,
  }) = MergeRequestAccepted;

  /// She said "Agora não", here or on another phone: nothing changed.
  /// [justNow] is true when she declined on this screen.
  const factory MergeRequestState.declined({
    required MergeRequest request,
    @Default(false) bool justNow,
  }) = MergeRequestDeclined;

  /// There is nothing to answer, and why.
  const factory MergeRequestState.closed({
    required MergeRequestClosedReason reason,
  }) = MergeRequestClosed;

  /// The request could not load.
  const factory MergeRequestState.failure(AppFailure failure) =
      MergeRequestFailure;
}
