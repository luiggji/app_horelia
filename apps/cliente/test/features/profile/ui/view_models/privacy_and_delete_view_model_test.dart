import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_account_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_account_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/privacy_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/privacy_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_f_fixtures.dart';

class _MockNotificationsRepository extends Mock
    implements NotificationsRepository;

class _MockAccountRepository extends Mock implements AccountRepository;

void main() {
  group('PrivacyViewModel', () {
    late _MockNotificationsRepository notifications;
    late _MockAccountRepository accounts;

    setUp(() {
      notifications = _MockNotificationsRepository();
      accounts = _MockAccountRepository();
      when(() => accounts.requestDataCopy()).thenAnswer(
        (_) async =>
            Success(DataCopyRequest(requestedAt: DateTime.utc(2026, 11, 24))),
      );
      when(() => notifications.preferences()).thenAnswer(
        (_) async => const Success(NotificationPreferences(marketing: true)),
      );
    });

    PrivacyViewModel build() => PrivacyViewModel(notifications, accounts);

    group('copy of the data (FR-037)', () {
      blocTest<PrivacyViewModel, PrivacyState>(
        'asks once and says it was received, until shown',
        build: build,
        seed: () => const PrivacyState.success(marketingEnabled: true),
        act: (viewModel) async {
          await viewModel.requestDataCopy();
          viewModel
            ..copyAnswerShown()
            ..copyAnswerShown();
        },
        expect: () => const [
          PrivacyState.success(
            marketingEnabled: true,
            copy: DataCopyStatus.requesting,
          ),
          PrivacyState.success(
            marketingEnabled: true,
            copy: DataCopyStatus.requested,
          ),
          PrivacyState.success(marketingEnabled: true),
        ],
        verify: (_) => verify(() => accounts.requestDataCopy()).called(1),
      );

      blocTest<PrivacyViewModel, PrivacyState>(
        'a failure says so, and the row asks again',
        setUp: () =>
            when(() => accounts.requestDataCopy())
                .thenAnswer((_) async => const Failure(NetworkFailure())),
        build: build,
        seed: () => const PrivacyState.success(marketingEnabled: false),
        act: (viewModel) => viewModel.requestDataCopy(),
        expect: () => const [
          PrivacyState.success(
            marketingEnabled: false,
            copy: DataCopyStatus.requesting,
          ),
          PrivacyState.success(
            marketingEnabled: false,
            copy: DataCopyStatus.failed,
          ),
        ],
      );

      test('a second tap while asking asks once', () async {
        final answer = Completer<Result<DataCopyRequest>>();
        when(() => accounts.requestDataCopy()).thenAnswer((_) => answer.future);
        final viewModel = build();
        addTearDown(viewModel.close);

        final first = viewModel.requestDataCopy();
        await viewModel.requestDataCopy();
        answer.complete(
          Success(DataCopyRequest(requestedAt: DateTime.utc(2026, 11, 24))),
        );
        await first;

        verify(() => accounts.requestDataCopy()).called(1);
        expect(viewModel.state.copy, DataCopyStatus.requested);
      });
    });

    test('starts before the first load', () {
      final viewModel = build();
      addTearDown(viewModel.close);
      expect(viewModel.state, const PrivacyState.initial());
    });

    blocTest<PrivacyViewModel, PrivacyState>(
      'reads whether news and offers are on',
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const [
        PrivacyState.loading(),
        PrivacyState.success(marketingEnabled: true),
      ],
    );

    blocTest<PrivacyViewModel, PrivacyState>(
      'reads it again quietly once it is on screen',
      build: build,
      seed: () => const PrivacyState.success(marketingEnabled: false),
      act: (viewModel) => viewModel.load(),
      expect: () => const [PrivacyState.success(marketingEnabled: true)],
    );

    test('a load asked for after the screen closed does nothing', () async {
      final viewModel = build();
      await viewModel.close();

      // She came back from another screen after this one was gone.
      await expectLater(viewModel.load(), completes);
      verifyNever(() => notifications.preferences());
    });

    blocTest<PrivacyViewModel, PrivacyState>(
      'shows the failure',
      setUp: () =>
          when(() => notifications.preferences())
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const [
        PrivacyState.loading(),
        PrivacyState.failure(NetworkFailure()),
      ],
    );
  });

  group('DeleteAccountViewModel', () {
    late _MockAccountRepository accounts;

    setUp(() {
      accounts = _MockAccountRepository();
      when(() => accounts.deletionSummary())
          .thenAnswer((_) async => const Success(marinaDeletion));
    });

    DeleteAccountViewModel build() => DeleteAccountViewModel(accounts);

    test('starts before the first load', () {
      final viewModel = build();
      addTearDown(viewModel.close);
      expect(viewModel.state, const DeleteAccountState.initial());
    });

    blocTest<DeleteAccountViewModel, DeleteAccountState>(
      'reads what the deletion undoes',
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const [
        DeleteAccountState.loading(),
        DeleteAccountState.ready(marinaDeletion),
      ],
    );

    blocTest<DeleteAccountViewModel, DeleteAccountState>(
      'shows the failure',
      setUp: () =>
          when(() => accounts.deletionSummary())
              .thenAnswer((_) async => const Failure(ServerFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const [
        DeleteAccountState.loading(),
        DeleteAccountState.failure(ServerFailure()),
      ],
    );

    blocTest<DeleteAccountViewModel, DeleteAccountState>(
      'the account deleted in the final sheet leaves the screen',
      build: build,
      seed: () => const DeleteAccountState.ready(marinaDeletion),
      act: (viewModel) => viewModel.finish(AccountDeletion.deleted),
      expect: () => const [DeleteAccountState.deleted()],
    );

    blocTest<DeleteAccountViewModel, DeleteAccountState>(
      'the only owner of an open place sees the refusal, with no code',
      setUp: () => when(() => accounts.deletionSummary()).thenAnswer(
        (_) async => Success(
          marinaDeletion.copyWith(blockingEstablishments: ['Studio Bela']),
        ),
      ),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const DeleteAccountState.loading(),
        DeleteAccountState.blocked(
          marinaDeletion.copyWith(blockingEstablishments: ['Studio Bela']),
        ),
      ],
      verify: (_) => verifyNever(() => accounts.requestDeletionCode()),
    );

    blocTest<DeleteAccountViewModel, DeleteAccountState>(
      'a refusal from the sheet reads the summary again',
      setUp: () => when(() => accounts.deletionSummary()).thenAnswer(
        (_) async => Success(
          marinaDeletion.copyWith(blockingEstablishments: ['Studio Bela']),
        ),
      ),
      build: build,
      seed: () => const DeleteAccountState.ready(marinaDeletion),
      act: (viewModel) => viewModel.refused(),
      expect: () => [
        const DeleteAccountState.loading(),
        DeleteAccountState.blocked(
          marinaDeletion.copyWith(blockingEstablishments: ['Studio Bela']),
        ),
      ],
    );

    blocTest<DeleteAccountViewModel, DeleteAccountState>(
      'drafts to close still let her go on',
      setUp: () => when(() => accounts.deletionSummary()).thenAnswer(
        (_) async =>
            Success(marinaDeletion.copyWith(draftsToClose: ['Rascunho'])),
      ),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const DeleteAccountState.loading(),
        DeleteAccountState.ready(
          marinaDeletion.copyWith(draftsToClose: ['Rascunho']),
        ),
      ],
    );

    blocTest<DeleteAccountViewModel, DeleteAccountState>(
      'ignores an answer before what happens is on screen',
      build: build,
      act: (viewModel) => viewModel.finish(AccountDeletion.deleted),
      expect: () => const <DeleteAccountState>[],
    );

    test('ignores an answer after the screen closed', () async {
      final viewModel = build()
        ..emit(const DeleteAccountState.ready(marinaDeletion));
      await viewModel.close();

      expect(() => viewModel.finish(AccountDeletion.deleted), returnsNormally);
    });
  });
}
