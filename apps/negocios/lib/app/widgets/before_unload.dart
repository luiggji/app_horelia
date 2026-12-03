/// Asks the browser to confirm before the page is closed or reloaded (the
/// `beforeunload` event; spec 009, R14). Off the web there is no page to
/// close: nothing is asked.
library;

export 'before_unload_stub.dart'
    if (dart.library.js_interop) 'before_unload_web.dart';
