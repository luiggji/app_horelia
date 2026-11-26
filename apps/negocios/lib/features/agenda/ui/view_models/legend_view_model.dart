import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/agenda_preferences_repository.dart';

/// "Como ler a agenda": starts open, can be closed, and the choice is
/// remembered on this device (owner's question 4, recommendation).
class LegendViewModel extends Cubit<bool> {
  LegendViewModel(this._preferences) : super(_preferences.legendOpen);

  final AgendaPreferencesRepository _preferences;

  Future<void> setOpen({required bool open}) async {
    emit(open);
    await _preferences.setLegendOpen(open: open);
  }
}
