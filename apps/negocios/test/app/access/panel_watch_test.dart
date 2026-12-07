import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/access/draft_store.dart';
import 'package:horelia_negocios/app/access/panel_watch.dart';
import 'package:horelia_negocios/app/web/browser.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/entities/salon_access.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockEstablishments extends Mock implements EstablishmentsRepository;

const SalonAccess _ok = SalonAccess(
  role: MembershipRole.manager,
  establishmentStatus: EstablishmentStatus.approved,
);

// Spec 010, T067: the checks moved to the top of the app, the build against
// the one published, the drafts kept across a reload and the connection.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AccessWatch', () {
    late _MockEstablishments establishments;
    late AccessGate gate;
    String? salon = 's1';
    var calls = 0;
    Result<SalonAccess> answer = const Success(_ok);

    setUp(() {
      salon = 's1';
      calls = 0;
      answer = const Success(_ok);
      establishments = _MockEstablishments();
      when(() => establishments.getAccess(any())).thenAnswer((_) async {
        calls++;
        return answer;
      });
      gate = AccessGate(establishments);
    });

    test('checks every five minutes while visible and when the tab comes '
        'back', () {
      fakeAsync((async) {
        final watch = AccessWatch(gate: gate, currentSalon: () => salon)
          ..start();
        async.elapse(const Duration(minutes: 5));
        expect(calls, 1);
        async.elapse(const Duration(minutes: 5));
        expect(calls, 2);
        WidgetsBinding.instance.handleAppLifecycleStateChanged(
          AppLifecycleState.hidden,
        );
        async.elapse(const Duration(minutes: 15));
        expect(calls, 2);
        WidgetsBinding.instance.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        async.flushMicrotasks();
        expect(calls, 3);
        async.elapse(const Duration(minutes: 5));
        expect(calls, 4);
        watch.dispose();
        async.elapse(const Duration(minutes: 5));
        expect(calls, 4);
      });
    });

    test('asks nothing outside a salon', () async {
      salon = null;
      final watch = AccessWatch(gate: gate, currentSalon: () => salon);
      await watch.check();
      expect(calls, 0);
      watch.dispose();
    });

    test('tells the salon she lost', () async {
      final watch = AccessWatch(gate: gate, currentSalon: () => salon);
      final lost = <String>[];
      final sub = watch.lost.listen(lost.add);
      await watch.check();
      expect(lost, isEmpty);
      answer = const Failure(NotFoundFailure());
      await watch.check();
      await Future<void>.delayed(Duration.zero);
      expect(lost, ['s1']);
      answer = const Failure(NetworkFailure());
      await watch.check();
      await Future<void>.delayed(Duration.zero);
      expect(lost, ['s1']);
      // Another salon than the one on screen does not count.
      salon = 's2';
      answer = const Success(_ok);
      await gate.refresh('s1');
      answer = const Failure(NotFoundFailure());
      await gate.refresh('s1');
      await Future<void>.delayed(Duration.zero);
      expect(lost, ['s1']);
      await sub.cancel();
      watch.dispose();
    });
  });

  group('VersionWatch', () {
    late MemoryBrowser browser;

    setUp(() => browser = MemoryBrowser(published: 41));

    blocTest<VersionWatch, VersionState>(
      'says nothing while the published build is not newer',
      build: () => VersionWatch(build: 41, browser: browser),
      act: (watch) => watch.check(),
      expect: () => <VersionState>[],
    );

    blocTest<VersionWatch, VersionState>(
      'says when a newer build is out, once',
      build: () => VersionWatch(build: 40, browser: browser),
      act: (watch) async {
        await watch.check();
        await watch.check();
      },
      expect: () => [const VersionState(newVersion: true)],
    );

    blocTest<VersionWatch, VersionState>(
      'a development build never asks to update',
      build: () => VersionWatch(build: 0, browser: browser),
      act: (watch) => watch.check(),
      expect: () => <VersionState>[],
    );

    blocTest<VersionWatch, VersionState>(
      'an unreadable version.json says nothing',
      build: () => VersionWatch(build: 40, browser: MemoryBrowser()),
      act: (watch) => watch.check(),
      expect: () => <VersionState>[],
    );

    test('updating keeps the drafts and reloads on the same screen, once', () {
      var kept = 0;
      final watch = VersionWatch(
        build: 40,
        browser: browser,
        keepDrafts: () => kept++,
      )..update('/e/s1/agenda');
      expect(kept, 1);
      watch.update('/e/s1/agenda');
      expect(kept, 1);
      expect(browser.reloads, 1);
      expect(browser.reloadedAt, '/e/s1/agenda');
      expect(watch.state, const VersionState(updating: true));
      expect(const VersionState(updating: true).hashCode, watch.state.hashCode);
      unawaited(watch.close());
    });

    test('checks on the clock with the test clock', () {
      fakeAsync((async) {
        final watch = VersionWatch(build: 40, browser: browser)..start();
        async.elapse(const Duration(minutes: 4));
        expect(watch.state.newVersion, isFalse);
        async.elapse(const Duration(minutes: 1));
        expect(watch.state.newVersion, isTrue);
        unawaited(watch.close());
        async.flushMicrotasks();
      });
    });
  });

  group('ConnectivityWatch', () {
    test('follows the browser and reads it again on retry', () async {
      final browser = MemoryBrowser();
      final watch = ConnectivityWatch(browser);
      expect(watch.state, isTrue);
      browser.setOnline(online: false);
      await Future<void>.delayed(Duration.zero);
      expect(watch.state, isFalse);
      browser.setOnline(online: false);
      watch.retry();
      expect(watch.state, isFalse);
      browser.setOnline(online: true);
      await Future<void>.delayed(Duration.zero);
      expect(watch.state, isTrue);
      await watch.close();
    });
  });

  group('DraftStore', () {
    test('keeps a draft by its address, given back once', () {
      final browser = MemoryBrowser();
      final store = DraftStore(browser)
        ..save('/e/s1/registration', {'name': 'Studio Bela Flor'})
        ..save('/e/s1/empty', {});
      expect(browser.tab.length, 1);
      expect(store.take('/e/s1/registration'), {'name': 'Studio Bela Flor'});
      expect(store.take('/e/s1/registration'), isNull);
      browser.tab['horelia.draft:/x'] = 'não é json';
      expect(store.take('/x'), isNull);
      browser.tab['horelia.draft:/y'] = '[1]';
      expect(store.take('/y'), isNull);
      store
        ..save('/a', {'a': '1'})
        ..save('/b', {'b': '2'});
      browser.tab['other'] = 'fica';
      store.clear();
      expect(browser.tab, {'other': 'fica'});
    });
  });

  group('buildNumberOf', () {
    test('reads the build of version.json', () {
      expect(buildNumberOf({'build_number': '42'}), 42);
      expect(buildNumberOf({'build_number': 7}), 7);
      expect(buildNumberOf({'build_number': 'x'}), isNull);
      expect(buildNumberOf({'version': '0.1.0'}), isNull);
      expect(buildNumberOf('42'), isNull);
    });
  });

  group('MemoryBrowser', () {
    test('keeps the device values apart from the tab', () async {
      final browser = MemoryBrowser()..writeDevice('k', 'v');
      expect(browser.readDevice('k'), 'v');
      expect(browser.readTab('k'), isNull);
      browser
        ..removeDevice('k')
        ..reload();
      expect(browser.readDevice('k'), isNull);
      expect(browser.reloads, 1);
      expect(await browser.deployedBuild(), isNull);
      expect(currentBrowser().online, isTrue);
    });
  });
}
