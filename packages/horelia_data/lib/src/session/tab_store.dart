/// The browser's `sessionStorage`: one store per tab, gone when the tab
/// closes (spec 010, ADR-0038, P2-A).
///
/// `dart:js_interop` exists only on the web, so the store is picked per
/// platform. Off the web there are no tabs: the values live in memory and
/// end with the app.
library;

export 'tab_store_stub.dart' if (dart.library.js_interop) 'tab_store_web.dart';
