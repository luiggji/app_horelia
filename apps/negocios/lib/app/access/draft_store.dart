import 'dart:convert';

import 'package:horelia_negocios/app/web/browser.dart';

/// What she typed in a form, kept in the tab (`sessionStorage`) by its
/// address while the panel reloads for a new build, and given back when
/// the form opens again (spec 010, FR-040). Signing out or switching person
/// clears it ([clear]).
class DraftStore {
  DraftStore(this._browser);

  final Browser _browser;

  static const String _prefix = 'horelia.draft:';

  /// Keeps [fields] for [route].
  void save(String route, Map<String, String> fields) {
    if (fields.isEmpty) return;
    _browser.writeTab('$_prefix$route', jsonEncode(fields));
  }

  /// The fields kept for [route], once: reading them removes them.
  Map<String, String>? take(String route) {
    final key = '$_prefix$route';
    final raw = _browser.readTab(key);
    if (raw == null) return null;
    _browser.removeTab(key);
    try {
      final json = jsonDecode(raw);
      if (json is! Map) return null;
      return {
        for (final MapEntry(:key, :value) in json.entries)
          if (key is String && value is String) key: value,
      };
    } on FormatException {
      return null;
    }
  }

  /// Forgets every draft of this tab.
  void clear() {
    _browser.tabKeys(_prefix).forEach(_browser.removeTab);
  }
}
