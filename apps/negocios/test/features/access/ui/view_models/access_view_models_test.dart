import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/access/ui/view_models/code_state.dart';
import 'package:horelia_negocios/features/access/ui/view_models/code_view_model.dart';
import 'package:horelia_negocios/features/access/ui/view_models/establishments_state.dart';
import 'package:horelia_negocios/features/access/ui/view_models/establishments_view_model.dart';
import 'package:horelia_negocios/features/access/ui/view_models/sign_in_state.dart';
import 'package:horelia_negocios/features/access/ui/view_models/sign_in_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';

class _MockEstablishments extends Mock implements EstablishmentsRepository;

final EmailAddress _email = EmailAddress.parse('marina@bela.com').valueOrNull!;

const MyEstablishment _bela = MyEstablishment(
  id: 'bela',
  name: 'Studio Bela Flor',
  status: EstablishmentStatus.approved,
  role: MembershipRole.owner,
);
const MyEstablishment _dalia = MyEstablishment(
  id: 'dalia',
  name: 'Espaço Dália',
  status: EstablishmentStatus.approved,
  role: MembershipRole.professional,
  staffMemberId: 's',
);
final PendingInvitation _invite = PendingInvitation(
  id: 'inv',
  establishmentName: 'Ateliê Íris',
  role: MembershipRole.professional,
  expiresAt: DateTime.utc(2026, 12),
);

