import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/discover/data/services/recent_searches_store.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/fake_account_services.dart';

/// The account of `horelia_auth` with the device store of the app
/// (`clientDeviceStore`, the one the bootstrap builds): the recent searches
/// of Descobrir are personal data and go with the session (spec 003, FR-030
/// and research R16; spec 004, FR-043).
void main() {
  late FakeAccountServices account;
  late RecentSearchesStore recent;

  setUp(() async {
    account = await FakeAccountServices.create();
    recent = RecentSearchesStore();
    await recent.remember('escova');
  });

  tearDown(() => account.dispose());

  Future<void> signedIn() async {
    account
      ..signIn()
      ..profileRow(completeRow);
    expect(
      await account.session.currentSession(),
      const Success(AuthSession.signedIn),
    );
  }

  test('the device store of the app names the recent searches', () {
    expect(account.device.personalDataKeys, [RecentSearchesStore.key]);
  });

  group('the recent searches go', () {
    test('when she signs out', () async {
      await signedIn();

      expect(await account.session.signOut(), const Success<void>(null));

      expect(await recent.read(), isEmpty);
    });

    test('when the account is deleted', () async {
      await signedIn();

      await account.session.accountDeleted();

      expect(await recent.read(), isEmpty);
    });

    test('when the server ends the session', () async {
      await signedIn();

      account.current = null;
      account.changes.add(
        const AuthState(
          AuthChangeEvent.signedOut,
          null,
          signOutReason: SignOutReason.sessionExpired,
        ),
      );
      await pumpEventQueue();

      expect(await recent.read(), isEmpty);
    });
  });

  test('a guest keeps them', () async {
    expect(await account.session.continueAsGuest(), const Success<void>(null));

    expect(await recent.read(), ['escova']);
  });
}
