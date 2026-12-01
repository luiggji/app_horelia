import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_permission.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_tap.dart';
import 'package:horelia_cliente/features/push/domain/repositories/push_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// The permission of the demonstration (spec 002), kept in memory.
class DemoPushMemory {
  PushPermission permission = PushPermission.notAsked;
}

/// [PushRepository] of the demonstration: a phone that never asked, which
/// allows when asked, so the offer of CLI-06 and CLI-35 can be seen without
/// the push service. Nothing is registered and no notification arrives.
class DemoPushRepository implements PushRepository {
  DemoPushRepository(this._demo);

  final DemoController _demo;

  DemoPushMemory get _memory => _demo.memory(DemoPushMemory.new);

  @override
  Future<Result<PushPermission>> permission() async =>
      Success(_memory.permission);

  @override
  Future<Result<PushPermission>> requestPermission() =>
      _demo.respond(() => _memory.permission = PushPermission.granted);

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
  Future<Result<void>> openSystemSettings() async => const Success(null);
}
