import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/team_access/domain/entities/team_access.dart';

part 'team_access_state.freezed.dart';

/// What just went through, for the notice of NGW-35.
enum TeamDone {
  invitedByEmail,
  invitedByLink,
  resent,
  cancelled,
  confirmed,
  declined,
  roleChanged,
  removed,
  restored,
}

/// NGW-35, the team access.
@freezed
sealed class TeamAccessState with _$TeamAccessState {
  const factory TeamAccessState.loading() = TeamAccessLoading;

  /// The lines. [busy]: an action on its way, everything waits (rule 13);
  /// [done] and [doneName]: what went through; [link]: the invitation by
  /// link just made, to copy; [refusal]: the last action was refused.
  const factory TeamAccessState.ready(
    List<TeamAccessEntry> entries, {
    @Default(false) bool busy,
    TeamDone? done,
    String? doneName,
    InviteResult? link,
    AppFailure? refusal,
  }) = TeamAccessReady;

  /// The management and the professional: the team is the owner's.
  const factory TeamAccessState.ownerOnly() = TeamAccessOwnerOnly;

  const factory TeamAccessState.failure(AppFailure failure) = TeamAccessFailure;
}
