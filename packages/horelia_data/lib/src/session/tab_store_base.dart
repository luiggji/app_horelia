/// A text store of the current browser tab (the `sessionStorage`), behind
/// an interface so the session storage is tested off the browser.
abstract interface class TabStore {
  /// The value under [key], or null.
  String? read(String key);

  /// Keeps [value] under [key].
  void write(String key, String value);

  /// Removes the value under [key].
  void remove(String key);
}

/// A [TabStore] in memory, for tests and for platforms with no tabs.
class MemoryTabStore implements TabStore {
  /// Creates an empty store.
  MemoryTabStore();

  /// The values kept, by key.
  final Map<String, String> values = {};

  @override
  String? read(String key) => values[key];

  @override
  void write(String key, String value) => values[key] = value;

  @override
  void remove(String key) => values.remove(key);
}