void main() {
  setUpAll(() => registerFallbackValue(_email));

  group('SignInViewModel', () {
    late MockAuthRepository auth;
    setUp(() => auth = MockAuthRepository());

    blocTest<SignInViewModel, SignInState>(
      'an invalid e-mail stays in the field, with the error',
      build: () => SignInViewModel(auth),
      act: (vm) => vm.submit('marina@'),
      expect: () => const [SignInState.invalidEmail()],
      verify: (_) => verifyNever(() => auth.requestEmailCode(any())),
    );

    blocTest<SignInViewModel, SignInState>(
      'sends the code once, even with a double tap',
      setUp: () =>
          when(() => auth.requestEmailCode(any()))
              .thenAnswer((_) async => const Success(null)),
      build: () => SignInViewModel(auth),
      act: (vm) => Future.wait([
        vm.submit(' marina@bela.com '),
        vm.submit('marina@bela.com'),
      ]),
      expect: () => [const SignInState.sending(), SignInState.sent(_email)],
      verify: (_) => verify(() => auth.requestEmailCode(_email)).called(1),
    );

    blocTest<SignInViewModel, SignInState>(
      'a failure keeps the step, and editing clears it',
      setUp: () =>
          when(() => auth.requestEmailCode(any()))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: () => SignInViewModel(auth),
      act: (vm) async {
        await vm.submit('marina@bela.com');
        vm
          ..edit()
          ..edit();
      },
      expect: () => const [
        SignInState.sending(),
        SignInState.failure(NetworkFailure()),
        SignInState.initial(),
      ],
    );
  });

  group('CodeViewModel', () {
    late MockAuthRepository auth;
    setUp(() => auth = MockAuthRepository());

    CodeViewModel build() => CodeViewModel(
      auth,
      email: _email,
      resendAfter: const Duration(seconds: 2),
    );

    blocTest<CodeViewModel, CodeState>(
      'counts down to the new code',
      build: build,
      act: (vm) async {
        vm.start();
        await Future<void>.delayed(const Duration(milliseconds: 2100));
      },
      expect: () => const [
        CodeState.initial(secondsToResend: 1),
        CodeState.initial(secondsToResend: 0),
      ],
    );

    blocTest<CodeViewModel, CodeState>(
      'ignores anything but six digits, checks once and succeeds',
      setUp: () =>
          when(() => auth.verifyEmailCode(any(), any()))
              .thenAnswer((_) async => const Success(SignInOutcome.signedIn)),
      build: build,
      act: (vm) async {
        await vm.verify('12');
        await Future.wait([vm.verify('123456'), vm.verify('123456')]);
        await vm.verify('123456');
      },
      expect: () => const [
        CodeState.loading(secondsToResend: 2),
        CodeState.success(secondsToResend: 2),
      ],
      verify: (_) =>
          verify(() => auth.verifyEmailCode(_email, '123456')).called(1),
    );

    blocTest<CodeViewModel, CodeState>(
      'a wrong code says so, and typing again clears it',
      setUp: () => when(() => auth.verifyEmailCode(any(), any())).thenAnswer(
        (_) async => const Failure(
          ValidationFailure(
            field: 'code',
            reason: ValidationReason.invalidFormat,
          ),
        ),
      ),
      build: build,
      act: (vm) async {
        await vm.verify('000000');
        vm.edit();
      },
      expect: () => const [
        CodeState.loading(secondsToResend: 2),
        CodeState.wrongCode(secondsToResend: 2),
        CodeState.initial(secondsToResend: 2),
      ],
    );

    blocTest<CodeViewModel, CodeState>(
      'another failure keeps the countdown',
      setUp: () =>
          when(() => auth.verifyEmailCode(any(), any()))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (vm) => vm.verify('000000'),
      expect: () => const [
        CodeState.loading(secondsToResend: 2),
        CodeState.failure(failure: NetworkFailure(), secondsToResend: 2),
      ],
    );

    blocTest<CodeViewModel, CodeState>(
      'a new code only after the wait, and a failure to send it shows',
      setUp: () {
        var calls = 0;
        when(() => auth.requestEmailCode(any())).thenAnswer(
          (_) async => calls++ == 0
              ? const Success(null)
              : const Failure(NetworkFailure()),
        );
      },
      build: () =>
          CodeViewModel(auth, email: _email, resendAfter: Duration.zero),
      act: (vm) async {
        await vm.resend();
        vm.emit(const CodeState.initial(secondsToResend: 0));
        await vm.resend();
      },
      verify: (vm) {
        verify(() => auth.requestEmailCode(_email)).called(2);
        expect(vm.state, isA<CodeFailure>());
      },
    );
  });

  group('EstablishmentsViewModel', () {
    late _MockEstablishments repository;
    setUp(() => repository = _MockEstablishments());

    blocTest<EstablishmentsViewModel, EstablishmentsState>(
      'no salon and no invitation is the empty state',
      setUp: () =>
          when(repository.list)
              .thenAnswer((_) async => const Success(MyEstablishments())),
      build: () => EstablishmentsViewModel(repository),
      act: (vm) => vm.load(),
      expect: () => const [
        EstablishmentsState.loading(),
        EstablishmentsState.empty(),
      ],
    );

    blocTest<EstablishmentsViewModel, EstablishmentsState>(
      'a single salon goes straight to its agenda, unless asked for the list',
      setUp: () => when(repository.list).thenAnswer(
        (_) async => const Success(MyEstablishments(establishments: [_bela])),
      ),
      build: () => EstablishmentsViewModel(repository),
      act: (vm) async {
        await vm.load();
        await vm.load(autoOpen: false);
      },
      expect: () => const [
        EstablishmentsState.loading(),
        EstablishmentsState.single('bela'),
        EstablishmentsState.loading(),
        EstablishmentsState.success(
          data: MyEstablishments(establishments: [_bela]),
        ),
      ],
    );

    blocTest<EstablishmentsViewModel, EstablishmentsState>(
      'a failure shows with the retry',
      setUp: () =>
          when(repository.list)
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: () => EstablishmentsViewModel(repository),
      act: (vm) => vm.load(),
      expect: () => const [
        EstablishmentsState.loading(),
        EstablishmentsState.failure(NetworkFailure()),
      ],
    );

    final both = MyEstablishments(
      establishments: const [_bela, _dalia],
      invitations: [_invite],
    );
    const joinedIris = MyEstablishments(
      establishments: [
        _bela,
        _dalia,
        MyEstablishment(
          id: 'iris',
          name: 'Ateliê Íris',
          status: EstablishmentStatus.approved,
          role: MembershipRole.professional,
        ),
      ],
    );

    blocTest<EstablishmentsViewModel, EstablishmentsState>(
      'accepting locks the list, then opens the salon joined',
      setUp: () {
        when(repository.list)
            .thenAnswer((_) async => const Success(joinedIris));
        // accept_invitation answers the membership, never the salon.
        when(() => repository.acceptInvitation('inv'))
            .thenAnswer((_) async => const Success('membership-1'));
      },
      build: () => EstablishmentsViewModel(repository),
      seed: () => EstablishmentsState.success(data: both),
      act: (vm) async {
        await Future.wait([vm.accept('inv'), vm.accept('inv')]);
        vm
          ..joinedOpened()
          ..joinedOpened();
      },
      expect: () => [
        EstablishmentsState.success(data: both, accepting: 'inv'),
        const EstablishmentsState.success(data: joinedIris, joined: 'iris'),
        const EstablishmentsState.success(data: joinedIris),
      ],
      verify: (_) => verify(() => repository.acceptInvitation('inv')).called(1),
    );

    blocTest<EstablishmentsViewModel, EstablishmentsState>(
      'the salon joined not told apart: the list read again stays',
      setUp: () {
        when(repository.list).thenAnswer((_) async => Success(both));
        when(() => repository.acceptInvitation('inv'))
            .thenAnswer((_) async => const Success('membership-1'));
      },
      build: () => EstablishmentsViewModel(repository),
      seed: () => EstablishmentsState.success(data: both),
      act: (vm) => vm.accept('inv'),
      expect: () => [
        EstablishmentsState.success(data: both, accepting: 'inv'),
        EstablishmentsState.success(data: both),
      ],
    );

    blocTest<EstablishmentsViewModel, EstablishmentsState>(
      'a failure to accept keeps the list with the reason',
      setUp: () =>
          when(() => repository.acceptInvitation('inv'))
              .thenAnswer((_) async => const Failure(NotFoundFailure())),
      build: () => EstablishmentsViewModel(repository),
      seed: () => EstablishmentsState.success(data: both),
      act: (vm) => vm.accept('inv'),
      expect: () => [
        EstablishmentsState.success(data: both, accepting: 'inv'),
        EstablishmentsState.success(
          data: both,
          acceptFailure: const NotFoundFailure(),
        ),
      ],
    );

    // An expired invitation stays in the list with why; a new tap asks the
    // server again, which decides (T149, rule 17).
    blocTest<EstablishmentsViewModel, EstablishmentsState>(
      'an expired invitation keeps the list with why, and asks again on a '
      'new tap',
      setUp: () => when(() => repository.acceptInvitation('inv')).thenAnswer(
        (_) async => const Failure(
          ConflictFailure(code: NegociosConflictCodes.invitationExpired),
        ),
      ),
      build: () => EstablishmentsViewModel(repository),
      seed: () => EstablishmentsState.success(data: both),
      act: (vm) async {
        await vm.accept('inv');
        await vm.accept('inv');
      },
      expect: () => [
        EstablishmentsState.success(data: both, accepting: 'inv'),
        EstablishmentsState.success(
          data: both,
          acceptFailure: const ConflictFailure(
            code: NegociosConflictCodes.invitationExpired,
          ),
        ),
        EstablishmentsState.success(data: both, accepting: 'inv'),
        EstablishmentsState.success(
          data: both,
          acceptFailure: const ConflictFailure(
            code: NegociosConflictCodes.invitationExpired,
          ),
        ),
      ],
      verify: (_) {
        verify(() => repository.acceptInvitation('inv')).called(2);
        verifyNever(() => repository.list());
      },
    );

    blocTest<EstablishmentsViewModel, EstablishmentsState>(
      'accepting outside the list does nothing',
      build: () => EstablishmentsViewModel(repository),
      act: (vm) => vm.accept('inv'),
      expect: () => const <EstablishmentsState>[],
    );
  });
}
