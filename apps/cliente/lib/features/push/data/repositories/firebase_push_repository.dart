import 'dart:async';

import 'package:horelia_cliente/features/booking/data/mappers/agenda_failure_mapper.dart';
import 'package:horelia_cliente/features/push/data/mappers/push_message_mapper.dart';
import 'package:horelia_cliente/features/push/data/services/firebase_messaging_service.dart';
import 'package:horelia_cliente/features/push/data/services/local_notifications_service.dart';
import 'package:horelia_cliente/features/push/data/services/push_device_store.dart';
import 'package:horelia_cliente/features/push/data/services/push_devices_service.dart';
import 'package:horelia_cliente/features/push/data/services/system_settings_service.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_permission.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_tap.dart';
import 'package:horelia_cliente/features/push/domain/repositories/push_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';

/// [PushRepository] on Android with the push service in the build (spec
/// 006, contracts/app.md, research R5 and R9).
///
/// The device of the account is registered only with an account and the
/// permission; its id is kept here, and a message of any other id is not
/// shown. Nothing about the code of the device or the account goes to the
/// logs (FR-045).
class FirebasePushRepository implements PushRepository {
  FirebasePushRepository({
    required this._messaging,
    required this._notifications,
    required this._devices,
    required this._store,
    required this._flavor,
    this._appVersion,
    this._settings = const SystemSettingsService(),
  });

  final FirebaseMessagingService _messaging;
  final LocalNotificationsService _notifications;
  final PushDevicesService _devices;
  final PushDeviceStore _store;
  final SystemSettingsService _settings;

  /// `dev`, `stg` or `prod`.
  final String _flavor;
  final String? _appVersion;

  Future<Result<PushPermission>>? _asking;
  StreamSubscription<String>? _refreshes;

  /// Registers again when the push service changes the code (FR-022).
  void start() {
    _refreshes ??= _messaging.tokenRefreshes().listen(
      (_) => unawaited(syncDevice()),
    );
  }

  /// Stops following the changes of the code.
  Future<void> dispose() async {
    await _refreshes?.cancel();
  }

  @override
  Future<Result<PushPermission>> permission() => _guard(() async {
    if (await _notifications.areEnabled()) return PushPermission.granted;
    if (!await _notifications.asksPermission()) return PushPermission.denied;
    return await _store.permissionAsked()
        ? PushPermission.denied
        : PushPermission.notAsked;
  });

  @override
  Future<Result<PushPermission>> requestPermission() =>
      _asking ??= _guard(() async {
        await _store.markPermissionAsked();
        return await _notifications.requestPermission()
            ? PushPermission.granted
            : PushPermission.denied;
      }).whenComplete(() => _asking = null);

  @override
  Future<Result<void>> syncDevice() async {
    // The code of an account that signed out offline goes first, so the
    // next account never gets the old one (research R5).
    if (await _store.pendingTokenDelete()) {
      final released = await releaseToken();
      if (released is Failure || await _store.pendingTokenDelete()) {
        return const Failure(NetworkFailure());
      }
    }
    if (_devices.accountId == null) return const Success(null);
    final permission = (await this.permission()).valueOrNull;
    if (permission != PushPermission.granted) {
      final kept = await _store.deviceId();
      if (kept == null) return const Success(null);
      await _store.clearDeviceId();
      return (await unregisterDevice(kept)).map((_) {});
    }
    var registered = await _register();
    if (registered case Failure(
      failure: ConflictFailure(code: pushTokenTaken),
    )) {
      // The code of this phone still belongs to an account whose session
      // ended without signing out here: a new code, registered once more.
      // A second refusal goes back as it is, with no loop (FR-019).
      final deleted = await _guard(_messaging.deleteToken);
      if (deleted is Success) registered = await _register();
    }
    switch (registered) {
      case Success(:final value):
        await _store.saveDeviceId(value);
        return const Success(null);
      case Failure(:final failure) when AccountRefusals.refuses(failure):
        // The account was deleted elsewhere (the session ended with it).
        await _store.clearDeviceId();
        return registered.map((_) {});
      case Failure():
        // The permission stays; the next opening tries again.
        return registered.map((_) {});
    }
  }

  /// The refusal of `register_push_device` when the code of the phone is
  /// still registered to another active account.
  static const String pushTokenTaken = 'push_token_taken';

  /// Asks the push service for the code and registers it; the id of the
  /// device.
  Future<Result<String>> _register() async {
    final token = await _guard(_messaging.token);
    final code = token.valueOrNull;
    if (code == null) {
      return Failure(token.failureOrNull ?? const UnexpectedFailure());
    }
    return await guardAgenda(
      () async => _deviceIdOf(
        await _devices.register(
          token: code,
          flavor: _flavor,
          appVersion: _appVersion,
        ),
      ),
    );
  }

  @override
  Future<Result<String?>> forgetDevice() => _guard(() async {
    final kept = await _store.deviceId();
    await _store.clearDeviceId();
    await _notifications.cancelAll();
    return kept;
  });

  @override
  Future<Result<void>> unregisterDevice(String deviceId) =>
      guardAgenda(() => _devices.unregister(deviceId))
          .then((r) => r.map((_) {}));

  @override
  Future<Result<void>> releaseToken() async {
    try {
      await _messaging.deleteToken();
      await _store.setPendingTokenDelete(pending: false);
      return const Success(null);
    } on Object catch (error, stackTrace) {
      // Offline: done at the next opening, before any registration.
      await _store.setPendingTokenDelete(pending: true);
      return Failure(NetworkFailure(cause: error, stackTrace: stackTrace));
    }
  }

  @override
  Stream<PushTap> taps() async* {
    final launch = await _notifications.launchPayload();
    if (launch != null) {
      final tap = await _tapOf(launch);
      if (tap != null) yield tap;
    }
    await for (final payload in _notifications.taps()) {
      final tap = await _tapOf(payload);
      if (tap != null) yield tap;
    }
  }

  @override
  Future<Result<void>> openSystemSettings() =>
      _guard(_settings.openNotifications);

  Future<PushTap?> _tapOf(Map<String, String> payload) async {
    final kind = PushMessageMapper.kindOf(payload['kind']);
    final notificationId = payload['notification_id'];
    if (kind == null || notificationId == null || notificationId.isEmpty) {
      return null;
    }
    final kept = await _store.deviceId();
    final appointmentId = payload['appointment_id'];
    final mergeRequestId = payload['merge_request_id'];
    return PushTap(
      kind: kind,
      notificationId: notificationId,
      forThisAccount: kept != null && kept == payload['device_id'],
      appointmentId: appointmentId == null || appointmentId.isEmpty
          ? null
          : appointmentId,
      mergeRequestId: mergeRequestId == null || mergeRequestId.isEmpty
          ? null
          : mergeRequestId,
    );
  }

  static String _deviceIdOf(Object? answer) => switch (answer) {
    {'device_id': final String id} when id.isNotEmpty => id,
    [{'device_id': final String id}] when id.isNotEmpty => id,
    _ => throw const FormatException('register_push_device'),
  };

  static Future<Result<T>> _guard<T>(Future<T> Function() body) async {
    try {
      return Success(await body());
    } on Object catch (error, stackTrace) {
      return Failure(UnexpectedFailure(cause: error, stackTrace: stackTrace));
    }
  }
}
