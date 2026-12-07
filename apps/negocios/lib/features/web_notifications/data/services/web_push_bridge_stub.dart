import 'package:horelia_negocios/features/web_notifications/data/services/web_push_bridge_base.dart';

/// Off the web there are no notices of the browser.
WebPushBridge currentWebPushBridge() => _bridge;

final WebPushBridge _bridge = FakeWebPushBridge(supported: false);
