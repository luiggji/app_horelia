import 'dart:async';

/// The browser behind an interface, so the watches are tested off it.
abstract interface class Browser {
  /// Whether the browser says it has a connection.
  bool get online;

  /// Every change of [online].
  Stream<bool> get onlineChanges;

  /// The build number of the site as published now (`version.json`, read
  /// without the cache); null when it cannot be read.
  Future<int?> deployedBuild();

  /// Reloads the page.
  void reload();

  /// Reloads the page on [location] of the app (`/e/<id>/agenda`), so a
  /// reload never comes back to the screen that asked for it.
  void reloadAt(String location);

  /// The `sessionStorage` of this tab.
  String? readTab(String key);
  void writeTab(String key, String value);
  void removeTab(String key);

  /// Every key of the `sessionStorage` of this tab that starts with
  /// [prefix].
  List<String> tabKeys(String prefix);

  /// Saves [text] as the file [name] ("Baixar" of the recovery codes).
  void download(String name, String text);

  /// The `localStorage` of the browser: never data of the salon.
  String? readDevice(String key);
  void writeDevice(String key, String value);
  void removeDevice(String key);
}

/// A [Browser] in memory: online, with nothing published.
class MemoryBrowser implements Browser {
  MemoryBrowser({bool online = true, this.published})
    : _online = online; // ignore: prefer_initializing_formals, a private field

  bool _online;
  final StreamController<bool> _changes = StreamController<bool>.broadcast();

  /// The build `version.json` answers; null when it cannot be read.
  int? published;

  /// How many times the page was reloaded.
  int reloads = 0;

  final Map<String, String> tab = {};
  final Map<String, String> device = {};

  /// Goes online or offline, as the browser would tell.
  void setOnline({required bool online}) {
    if (online == _online) return;
    _online = online;
    _changes.add(online);
  }

  @override
  bool get online => _online;

  @override
  Stream<bool> get onlineChanges => _changes.stream;

  @override
  Future<int?> deployedBuild() async => published;

  @override
  void reload() => reloads++;

  /// The location of the last [reloadAt].
  String? reloadedAt;

  @override
  void reloadAt(String location) {
    reloadedAt = location;
    reloads++;
  }

  @override
  String? readTab(String key) => tab[key];

  @override
  void writeTab(String key, String value) => tab[key] = value;

  @override
  void removeTab(String key) => tab.remove(key);

  @override
  List<String> tabKeys(String prefix) => [
    for (final key in tab.keys)
      if (key.startsWith(prefix)) key,
  ];

  /// The files saved, by name.
  final Map<String, String> downloads = {};

  @override
  void download(String name, String text) => downloads[name] = text;

  @override
  String? readDevice(String key) => device[key];

  @override
  void writeDevice(String key, String value) => device[key] = value;

  @override
  void removeDevice(String key) => device.remove(key);
}

/// Reads `build_number` of a `version.json`.
int? buildNumberOf(Object? json) {
  if (json is! Map) return null;
  final value = json['build_number'];
  return switch (value) {
    final int number => number,
    final String text => int.tryParse(text.trim()),
    _ => null,
  };
}
