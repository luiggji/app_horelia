import 'package:horelia_cliente/features/push/domain/entities/push_permission.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_tap.dart';
import 'package:horelia_cliente/features/push/domain/repositories/push_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [PushRepository] where there is no push: the iPhone, the web preview and
/// a build without the keys of the push service (FR-011, FR-018). It
/// answers `unsupported` and does nothing, so the app runs as before.
class DisabledPushRepository implements PushRepository {
  const DisabledPushRepository();

  @override
  Future<Result<PushPermission>> permission() async =>
      const Success(PushPermission.unsupported);

  @override
  Future<Result<PushPermission>> requestPermission() async =>
      const Success(PushPermission.unsupported);

  @override
  Future<Result<void>> syncDevice() async => const Success(null);

  @override
  Future<Result<String?>> forgetDevice() async => const Success(null);

  @override
  Future<Result<void>> unregisterDevice(String deviceId) async =>
      const Success(null);

  @override
  Future<Result<void>> releaseToken() async => const Success(null);

  @override
  Stream<PushTap> taps() => const Stream.empty();

  @override
  Future<Result<void>> openSystemSettings() async =>
      const Failure(UnexpectedFailure());
}
