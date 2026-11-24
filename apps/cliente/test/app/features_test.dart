import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/features.dart';
import 'package:horelia_cliente/app/flavor.dart';

void main() {
  group('AppFeatures', () {
    test('is on in dev and stg and off in prod without the field', () {
      expect(AppFeatures.resolve(AppFlavor.dev, '').realData, isTrue);
      expect(AppFeatures.resolve(AppFlavor.stg, '').realData, isTrue);
      expect(AppFeatures.resolve(AppFlavor.prod, '').realData, isFalse);
    });

    test('follows the field of the config when it is there', () {
      expect(AppFeatures.resolve(AppFlavor.dev, 'false').realData, isFalse);
      expect(AppFeatures.resolve(AppFlavor.prod, 'true').realData, isTrue);
      expect(AppFeatures.resolve(AppFlavor.stg, ' TRUE ').realData, isTrue);
    });

    test('falls back to the flavor for anything but true or false', () {
      expect(AppFeatures.resolve(AppFlavor.prod, 'sim').realData, isFalse);
      expect(AppFeatures.resolve(AppFlavor.dev, '1').realData, isTrue);
    });

    test('reads the build define, absent in the tests', () {
      expect(AppFeatures.fromEnvironment(AppFlavor.prod), const AppFeatures());
    });

    test('is off by default, the app of spec 002', () {
      expect(const AppFeatures().realData, isFalse);
      expect(const AppFeatures(), const AppFeatures());
      expect(
        const AppFeatures(realData: true).toString(),
        'AppFeatures(realData: true)',
      );
    });
  });
}
