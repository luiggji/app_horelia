import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/config/turnstile_config.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/features/auth/auth_di.dart';
import 'package:horelia_cliente/features/auth/domain/services/entry_check.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/entry_check_host.dart';

import '../../helpers/fake_account.dart';
import '../../helpers/fake_entry_check.dart';

/// The entry check in the container (spec 010, ADR-0039).
void main() {
  GetIt configure({TurnstileConfig turnstile = const TurnstileConfig()}) {
    final container = GetIt.asNewInstance();
    addTearDown(container.reset);
    configureDependencies(
      registerAccount: registerFakeAccount,
      flavor: AppFlavor.dev,
      turnstile: turnstile,
      container: container,
    );
    return container;
  }

  test('without the keys, no check and no web view', () async {
    final container = configure();

    expect(container<TurnstileConfig>().enabled, isFalse);
    expect(container<EntryCheck>(), isA<NoEntryCheck>());
    expect(container.isRegistered<EntryCheckFrameBuilder>(), isFalse);
    await container<SignInViewModel>().close();
  });

  test('with the keys, the check and the frame of its page', () {
    final container = configure(
      turnstile: const TurnstileConfig(
        siteKey: '1x00000000000000000000AA',
        pageUrl: 'https://negocios.horelia.test/turnstile.html',
      ),
    );

    // Made only when an entry screen asks: no web view in this test.
    expect(container.isRegistered<EntryCheck>(), isTrue);
    expect(container.isRegistered<EntryCheckFrameBuilder>(), isTrue);
  });

  test('a check registered before is kept', () async {
    final container = GetIt.asNewInstance();
    addTearDown(container.reset);
    final check = FakeEntryCheck();
    container.registerSingleton<EntryCheck>(check);
    configureDependencies(
      registerAccount: registerFakeAccount,
      flavor: AppFlavor.dev,
      container: container,
    );

    expect(container<EntryCheck>(), same(check));
    await check.dispose();
  });

  test('E75 switches the keys: the check of the new config', () async {
    final container = configure();

    await registerEntryCheck(
      container,
      const TurnstileConfig(
        siteKey: '2x00000000000000000000AB',
        pageUrl: 'http://10.0.2.2:8080/turnstile.html',
      ),
    );
    expect(container.isRegistered<EntryCheckFrameBuilder>(), isTrue);
    expect(container.isRegistered<EntryCheck>(), isTrue);

    await registerEntryCheck(container, const TurnstileConfig());
    expect(container<EntryCheck>(), isA<NoEntryCheck>());
    expect(container.isRegistered<EntryCheckFrameBuilder>(), isFalse);
  });
}
