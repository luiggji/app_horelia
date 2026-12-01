import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/app/session/cross_tab_sign_out.dart';
import 'package:horelia_negocios/app/session/other_tab_storage.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuth extends Mock implements AuthRepository;

/// T136, finding 5: signing out in one tab signs out the others.
void main() {
  const sessionKey = 'FlutterSecureStorage.${SecureSessionStorage.sessionKey}';
  late _MockAuth auth;
  late StreamController<String?> changes;
  late bool stored;
  late CrossTabSignOut crossTab;

  setUp(() {
    auth = _MockAuth();
    changes = StreamController<String?>.broadcast();
    stored = false;
    when(auth.currentAccountId).thenReturn('account-1');
    when(auth.signOut).thenAnswer((_) async => const Success(null));
    crossTab = CrossTabSignOut(
      auth: auth,
      storageChanges: changes.stream,
      sessionStored: () async => stored,
    )..start();
  });

  tearDown(() async {
    crossTab.dispose();
    await changes.close();
  });

  Future<void> otherTab(String? key) async {
    changes.add(key);
    await pumpEventQueue();
  }

  test('the session removed in another tab signs out here', () async {
    await otherTab(sessionKey);
    verify(auth.signOut).called(1);
  });

  test('another tab clearing all of the storage signs out here', () async {
    await otherTab(null);
    verify(auth.signOut).called(1);
  });

  test('a session still stored (renewed in another tab) stays', () async {
    stored = true;
    await otherTab(sessionKey);
    verifyNever(auth.signOut);
  });

  test('other keys change nothing', () async {
    await otherTab('flutter.agenda.legend_seen');
    await otherTab('FlutterSecureStorage.horelia.supabase.pkce.verifier');
    verifyNever(auth.signOut);
  });

  test('signed out already: nothing to do', () async {
    when(auth.currentAccountId).thenReturn(null);
    await otherTab(sessionKey);
    verifyNever(auth.signOut);
  });

  test('events that come together sign out once', () async {
    final signedOut = Completer<Result<void>>();
    when(auth.signOut).thenAnswer((_) => signedOut.future);
    changes
      ..add(sessionKey)
      ..add(sessionKey)
      ..add(null);
    await pumpEventQueue();
    signedOut.complete(const Success(null));
    await pumpEventQueue();
    verify(auth.signOut).called(1);
  });

  test('a storage that cannot be read keeps the session', () async {
    crossTab.dispose();
    crossTab = CrossTabSignOut(
      auth: auth,
      storageChanges: changes.stream,
      sessionStored: () async => throw StateError('blocked'),
    )..start();
    await otherTab(sessionKey);
    verifyNever(auth.signOut);
  });

  test('after dispose nothing is heard', () async {
    crossTab.dispose();
    await otherTab(sessionKey);
    verifyNever(auth.signOut);
  });

  test('off the web no other tab ever speaks', () async {
    expect(await otherTabStorageChanges().isEmpty, isTrue);
  });
}
