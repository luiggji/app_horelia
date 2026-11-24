import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/auth/data/repositories/supabase_profile_repository.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../helpers/fake_account_services.dart';
import '../../../../helpers/fake_supabase.dart';

T _valueOf<T>(Result<T> result) => (result as Success<T>).value;

void main() {
  late FakeAccountServices services;
  late SupabaseProfileRepository repository;
  final profile = ClientProfile(
    name: _valueOf(PersonName.parse('Ana Souza')),
    phone: _valueOf(BrazilianMobilePhone.parse('43 99999-8888')),
  );

  setUp(() async {
    services = await FakeAccountServices.create();
    repository = SupabaseProfileRepository(
      auth: services.auth,
      session: services.session,
      profiles: services.profiles,
    );
  });

  tearDown(() => services.dispose());

  group('getProfile', () {
    test('a guest has no profile to read', () async {
      expect(
        await repository.getProfile(),
        const Failure<ClientProfileDraft>(UnauthenticatedFailure()),
      );
    });

    test('the saved name and mobile, the mobile formatted', () async {
      services
        ..signIn()
        ..profileRow(completeRow);

      expect(
        await repository.getProfile(),
        const Success(
          ClientProfileDraft(name: 'Ana Souza', phone: '(43) 99999-8888'),
        ),
      );
    });

    test('keeps a name that does not pass the rule', () async {
      services
        ..signIn()
        ..profileRow({'full_name': 'Ana', 'phone_e164': null});

      expect(
        await repository.getProfile(),
        const Success(ClientProfileDraft(name: 'Ana')),
      );
    });

    test('takes the name Google sent when the profile has none', () async {
      services
        ..signIn(userJson(metadata: {'full_name': ' Ana Souza '}))
        ..profileRow({'full_name': null, 'phone_e164': null});

      expect(_valueOf(await repository.getProfile()).name, 'Ana Souza');
    });

    test('a failure comes as it is', () async {
      services.signIn();
      when(() => services.profiles.readOwn(any()))
          .thenThrow(AuthRetryableFetchException(message: 'offline'));

      final result = await repository.getProfile();

      expect((result as Failure).failure, isA<NetworkFailure>());
    });
  });

  group('saveProfile', () {
    test('writes, marks the sign-up done and signs in', () async {
      services.signIn();
      when(
        () => services.profiles.updateOwn(
          fakeAccountId,
          fullName: 'Ana Souza',
          phoneE164: '+5543999998888',
        ),
      ).thenAnswer((_) async => completeRow);

      expect(_valueOf(await repository.saveProfile(profile)), same(profile));

      expect(await services.device.hasCompletedProfile(fakeAccountId), isTrue);
      expect(services.session.session, AuthSession.signedIn);
      expect(services.session.profile, same(profile));
    });

    test('a refused name or mobile is an error in its field', () async {
      services.signIn();
      for (final (code, field) in [
        ('invalid_name', PersonName.field),
        ('invalid_phone', BrazilianMobilePhone.field),
      ]) {
        when(
          () => services.profiles.updateOwn(
            any(),
            fullName: any(named: 'fullName'),
            phoneE164: any(named: 'phoneE164'),
          ),
        ).thenThrow(PostgrestException(message: code, code: 'P0001'));

        final result = await repository.saveProfile(profile);

        expect(
          (result as Failure).failure,
          isA<ValidationFailure>().having((f) => f.field, 'field', field),
        );
      }
      expect(services.session.session, isNot(AuthSession.signedIn));
    });

    test('no connection saves nothing and keeps the session', () async {
      services.signIn();
      when(
        () => services.profiles.updateOwn(
          any(),
          fullName: any(named: 'fullName'),
          phoneE164: any(named: 'phoneE164'),
        ),
      ).thenThrow(AuthRetryableFetchException(message: 'offline'));

      final result = await repository.saveProfile(profile);

      expect((result as Failure).failure, isA<NetworkFailure>());
      expect(services.current, isNotNull);
      expect(await services.device.hasCompletedProfile(fakeAccountId), isFalse);
    });

    test('a deleted account ends the session', () async {
      services.signIn();
      when(
        () => services.profiles.updateOwn(
          any(),
          fullName: any(named: 'fullName'),
          phoneE164: any(named: 'phoneE164'),
        ),
      ).thenThrow(
        const PostgrestException(message: 'account_deleted', code: 'P0001'),
      );

      await repository.saveProfile(profile);

      expect(services.current, isNull);
      expect(services.device.isGuest, isTrue);
    });

    test('a guest cannot save', () async {
      expect(
        await repository.saveProfile(profile),
        const Failure<ClientProfile>(UnauthenticatedFailure()),
      );
    });
  });
}
