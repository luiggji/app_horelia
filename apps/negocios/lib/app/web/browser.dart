/// The parts of the browser the panel of spec 010 touches: whether it is
/// online, the `version.json` of the site, reloading, the tab's
/// `sessionStorage` and the device's `localStorage`. Off the web (tests),
/// `MemoryBrowser` stands in.
library;

export 'browser_base.dart';
export 'browser_stub.dart' if (dart.library.js_interop) 'browser_web.dart';
