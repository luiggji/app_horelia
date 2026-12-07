import 'dart:js_interop';

import 'package:horelia_data/src/session/tab_store_base.dart';

@JS('sessionStorage')
external _Storage get _sessionStorage;

/// The part of the browser's `Storage` the app uses.
extension type _Storage._(JSObject _) implements JSObject {
  external String? getItem(String key);

  external void setItem(String key, String value);

  external void removeItem(String key);
}

/// The `sessionStorage` of this tab (ADR-0038, proved in T006 (c)).
TabStore currentTabStore() => _SessionStorageTabStore();

class _SessionStorageTabStore implements TabStore {
  @override
  String? read(String key) => _sessionStorage.getItem(key);

  @override
  void write(String key, String value) => _sessionStorage.setItem(key, value);

  @override
  void remove(String key) => _sessionStorage.removeItem(key);
}
