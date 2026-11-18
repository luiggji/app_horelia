import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_view_model.dart';

void main() {
  test('registers the flavor and a new splash cubit each time', () async {
    final container = GetIt.asNewInstance();
    configureDependencies(flavor: AppFlavor.stg, container: container);

    expect(container<AppFlavor>(), AppFlavor.stg);
    expect(container<Analytics>(), isA<DisabledAnalytics>());
    final first = container<SplashViewModel>();
    final second = container<SplashViewModel>();
    expect(first, isNot(same(second)));

    await first.close();
    await second.close();
  });

  test('uses the app locator by default', () async {
    addTearDown(getIt.reset);
    configureDependencies(flavor: AppFlavor.dev);

    expect(getIt<AppFlavor>(), AppFlavor.dev);
  });
}
