/// What the agenda remembers on this device: only marks that identify
/// nobody.
abstract interface class AgendaPreferencesRepository {
  /// Whether "Como ler a agenda" is open. Starts open.
  bool get legendOpen;

  Future<void> setLegendOpen({required bool open});
}
