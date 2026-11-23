import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/team_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// The "Equipe" tab of a place (CLI-22): who attends there.
class TeamViewModel extends Cubit<TeamState> {
  TeamViewModel(this._places, {required this._placeId})
    : super(const TeamState.initial());

  final PlaceRepository _places;
  final String _placeId;

  /// Reads the team of the place.
  Future<void> load() async {
    emit(const TeamState.loading());
    final result = await _places.getTeam(_placeId);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) when value.isEmpty => const TeamState.empty(),
      Success(:final value) => TeamState.success(value),
      Failure(:final failure) => TeamState.failure(failure),
    });
  }
}
