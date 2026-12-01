import 'package:horelia_cliente/features/push/domain/entities/push_permission.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_tap.dart';
import 'package:horelia_core/horelia_core.dart';

/// The notifications of this phone (spec 006, contracts/app.md): the
/// permission, the device of the account and the taps. A build without push
/// answers `unsupported` and does nothing.
abstract interface class PushRepository {
  /// The permission on this phone now.
  Future<Result<PushPermission>> permission();

  /// Asks the phone (Android 13 or newer). One request at a time: a second
  /// call while the first is open gets the same answer.
  Future<Result<PushPermission>> requestPermission();

  /// With an account and the permission: registers this device for the
  /// account and keeps its id; without the permission: unregisters it. A
  /// pending removal of the code of a signed-out account runs first.
  Future<Result<void>> syncDevice();

  /// Steps 1 and 2 of "Sair da conta" (FR-020), without the network: forgets
  /// the device id kept for the account, so nothing of it shows any more,
  /// and clears the notifications of Horélia from the tray. Answers the id
  /// that was kept, if any.
  Future<Result<String?>> forgetDevice();

  /// Step 3: the server forgets [deviceId] (`unregister_push_device`).
  Future<Result<void>> unregisterDevice(String deviceId);

  /// Step 5: removes the code of this installation from the push service;
  /// without a connection, keeps it pending for the next opening.
  Future<Result<void>> releaseToken();

  /// Taps on the notifications, the one that opened the app first.
  Stream<PushTap> taps();

  /// Opens the notification settings of Horélia on the phone.
  Future<Result<void>> openSystemSettings();
}
