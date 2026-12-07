/// The Web Push of the browser, through `dart:js_interop` (ADR-0040):
/// `push-sw.js`, the permission and the subscription. Off the web (tests),
/// `FakeWebPushBridge` stands in.
library;

export 'web_push_bridge_base.dart';
export 'web_push_bridge_stub.dart'
    if (dart.library.js_interop) 'web_push_bridge_web.dart';
