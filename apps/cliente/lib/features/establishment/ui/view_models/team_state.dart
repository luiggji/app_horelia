import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_core/horelia_core.dart';

part 'team_state.freezed.dart';

/// The "Equipe" tab of a place (CLI-22).
@freezed
sealed class TeamState with _$TeamState {
  /// Before the team is asked for.
  const factory TeamState.initial() = TeamInitial;

  /// Asking for the team.
  const factory TeamState.loading() = TeamLoading;

  /// Who attends at the place.
  const factory TeamState.success(List<Professional> team) = TeamSuccess;

  /// The place shows nobody yet.
  const factory TeamState.empty() = TeamEmpty;

  /// The team could not be read.
  const factory TeamState.failure(AppFailure failure) = TeamFailure;
}
