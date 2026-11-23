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

    setUp(() {
      notifications = _MockNotificationsRepository();
      when(() => notifications.preferences()).thenAnswer(
        (_) async => const Success(NotificationPreferences(marketing: true)),
      );
    });

    PrivacyViewModel build() => PrivacyViewModel(notifications);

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
      'says that nothing was deleted in the demonstration',
      build: build,
      seed: () => const DeleteAccountState.ready(marinaDeletion),
      act: (viewModel) => viewModel.finish(AccountDeletion.simulated),
      expect: () => const [
        DeleteAccountState.ready(marinaDeletion, simulated: true),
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
