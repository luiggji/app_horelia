import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/flavor.dart';

void main() {
  test('only production hides the environment', () {
    expect(AppFlavor.dev.showsEnvironment, isTrue);
    expect(AppFlavor.stg.showsEnvironment, isTrue);
    expect(AppFlavor.prod.showsEnvironment, isFalse);
  });
}
