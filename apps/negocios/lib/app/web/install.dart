/// Installing the panel on the home screen (spec 010, FR-039): the
/// `beforeinstallprompt` of Chrome and Edge kept for later, the
/// `appinstalled` that follows and whether the page already runs on its
/// own screen. Off the web (tests), `FakeInstallBridge` stands in.
library;

export 'install_base.dart';
export 'install_stub.dart' if (dart.library.js_interop) 'install_web.dart';
