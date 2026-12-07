import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:horelia_negocios/features/web_notifications/data/services/web_push_bridge_base.dart';
import 'package:horelia_negocios/features/web_notifications/domain/entities/web_push.dart';
import 'package:web/web.dart' as web;

/// The Web Push of this page.
WebPushBridge currentWebPushBridge() => _bridge;

final WebPushBridge _bridge = _WebPushBridge();

class _WebPushBridge implements WebPushBridge {
  bool Function(String establishmentId)? _showing;
  bool _listening = false;

  JSObject get _window => web.window as JSObject;
  JSObject get _navigator => web.window.navigator as JSObject;

  @override
  bool get supported =>
      _navigator.has('serviceWorker') &&
      _window.has('PushManager') &&
      _window.has('Notification');

  @override
  bool get apple {
    final agent = web.window.navigator.userAgent;
    return agent.contains('iPhone') ||
        agent.contains('iPad') ||
        (agent.contains('Macintosh') &&
            web.window.navigator.maxTouchPoints > 1);
  }

  @override
  bool get standalone {
    final appleStandalone = _navigator.getProperty<JSAny?>('standalone'.toJS);
    return web.window.matchMedia('(display-mode: standalone)').matches ||
        (appleStandalone.isA<JSBoolean>() &&
            (appleStandalone! as JSBoolean).toDart);
  }

  static PushPermission _permissionOf(String value) => switch (value) {
    'granted' => PushPermission.granted,
    'denied' => PushPermission.denied,
    _ => PushPermission.ask,
  };

  @override
  PushPermission get permission => _window.has('Notification')
      ? _permissionOf(web.Notification.permission)
      : PushPermission.denied;

  @override
  Future<PushPermission> requestPermission() async =>
      _permissionOf((await web.Notification.requestPermission().toDart).toDart);

  Future<web.PushManager> _manager() async {
    final registration = await web.window.navigator.serviceWorker.ready.toDart;
    return registration.pushManager;
  }

  static PushSubscriptionKeys? _keysOf(web.PushSubscription? subscription) {
    if (subscription == null) return null;
    final json = subscription.toJSON() as JSObject;
    String? text(JSObject? from, String key) {
      final value = from?.getProperty<JSAny?>(key.toJS);
      return value.isA<JSString>() ? (value! as JSString).toDart : null;
    }

    final keys = json.getProperty<JSAny?>('keys'.toJS);
    final keysObject = keys.isA<JSObject>() ? keys! as JSObject : null;
    final endpoint = text(json, 'endpoint');
    final p256dh = text(keysObject, 'p256dh');
    final auth = text(keysObject, 'auth');
    if (endpoint == null || p256dh == null || auth == null) return null;
    return PushSubscriptionKeys(endpoint: endpoint, p256dh: p256dh, auth: auth);
  }

  @override
  Future<PushSubscriptionKeys?> current() async {
    if (!supported) return null;
    final manager = await _manager();
    return _keysOf(await manager.getSubscription().toDart);
  }

  /// The public key as bytes: base64url without padding.
  static Uint8List _keyBytes(String key) {
    final padded = key.padRight((key.length + 3) ~/ 4 * 4, '=');
    return base64Url.decode(padded);
  }

  @override
  Future<PushSubscriptionKeys> subscribe(String vapidPublicKey) async {
    final manager = await _manager();
    final subscription = await manager
        .subscribe(
          web.PushSubscriptionOptionsInit(
            userVisibleOnly: true,
            applicationServerKey: _keyBytes(vapidPublicKey).toJS,
          ),
        )
        .toDart;
    final keys = _keysOf(subscription);
    if (keys == null) throw StateError('subscription without keys');
    return keys;
  }

  @override
  Future<String?> unsubscribe() async {
    if (!supported) return null;
    final manager = await _manager();
    final subscription = await manager.getSubscription().toDart;
    if (subscription == null) return null;
    final endpoint = subscription.endpoint;
    await subscription.unsubscribe().toDart;
    return endpoint;
  }

  @override
  String get deviceLabel {
    final agent = web.window.navigator.userAgent;
    final browser = agent.contains('Edg/')
        ? 'Edge'
        : agent.contains('Chrome/')
        ? 'Chrome'
        : agent.contains('Firefox/')
        ? 'Firefox'
        : 'Safari';
    final device = apple
        ? 'iPhone'
        : agent.contains('Android')
        ? 'Android'
        : 'computador';
    return '$browser · $device';
  }

  @override
  String get platform => apple
      ? 'ios'
      : web.window.navigator.userAgent.contains('Android')
      ? 'android'
      : 'desktop';

  @override
  void answerShowing(bool Function(String establishmentId) showing) {
    _showing = showing;
    if (_listening || !_navigator.has('serviceWorker')) return;
    _listening = true;
    web.window.navigator.serviceWorker.addEventListener(
      'message',
      ((web.MessageEvent event) {
        final data = event.data;
        if (data == null || !data.isA<JSObject>()) return;
        final message = data as JSObject;
        final type = message.getProperty<JSAny?>('type'.toJS);
        if (!type.isA<JSString>() ||
            (type! as JSString).toDart != 'horelia.isShowingSalon') {
          return;
        }
        final id = message.getProperty<JSAny?>('establishmentId'.toJS);
        final showing =
            web.document.visibilityState == 'visible' &&
            id.isA<JSString>() &&
            (_showing?.call((id! as JSString).toDart) ?? false);
        if (event.ports.toDart.isEmpty) return;
        final answer = JSObject()..setProperty('showing'.toJS, showing.toJS);
        event.ports.toDart.first.postMessage(answer);
      }).toJS,
    );
  }
}
