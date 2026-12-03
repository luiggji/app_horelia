import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';

part 'team_state.freezed.dart';

/// Where a professional went after "Mover para cima" or "Mover para
/// baixo", for the screen reader ("Bianca agora é a 1ª da equipe").
typedef TeamMoveAnnouncement = ({String name, int position});

/// NGW-09, the team of the salon.
@freezed
sealed class TeamState with _$TeamState {
  const factory TeamState.loading() = TeamLoading;

  /// Could not read; offline told apart from an error (FR-050).
  const factory TeamState.failure(AppFailure failure) = TeamFailure;

  /// Nobody in the team yet ("Ninguém na equipe ainda").
  const factory TeamState.empty(SalonTeam team) = TeamEmpty;

  /// The team. [busyId]: the professional being changed, which locks the
  /// other actions (rule 13). [failure]: the last action failed; the team
  /// is as the database has it. [limit]: adding or reactivating did not fit
  /// the plan (`staff_limit_reached`): the notice with the next plan.
  const factory TeamState.success(
    SalonTeam team, {
    String? busyId,
    AppFailure? failure,
    TeamMoveAnnouncement? moved,
    @Default(false) bool limit,
  }) = TeamSuccess;
}

/// The failure says there is no connection.
extension TeamFailureX on TeamFailure {
  bool get offline => failure is NetworkFailure;
}
