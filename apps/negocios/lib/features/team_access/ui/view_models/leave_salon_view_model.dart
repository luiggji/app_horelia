import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/team_access/domain/repositories/team_access_repository.dart';

/// Where "Sair deste salão" stands.
enum LeaveStep { idle, leaving, left }

/// The state of "Sair deste salão": the step and the last refusal.
typedef LeaveSalonState = ({LeaveStep step, AppFailure? refusal});

/// "Sair deste salão" (FR-020): the only owner is refused by the database
/// with `last_owner`, explained on screen. One tap at a time (rule 13).
class LeaveSalonViewModel extends Cubit<LeaveSalonState> {
  LeaveSalonViewModel(this._repository, {required this.establishmentId})
    : super((step: LeaveStep.idle, refusal: null));

  final TeamAccessRepository _repository;
  final String establishmentId;

  Future<void> leave() async {
    if (state.step != LeaveStep.idle) return;
    emit((step: LeaveStep.leaving, refusal: null));
    final result = await _repository.leave(establishmentId);
    if (isClosed) return;
    emit(switch (result) {
      Success() => (step: LeaveStep.left, refusal: null),
      Failure(:final failure) => (step: LeaveStep.idle, refusal: failure),
    });
  }
}
