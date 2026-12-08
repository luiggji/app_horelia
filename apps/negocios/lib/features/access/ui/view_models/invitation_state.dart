import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/invitation.dart';

part 'invitation_state.freezed.dart';

/// NGW-30, the invitation opened by e-mail or by link.
@freezed
sealed class InvitationState with _$InvitationState {
  const factory InvitationState.loading() = InvitationLoading;

  /// The invitation as the database answers it, in any of its states.
  const factory InvitationState.shown(
    InvitationView view, {
    AppFailure? acceptFailure,
  }) = InvitationShown;

  /// Accepting: back, a second tap and "Agora não" wait (rule 13).
  const factory InvitationState.accepting(InvitationView view) =
      InvitationAccepting;

  /// Accepted by the link: the owner confirms next.
  const factory InvitationState.awaiting(InvitationView view) =
      InvitationAwaiting;

  /// She joined: [establishmentId] opens, or the list of her salons when
  /// the new one cannot be told apart.
  const factory InvitationState.joined(String? establishmentId) =
      InvitationJoined;

  /// No invitation with this id or token.
  const factory InvitationState.notFound() = InvitationNotFound;

  /// It could not be read (no connection, or anything else).
  const factory InvitationState.failure(AppFailure failure) = InvitationFailure;
}
