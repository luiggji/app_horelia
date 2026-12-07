import 'dart:async';
import 'dart:js_interop';

import 'package:horelia_negocios/app/web/browser_base.dart';
import 'package:web/web.dart' as web;

/// The browser of this page.
Browser currentBrowser() => _browser;

final Browser _browser = _WebBrowser();

class _WebBrowser implements Browser {
  _WebBrowser() {
    web.window.addEventListener(
      'online',
      ((web.Event _) => _changes.add(true)).toJS,
    );
    web.window.addEventListener(
      'offline',
      ((web.Event _) => _changes.add(false)).toJS,
    );
  }

  final StreamController<bool> _changes = StreamController<bool>.broadcast();

  @override
  bool get online => web.window.navigator.onLine;

  @override
  Stream<bool> get onlineChanges => _changes.stream;

  @override
  Future<int?> deployedBuild() async {
    try {
      final response = await web.window
          .fetch(
            'version.json'.toJS,
            web.RequestInit(cache: 'no-store', credentials: 'omit'),
          )
          .toDart;
      if (!response.ok) return null;
      final json = await response.json().toDart;
      return buildNumberOf(json.dartify());
    } on Object {
      return null;
    }
  }

  @override
  void reload() => web.window.location.reload();

  @override
  void reloadAt(String location) {
    // The app keeps its address after the "#" (the default of Flutter on
    // the web): move it there first, then reload.
    web.window.history.replaceState(null, '', '#$location');
    web.window.location.reload();
  }

  @override
  String? readTab(String key) => web.window.sessionStorage.getItem(key);

  @override
  void writeTab(String key, String value) =>
      web.window.sessionStorage.setItem(key, value);

  @override
  void removeTab(String key) => web.window.sessionStorage.removeItem(key);

  @override
  List<String> tabKeys(String prefix) {
    final storage = web.window.sessionStorage;
    return [
      for (var i = 0; i < storage.length; i++)
        if (storage.key(i) case final String key when key.startsWith(prefix))
          key,
    ];
  }

  @override
  void download(String name, String text) {
    final blob = web.Blob(
      [text.toJS].toJS,
      web.BlobPropertyBag(type: 'text/plain;charset=utf-8'),
    );
    final url = web.URL.createObjectURL(blob);
    web.HTMLAnchorElement()
      ..href = url
      ..download = name
      ..click();
    web.URL.revokeObjectURL(url);
  }

  @override
  String? readDevice(String key) => web.window.localStorage.getItem(key);

  @override
  void writeDevice(String key, String value) =>
      web.window.localStorage.setItem(key, value);

  @override
  void removeDevice(String key) => web.window.localStorage.removeItem(key);
}
