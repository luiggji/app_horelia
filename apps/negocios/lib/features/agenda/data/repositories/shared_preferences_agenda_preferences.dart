import 'package:horelia_negocios/features/agenda/domain/repositories/agenda_preferences_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [AgendaPreferencesRepository] on the plain preferences of the browser.
class SharedPreferencesAgendaPreferences
    implements AgendaPreferencesRepository {
  SharedPreferencesAgendaPreferences(this._preferences);

  final SharedPreferences _preferences;

  static const String legendOpenKey = 'horelia.negocios.legend_open';

  @override
  bool get legendOpen => _preferences.getBool(legendOpenKey) ?? true;

  @override
  Future<void> setLegendOpen({required bool open}) =>
      _preferences.setBool(legendOpenKey, open);
}
