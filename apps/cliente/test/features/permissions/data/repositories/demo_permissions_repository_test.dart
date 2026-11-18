import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/permissions/data/repositories/demo_permissions_repository.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_core/horelia_core.dart';

void main() {
  late DemoController demo;

  setUp(() => demo = DemoController(latency: Duration.zero));
  tearDown(() => demo.dispose());

  test('grants each permission, also when asked again', () async {
    final repository = DemoPermissionsRepository(demo);
    for (final kind in PermissionKind.values) {
      expect(await repository.request(kind), const Success(true));
      expect(await repository.request(kind), const Success(true));
    }
  });

  test('fails without connection in that scenario', () async {
    demo.scenario.value = DemoScenario.offline;
    expect(
      await DemoPermissionsRepository(demo).request(PermissionKind.location),
      const Failure<bool>(NetworkFailure()),
    );
  });
}
