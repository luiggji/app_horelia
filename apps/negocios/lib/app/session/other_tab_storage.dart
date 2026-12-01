/// The keys of the browser's `localStorage` that another tab of the same
/// site changed (the `storage` event; null when that tab cleared it all).
/// Off the web, nothing ever comes.
library;

export 'other_tab_storage_stub.dart'
    if (dart.library.js_interop) 'other_tab_storage_web.dart';
