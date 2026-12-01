import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_confirmation_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_confirmation_view_model.dart';
import 'package:horelia_cliente/features/push/domain/repositories/notification_offer_repository.dart';
import 'package:horelia_cliente/features/push/domain/repositories/push_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

class _MockAccountRepository extends Mock implements AccountRepository;

class _MockPush extends Mock implements PushRepository;

class _MockOffers extends Mock implements NotificationOfferRepository;

const _wrongCode = ValidationFailure(
  field: 'code',
  reason: ValidationReason.invalidCode,
);

void main() {
  late _MockAccountRepository accounts;

  setUp(() {
    accounts = _MockAccountRepository();
    when(() => accounts.requestDeletionCode())
        .thenAnswer((_) async => const Success(null));
    when(() => accounts.deleteAccount(code: any(named: 'code')))
        .thenAnswer((_) async => const Success(AccountDeletion.deleted));
  });

  DeleteConfirmationViewModel build() => DeleteConfirmationViewModel(accounts);

  test('starts sending the code', () {
    final viewModel = build();
    addTearDown(viewModel.close);
    expect(viewModel.state, const DeleteConfirmationState.sending());
    expect(viewModel.resendAfter, const Duration(seconds: 60));
  });

  blocTest<DeleteConfirmationViewModel, DeleteConfirmationState>(
    'sends the code to the e-mail of the account as the sheet opens',
    build: build,
    act: (viewModel) => viewModel.start(),
    expect: () => const [
      DeleteConfirmationState.sending(),
      DeleteConfirmationState.typing(secondsToResend: 60),
    ],
    verify: (_) => verify(() => accounts.requestDeletionCode()).called(1),
  );

  blocTest<DeleteConfirmationViewModel, DeleteConfirmationState>(
    'says when the code could not be sent, with a new one at hand',
    setUp: () =>
        when(() => accounts.requestDeletionCode())
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    act: (viewModel) => viewModel.start(),
    expect: () => const [
      DeleteConfirmationState.sending(),
      DeleteConfirmationState.failure(
        failure: NetworkFailure(),
        secondsToResend: 0,
      ),
    ],
  );

  test('counts down to a new code, also while deleting', () {
    fakeAsync((async) {
      final completer = Completer<Result<AccountDeletion>>();
      when(() => accounts.deleteAccount(code: any(named: 'code')))
          .thenAnswer((_) => completer.future);
      final viewModel = DeleteConfirmationViewModel(
        accounts,
        resendAfter: const Duration(seconds: 3),
      );
      unawaited(viewModel.start());
      async.flushMicrotasks();
      expect(
        viewModel.state,
        const DeleteConfirmationState.typing(secondsToResend: 3),
      );

      async.elapse(const Duration(seconds: 1));
      expect(
        viewModel.state,
        const DeleteConfirmationState.typing(secondsToResend: 2),
      );

      unawaited(viewModel.confirm('123456'));
      async.elapse(const Duration(seconds: 1));
      expect(
        viewModel.state,
        const DeleteConfirmationState.deleting(secondsToResend: 1),
      );

      completer.complete(const Failure(ServerFailure()));
      async.elapse(const Duration(seconds: 5));
      expect(
        viewModel.state,
        const DeleteConfirmationState.deleteFailed(
          failure: ServerFailure(),
          secondsToResend: 0,
        ),
      );
      unawaited(viewModel.close());
    });
  });

  test('the countdown goes on under every message', () {
    fakeAsync((async) {
      final viewModel = DeleteConfirmationViewModel(
        accounts,
        resendAfter: const Duration(seconds: 9),
      );
      unawaited(viewModel.start());
      async.flushMicrotasks();

      for (final (state, next) in [
        (
          const DeleteConfirmationState.wrongCode(secondsToResend: 9),
          const DeleteConfirmationState.wrongCode(secondsToResend: 8),
        ),
        (
          const DeleteConfirmationState.failure(
            failure: NetworkFailure(),
            secondsToResend: 8,
          ),
          const DeleteConfirmationState.failure(
            failure: NetworkFailure(),
            secondsToResend: 7,
          ),
        ),
        (
          const DeleteConfirmationState.deleteFailed(
            failure: NetworkFailure(),
            secondsToResend: 7,
          ),
          const DeleteConfirmationState.deleteFailed(
            failure: NetworkFailure(),
            secondsToResend: 6,
          ),
        ),
      ]) {
        viewModel.emit(state);
        async.elapse(const Duration(seconds: 1));
        expect(viewModel.state, next);
      }

      // Done: nothing is left to count.
      viewModel.emit(
        const DeleteConfirmationState.codeExpired(secondsToResend: 6),
      );
      async.elapse(const Duration(seconds: 1));
      expect(
        viewModel.state,
        const DeleteConfirmationState.codeExpired(secondsToResend: 5),
      );
      viewModel.emit(const DeleteConfirmationState.refused());
      async.elapse(const Duration(seconds: 1));
      expect(viewModel.state, const DeleteConfirmationState.refused());
      viewModel.emit(
        const DeleteConfirmationState.done(AccountDeletion.deleted),
      );
      async.elapse(const Duration(seconds: 1));
      expect(
        viewModel.state,
        const DeleteConfirmationState.done(AccountDeletion.deleted),
      );
      unawaited(viewModel.close());
    });
  });

  group('Sim, excluir', () {
    blocTest<DeleteConfirmationViewModel, DeleteConfirmationState>(
      'deletes the account with the code',
      build: build,
      seed: () => const DeleteConfirmationState.typing(secondsToResend: 30),
      act: (viewModel) => viewModel.confirm('123456'),
      expect: () => const [
        DeleteConfirmationState.deleting(secondsToResend: 30),
        DeleteConfirmationState.done(AccountDeletion.deleted),
      ],
      verify: (_) =>
          verify(() => accounts.deleteAccount(code: '123456')).called(1),
    );

    blocTest<DeleteConfirmationViewModel, DeleteConfirmationState>(
      'the only owner of an open place: refused, the sheet closes',
      setUp: () => when(() => accounts.deleteAccount(code: any(named: 'code')))
          .thenAnswer(
            (_) async =>
                const Failure(ConflictFailure(code: ConflictCodes.soleOwner)),
          ),
      build: build,
      seed: () => const DeleteConfirmationState.typing(secondsToResend: 0),
      act: (viewModel) => viewModel.confirm('123456'),
      expect: () => const [
        DeleteConfirmationState.deleting(secondsToResend: 0),
        DeleteConfirmationState.refused(),
      ],
    );

    blocTest<DeleteConfirmationViewModel, DeleteConfirmationState>(
      'a code no longer recent says so, and a new one can be asked',
      setUp: () =>
          when(() => accounts.deleteAccount(code: any(named: 'code')))
              .thenAnswer(
                (_) async => const Failure(
                  ConflictFailure(code: ConflictCodes.reauthenticationRequired),
                ),
              ),
      build: build,
      seed: () => const DeleteConfirmationState.typing(secondsToResend: 0),
      act: (viewModel) async {
        await viewModel.confirm('123456');
        viewModel.edit();
      },
      expect: () => const [
        DeleteConfirmationState.deleting(secondsToResend: 0),
        DeleteConfirmationState.codeExpired(secondsToResend: 0),
        DeleteConfirmationState.typing(secondsToResend: 0),
      ],
    );

    blocTest<DeleteConfirmationViewModel, DeleteConfirmationState>(
      'after a refusal, nothing more is sent',
      build: build,
      seed: () => const DeleteConfirmationState.refused(),
      act: (viewModel) async {
        await viewModel.resend();
        await viewModel.confirm('123456');
      },
      expect: () => const <DeleteConfirmationState>[],
    );

    blocTest<DeleteConfirmationViewModel, DeleteConfirmationState>(
      'a wrong or expired code deletes nothing and says so',
      setUp: () =>
          when(() => accounts.deleteAccount(code: any(named: 'code')))
              .thenAnswer((_) async => const Failure(_wrongCode)),
      build: build,
      seed: () => const DeleteConfirmationState.typing(secondsToResend: 12),
      act: (viewModel) => viewModel.confirm('654321'),
      expect: () => const [
        DeleteConfirmationState.deleting(secondsToResend: 12),
        DeleteConfirmationState.wrongCode(secondsToResend: 12),
      ],
    );

    blocTest<DeleteConfirmationViewModel, DeleteConfirmationState>(
      'a failure deletes nothing and lets her try again',
      setUp: () =>
          when(() => accounts.deleteAccount(code: any(named: 'code')))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      seed: () => const DeleteConfirmationState.typing(secondsToResend: 0),
      act: (viewModel) async {
        await viewModel.confirm('123456');
        await viewModel.confirm('123456');
      },
      expect: () => const [
        DeleteConfirmationState.deleting(secondsToResend: 0),
        DeleteConfirmationState.deleteFailed(
          failure: NetworkFailure(),
          secondsToResend: 0,
        ),
        DeleteConfirmationState.deleting(secondsToResend: 0),
        DeleteConfirmationState.deleteFailed(
          failure: NetworkFailure(),
          secondsToResend: 0,
        ),
      ],
      verify: (_) =>
          verify(() => accounts.deleteAccount(code: '123456')).called(2),
    );

    blocTest<DeleteConfirmationViewModel, DeleteConfirmationState>(
      'waits for the six digits',
      build: build,
      seed: () => const DeleteConfirmationState.typing(secondsToResend: 0),
      act: (viewModel) => viewModel.confirm('12345'),
      expect: () => const <DeleteConfirmationState>[],
      verify: (_) =>
          verifyNever(() => accounts.deleteAccount(code: any(named: 'code'))),
    );

    blocTest<DeleteConfirmationViewModel, DeleteConfirmationState>(
      'waits for the code to be sent',
      build: build,
      act: (viewModel) => viewModel.confirm('123456'),
      expect: () => const <DeleteConfirmationState>[],
      verify: (_) =>
          verifyNever(() => accounts.deleteAccount(code: any(named: 'code'))),
    );

    test('a second tap while deleting does not delete twice', () async {
      final completer = Completer<Result<AccountDeletion>>();
      when(() => accounts.deleteAccount(code: any(named: 'code')))
          .thenAnswer((_) => completer.future);
      final viewModel = build()
        ..emit(const DeleteConfirmationState.typing(secondsToResend: 0));
      addTearDown(viewModel.close);

      final first = viewModel.confirm('123456');
      await viewModel.confirm('123456');
      completer.complete(const Success(AccountDeletion.deleted));
      await first;

      verify(() => accounts.deleteAccount(code: '123456')).called(1);
      expect(
        viewModel.state,
        const DeleteConfirmationState.done(AccountDeletion.deleted),
      );
    });

    test('an answer after the sheet closed does nothing', () async {
      final completer = Completer<Result<AccountDeletion>>();
      when(() => accounts.deleteAccount(code: any(named: 'code')))
          .thenAnswer((_) => completer.future);
      final viewModel = build()
        ..emit(const DeleteConfirmationState.typing(secondsToResend: 0));

      final deleting = viewModel.confirm('123456');
      await viewModel.close();
      completer.complete(const Success(AccountDeletion.deleted));

      await expectLater(deleting, completes);
    });
  });

  group('typing', () {
    for (final error in [
      const DeleteConfirmationState.wrongCode(secondsToResend: 20),
      const DeleteConfirmationState.failure(
        failure: NetworkFailure(),
        secondsToResend: 20,
      ),
      const DeleteConfirmationState.deleteFailed(
        failure: ServerFailure(),
        secondsToResend: 20,
      ),
    ]) {
      blocTest<DeleteConfirmationViewModel, DeleteConfirmationState>(
        'clears ${error.runtimeType} as she types again',
        build: build,
        seed: () => error,
        act: (viewModel) => viewModel.edit(),
        expect: () => const [
          DeleteConfirmationState.typing(secondsToResend: 20),
        ],
      );
    }

    for (final quiet in [
      const DeleteConfirmationState.sending(),
      const DeleteConfirmationState.typing(secondsToResend: 3),
      const DeleteConfirmationState.deleting(secondsToResend: 3),
    ]) {
      blocTest<DeleteConfirmationViewModel, DeleteConfirmationState>(
        'leaves ${quiet.runtimeType} as it is',
        build: build,
        seed: () => quiet,
        act: (viewModel) => viewModel.edit(),
        expect: () => const <DeleteConfirmationState>[],
      );
    }
  });

  group('Enviar um código novo', () {
    blocTest<DeleteConfirmationViewModel, DeleteConfirmationState>(
      'sends another code and starts the countdown again',
      build: build,
      seed: () => const DeleteConfirmationState.wrongCode(secondsToResend: 0),
      act: (viewModel) => viewModel.resend(),
      expect: () => const [
        DeleteConfirmationState.sending(),
        DeleteConfirmationState.typing(secondsToResend: 60),
      ],
      verify: (_) => verify(() => accounts.requestDeletionCode()).called(1),
    );

    for (final busy in [
      const DeleteConfirmationState.sending(),
      const DeleteConfirmationState.deleting(secondsToResend: 0),
      const DeleteConfirmationState.done(AccountDeletion.deleted),
    ]) {
      blocTest<DeleteConfirmationViewModel, DeleteConfirmationState>(
        'is not asked during ${busy.runtimeType}',
        build: build,
        seed: () => busy,
        act: (viewModel) => viewModel.resend(),
        expect: () => const <DeleteConfirmationState>[],
        verify: (_) => verifyNever(() => accounts.requestDeletionCode()),
      );
    }

    test('a code sent after the sheet closed does nothing', () async {
      final completer = Completer<Result<void>>();
      when(() => accounts.requestDeletionCode())
          .thenAnswer((_) => completer.future);
      final viewModel = build();

      final sending = viewModel.start();
      await viewModel.close();
      completer.complete(const Success(null));

      await expectLater(sending, completes);
    });
  });

  group('the notifications of this phone (spec 006)', () {
    late _MockPush push;
    late _MockOffers offers;
    late List<String> steps;

    setUp(() {
      push = _MockPush();
      offers = _MockOffers();
      steps = [];
      when(() => push.forgetDevice()).thenAnswer((_) async {
        steps.add('forget');
        return const Success('device-1');
      });
      when(() => push.releaseToken()).thenAnswer((_) async {
        steps.add('release');
        return const Success(null);
      });
      when(() => offers.forget()).thenAnswer((_) async {
        steps.add('offer');
        return const Success(null);
      });
    });

    DeleteConfirmationViewModel withPush() =>
        DeleteConfirmationViewModel(accounts, push: push, offers: offers);

    blocTest<DeleteConfirmationViewModel, DeleteConfirmationState>(
      'deleted: the device id, the tray, the code and the answer go',
      build: withPush,
      act: (viewModel) async {
        await viewModel.start();
        await viewModel.confirm('123456');
      },
      verify: (_) {
        expect(steps, ['offer', 'forget', 'release']);
        verifyNever(() => push.unregisterDevice(any()));
      },
    );

    blocTest<DeleteConfirmationViewModel, DeleteConfirmationState>(
      'not deleted: nothing of the phone changes',
      setUp: () =>
          when(() => accounts.deleteAccount(code: any(named: 'code')))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: withPush,
      act: (viewModel) async {
        await viewModel.start();
        await viewModel.confirm('123456');
      },
      verify: (_) => expect(steps, isEmpty),
    );
  });
}
