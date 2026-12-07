import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/web_notifications/data/services/web_push_bridge.dart';
import 'package:horelia_negocios/features/web_notifications/data/services/web_push_service.dart';
import 'package:horelia_negocios/features/web_notifications/domain/entities/web_push.dart';
import 'package:horelia_negocios/features/web_notifications/domain/repositories/web_push_repository.dart';

/// The notices of this browser: the permission and the subscription from
/// the browser, the registration in the database (ADR-0040).
class BrowserWebPushRepository implements WebPushRepository {
  BrowserWebPushRepository({
    required this._bridge,
    required this._service,
    required this._vapidPublicKey,
  });

  final WebPushBridge _bridge;
  final WebPushService _service;

  /// Null while the key is empty: everything stays off.
  final String? _vapidPublicKey;

  @override
  bool get available => _vapidPublicKey != null;

  @override
  Future<WebPushStatus> status() async {
    if (_bridge.apple && !_bridge.standalone) {
      return WebPushStatus.appleInstallFirst;
    }
    if (!_bridge.supported) return WebPushStatus.unsupported;
    switch (_bridge.permission) {
      case PushPermission.denied:
        return WebPushStatus.denied;
      case PushPermission.ask:
        return WebPushStatus.notAsked;
      case PushPermission.granted:
        try {
          return await _bridge.current() == null
              ? WebPushStatus.off
              : WebPushStatus.on;
        } on Object {
          return WebPushStatus.off;
        }
    }
  }

  @override
  Future<Result<WebPushStatus>> enable() async {
    final key = _vapidPublicKey;
    if (key == null) return Success(await status());
    final before = await status();
    if (before != WebPushStatus.notAsked && before != WebPushStatus.off) {
      return Success(before);
    }
    if (_bridge.permission != PushPermission.granted) {
      switch (await _bridge.requestPermission()) {
        case PushPermission.denied:
          return const Success(WebPushStatus.denied);
        case PushPermission.ask:
          // Closed without answering: the invitation stays.
          return const Success(WebPushStatus.notAsked);
        case PushPermission.granted:
          break;
      }
    }
    final PushSubscriptionKeys keys;
    try {
      keys = await _bridge.subscribe(key);
    } on Object catch (error, stackTrace) {
      return Failure(UnexpectedFailure(cause: error, stackTrace: stackTrace));
    }
    final registered = await guardSupabase(
      () => _service.register(keys, _bridge.deviceLabel),
    );
    switch (registered) {
      case Success():
        return const Success(WebPushStatus.on);
      case Failure(:final failure):
        // Not in the database: this browser would wait for nothing.
        await _quietly(_bridge.unsubscribe);
        return Failure(failure);
    }
  }

  @override
  Future<Result<WebPushStatus>> disable() async {
    final String? ended;
    try {
      ended = await _bridge.unsubscribe();
    } on Object catch (error, stackTrace) {
      return Failure(UnexpectedFailure(cause: error, stackTrace: stackTrace));
    }
    if (ended case final endpoint?) {
      final result = await guardSupabase(() => _service.unregister(endpoint));
      if (result case Failure(:final failure)) return Failure(failure);
    }
    return Success(await status());
  }

  @override
  Future<void> beforeSignOut() async {
    if (!available || !_bridge.supported) return;
    await _quietly(() async {
      final keys = await _bridge.current();
      if (keys == null) return null;
      await guardSupabase(() => _service.unregister(keys.endpoint));
      return await _bridge.unsubscribe();
    });
  }

  @override
  void answerShowing(bool Function(String establishmentId) showing) {
    if (available) _bridge.answerShowing(showing);
  }

  static Future<void> _quietly(Future<Object?> Function() action) async {
    try {
      await action();
    } on Object {
      // Never stops what comes after it.
    }
  }
}
