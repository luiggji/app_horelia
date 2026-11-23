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

  /// Deletes the account: the personal data is erased and the records the
  /// law asks for are kept without it (`CLAUDE.md`, section 13).
  Future<Result<AccountDeletion>> deleteAccount();
}
