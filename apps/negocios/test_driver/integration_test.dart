// Host side of `flutter drive` for the Chrome tests of integration_test/
// (spec 005, E24 and E25): starts the test in the browser and reports it.
import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver();
