import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/splash/domain/entities/start_destination.dart';
import 'package:horelia_cliente/features/splash/domain/use_cases/get_start_destination.dart';
import 'package:horelia_core/horelia_core.dart';

void main() {
  test('goes to the Início tab', () async {
    expect(
      await const GetStartDestination()(),
      const Success(StartDestination.home),
    );
  });
}
