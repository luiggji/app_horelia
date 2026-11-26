import 'package:horelia_cliente/app/text/search_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The last searches of the client, only on this phone (FR-043, ADR-0026):
/// up to six, newest first, the same words once.
class RecentSearchesStore {
  RecentSearchesStore({this._preferences = SharedPreferences.getInstance});

  final Future<SharedPreferences> Function() _preferences;

  static const String key = 'horelia.recent_searches';
  static const int max = 6;

  /// Newest first.
  Future<List<String>> read() async =>
      (await _preferences()).getStringList(key) ?? const [];

  /// Puts [query] first; an empty one is not kept.
  Future<void> remember(String query) async {
    final text = query.trim();
    if (text.isEmpty) return;
    final folded = foldForSearch(text);
    final recent = [
      text,
      for (final old in await read())
        if (foldForSearch(old) != folded) old,
    ];
    await (await _preferences()).setStringList(key, recent.take(max).toList());
  }

  /// "Limpar", and the deletion of the account (spec 003, R16).
  Future<void> clear() async {
    await (await _preferences()).remove(key);
  }
}
