import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_negocios/features/security/domain/repositories/session_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

// Spec 010, FR-028 (B4 of the security review): the storage the app starts
// Supabase with is the one the panel moves the session in. On the salon
// computer the session lives only in the tab (sessionStorage), never in the
// browser, and leaves both places on sign out.
void main() {
  test('the salon computer keeps the session only in the tab', () async {
    await GetIt.instance.reset();
    SharedPreferences.setMockInitialValues({});
    final device = MemoryTabStore();
    final tab = MemoryTabStore();
    final storage = PanelSessionStorage(
      device: BrowserSessionStorage(device),
      tab: BrowserSessionStorage(tab),
    );
    await storage.initialize();
    configureDependencies(
      flavor: AppFlavor.dev,
      registerAccount: (getIt) =>
          getIt.registerSingleton<AuthRepository>(signedInAuth()),
      preferences: await SharedPreferences.getInstance(),
      clock: FixedClock(boardNow),
      panelStorage: storage,
    );
    expect(identical(getIt<PanelSessionStorage>(), storage), isTrue);

    await storage.persistSession('{"access_token":"a"}');
    expect(device.values, isNotEmpty);
    expect(tab.values, isEmpty);

    await getIt<SessionRepository>().useSharedDevice(shared: true);
    expect(getIt<SessionRepository>().sharedDevice, isTrue);
    expect(device.values, isEmpty, reason: 'nothing left in the browser');
    expect(tab.values, isNotEmpty);

    await storage.removePersistedSession();
    expect(device.values, isEmpty);
    expect(tab.values, isEmpty);
  });
}
