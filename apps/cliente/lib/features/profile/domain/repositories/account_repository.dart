import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_core/horelia_core.dart';

/// The account of who is signed in, for the profile screens (spec 002,
/// contracts/repositories.md). A guest gets `UnauthenticatedFailure`. The
/// real version comes with the account spec (EP-01).
abstract interface class AccountRepository {
  /// The account.
  Future<Result<Account>> getAccount();

  /// Saves the name and the mobile number and answers the account as saved.
  Future<Result<Account>> updateAccount({
    required PersonName name,
    required BrazilianMobilePhone phone,
  });

  /// What deleting the account undoes, to say it before the confirmation.
  Future<Result<AccountDeletionSummary>> deletionSummary();

  /// Sends a six-digit code to the e-mail of the account, which confirms the
  /// deletion also for who signs in with Google or Apple (FR-028). A new code
  /// replaces the one before.
  Future<Result<void>> requestDeletionCode();

  /// Checks [code] and deletes the account: the personal data is erased and
  /// the records the law asks for are kept without it (`CLAUDE.md`, section
  /// 13). A wrong or expired code fails with
  /// `ValidationFailure(field: 'code', reason: invalidCode)`, and then, as on
  /// any failure, nothing is deleted.
  Future<Result<AccountDeletion>> deleteAccount({required String code});

  /// Asks for a copy of her data, sent to the e-mail of the account in up
  /// to 15 days. Asking again while one is open answers the same request
  /// (FR-037).
  Future<Result<DataCopyRequest>> requestDataCopy();
}
