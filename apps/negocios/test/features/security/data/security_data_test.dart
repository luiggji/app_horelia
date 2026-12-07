import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/app/access/draft_store.dart';
import 'package:horelia_negocios/app/web/browser.dart';
import 'package:horelia_negocios/features/security/data/mappers/second_step_mapper.dart';
import 'package:horelia_negocios/features/security/data/repositories/panel_session_repository.dart';
import 'package:horelia_negocios/features/security/data/repositories/supabase_second_factor_repository.dart';
import 'package:horelia_negocios/features/security/data/services/demo_second_step.dart';
import 'package:horelia_negocios/features/security/data/services/second_step_service.dart';
import 'package:horelia_negocios/features/security/domain/entities/second_step.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockAuth extends Mock implements AuthRepository;

class _MockMfa extends Mock implements MfaService;

class _MockService extends Mock implements SecondStepService;

final DateTime _created = DateTime.utc(2026, 12, 2);

// Spec 010, T074: the second step over the Auth and the function, and the
// session of the panel.
void main() {
  group('SecondFactorRepository on the demonstration', () {
    var now = DateTime.utc(2026, 12, 7, 13, 32);
    late DemoMfaService mfa;
    late SupabaseSecondFactorRepository repository;

    setUp(() {
      now = DateTime.utc(2026, 12, 7, 13, 32);
      final clock = _Clock(() => now);
      mfa = DemoMfaService(clock: clock);
      repository = SupabaseSecondFactorRepository(
        mfa: mfa,
        service: DemoSecondStepService(mfa, clock: clock),
      );
    });

    test('enrolls, confirms and says since when', () async {
      expect(
        (await repository.status()).valueOrNull,
        const SecondStepStatus(enabled: false),
      );
      final first = (await repository.enroll()).valueOrNull!;
      // An unfinished enrollment is replaced by the next one.
      final enrollment = (await repository.enroll()).valueOrNull!;
      expect(enrollment.factorId, isNot(first.factorId));
      expect((await mfa.factors()).valueOrNull, hasLength(1));
      final wrong = await repository.confirm(enrollment, '000000');
      expect(
        wrong.failureOrNull,
        isA<ConflictFailure>().having(
          (f) => f.code,
          'code',
          ConflictCodes.secondStepInvalid,
        ),
      );
      expect(
        await repository.confirm(enrollment, '123456'),
        isA<Success<void>>(),
      );
      expect(
        (await repository.status()).valueOrNull,
        SecondStepStatus(enabled: true, since: now),
      );
      expect(SecondStepStatus(enabled: true, since: now).hashCode, isNonZero);
    });

    test('five wrong codes lock for 15 minutes, with the end', () async {
      final enrollment = (await repository.enroll()).valueOrNull!;
      await repository.confirm(enrollment, '123456');
      for (var i = 0; i < 4; i++) {
        expect(
          SecondStepMapper.lockedUntil(
            (await repository.verify('1')).failureOrNull!,
          ),
          isNull,
        );
      }
      final locked = (await repository.verify('1')).failureOrNull!;
      expect(
        SecondStepMapper.lockedUntil(locked),
        now.add(const Duration(minutes: 15)),
      );
      // Even the right code waits for the end of the lock.
      expect(
        (await repository.verify('123456')).failureOrNull,
        isA<ConflictFailure>().having(
          (f) => f.code,
          'code',
          ConflictCodes.secondStepLocked,
        ),
      );
      now = now.add(const Duration(minutes: 16));
      expect(await repository.verify('123456'), isA<Success<void>>());
    });

    test('verify without a factor is not found', () async {
      expect(
        (await repository.verify('123456')).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });

    test('a recovery code works once and removes the app', () async {
      final enrollment = (await repository.enroll()).valueOrNull!;
      await repository.confirm(enrollment, '123456');
      final codes = (await repository.createRecoveryCodes()).valueOrNull!;
      expect(codes.codes, hasLength(10));
      expect(codes.asText().split('\n'), codes.codes);
      expect(codes.toString(), 'RecoveryCodes(10)');
      expect(codes, RecoveryCodes(List.of(codes.codes)));
      expect(codes.hashCode, RecoveryCodes(List.of(codes.codes)).hashCode);
      expect(
        await repository.recover(' ${codes.codes.first.toLowerCase()} '),
        isA<Success<void>>(),
      );
      expect((await repository.status()).valueOrNull?.enabled, isFalse);
      expect(
        (await repository.recover(codes.codes.first)).failureOrNull,
        isA<ConflictFailure>(),
      );
    });
  });

  group('SecondFactorRepository failures', () {
    late _MockMfa mfa;
    late _MockService service;
    late SupabaseSecondFactorRepository repository;
    final factor = MfaFactor(
      id: 'f1',
      status: MfaFactorStatus.verified,
      createdAt: _created,
    );

    setUp(() {
      mfa = _MockMfa();
      service = _MockService();
      repository = SupabaseSecondFactorRepository(mfa: mfa, service: service);
    });

    test('a failed list of factors comes back', () async {
      when(mfa.factors)
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      expect((await repository.status()).failureOrNull, isA<NetworkFailure>());
      expect((await repository.enroll()).failureOrNull, isA<NetworkFailure>());
      expect(
        (await repository.verify('1')).failureOrNull,
        isA<NetworkFailure>(),
      );
    });

    test('a failed removal stops the enrollment', () async {
      when(mfa.factors).thenAnswer(
        (_) async => Success([
          MfaFactor(
            id: 'u',
            status: MfaFactorStatus.unverified,
            createdAt: _created,
          ),
        ]),
      );
      when(() => mfa.unenroll('u'))
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      expect((await repository.enroll()).failureOrNull, isA<NetworkFailure>());
    });

    test('the session the function answered is taken', () async {
      when(mfa.factors).thenAnswer((_) async => Success([factor]));
      when(() => service.verify(factorId: 'f1', code: '123456')).thenAnswer(
        (_) async => {
          'session': {'access_token': 'a'},
        },
      );
      when(() => service.adoptSession(any())).thenAnswer((_) async {});
      expect(await repository.verify('123456'), isA<Success<void>>());
      verify(() => service.adoptSession({'access_token': 'a'})).called(1);
    });

    test('an answer without a session is a failure', () async {
      when(mfa.factors).thenAnswer((_) async => Success([factor]));
      when(() => service.verify(factorId: 'f1', code: '123456'))
          .thenAnswer((_) async => <String, Object?>{});
      expect(
        (await repository.verify('123456')).failureOrNull,
        isA<UnexpectedFailure>(),
      );
    });

    test('a refusal that is not a conflict stays as it is', () {
      const failure = NetworkFailure();
      expect(SecondStepMapper.refusalOf(failure, {'code': 'x'}), failure);
      expect(
        SecondStepMapper.refusalOf(const ConflictFailure(code: 'a'), null),
        const ConflictFailure(code: 'a'),
      );
      expect(() => SecondStepMapper.codesOf([]), throwsFormatException);
      expect(() => SecondStepMapper.sessionOf(null), throwsFormatException);
    });

    test('the Supabase service refuses a session that is not one', () async {
      final service = SupabaseSecondStepService(
        SupabaseClient('https://example.supabase.co', 'sb_publishable_x'),
      );
      await expectLater(service.adoptSession('x'), throwsFormatException);
    });
  });

  group('PanelSessionRepository', () {
    late _MockAuth auth;
    late PanelSessionStorage storage;
    late MemoryBrowser browser;
    late PanelSessionRepository repository;
    var images = 0;
    var preferences = 0;
    var before = 0;

    setUp(() async {
      images = preferences = before = 0;
      auth = _MockAuth();
      browser = MemoryBrowser();
      storage = PanelSessionStorage(
        device: BrowserSessionStorage(MemoryTabStore()),
        tab: BrowserSessionStorage(MemoryTabStore()),
      );
      await storage.initialize();
      repository = PanelSessionRepository(
        auth: auth,
        storage: storage,
        drafts: DraftStore(browser),
        forgetImages: () => images++,
        forgetPreferences: () async => preferences++,
        beforeSignOut: () async => before++,
      );
      browser.tab['horelia.draft:/e/s1/registration'] = '{}';
    });

    test('picks the tab for the salon computer', () async {
      expect(repository.sharedDevice, isFalse);
      await repository.useSharedDevice(shared: true);
      expect(repository.sharedDevice, isTrue);
    });

    test('signs out everywhere and forgets this browser', () async {
      when(() => auth.signOut(everywhere: true))
          .thenAnswer((_) async => const Success(null));
      expect(await repository.signOutEverywhere(), isA<Success<void>>());
      expect(browser.tab, isEmpty);
      expect(images, 1);
      expect(before, 1);
    });

    test('nothing changes when the first step fails', () async {
      when(() => auth.signOut(everywhere: true))
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      when(auth.currentSession)
          .thenAnswer((_) async => const Success(AuthSession.signedIn));
      expect(
        (await repository.signOutEverywhere()).failureOrNull,
        isA<NetworkFailure>(),
      );
      expect(browser.tab, isNotEmpty);
      expect(images, 0);
    });

    test('signed out here but not elsewhere says so', () async {
      when(() => auth.signOut(everywhere: true))
          .thenAnswer((_) async => const Failure(ServerFailure()));
      when(auth.currentSession)
          .thenAnswer((_) async => const Success(AuthSession.none));
      expect(
        (await repository.signOutEverywhere()).failureOrNull,
        isA<ConflictFailure>().having(
          (f) => f.code,
          'code',
          PanelSessionRepository.signedOutHereOnly,
        ),
      );
      expect(browser.tab, isEmpty);
    });

    test('switching person leaves nothing of her', () async {
      when(auth.signOut).thenAnswer((_) async => const Success(null));
      await storage.useSharedDevice(shared: true);
      await storage.persistSession('{"access_token":"a"}');
      expect(await repository.switchPerson(), isA<Success<void>>());
      expect(await storage.hasAccessToken(), isFalse);
      expect(browser.tab, isEmpty);
      expect(images, 1);
      expect(preferences, 1);
      expect(before, 1);
    });
  });
}

class _Clock implements Clock {
  _Clock(this._now);

  final DateTime Function() _now;

  @override
  DateTime nowUtc() => _now();
}
