import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';

part 'account.freezed.dart';

/// The account as the profile screens show it (CLI-60, CLI-61): who she is,
/// how the place reaches her and how she signs in.
@freezed
abstract class Account with _$Account {
  const factory Account({
    /// Full name.
    required PersonName name,

    /// Mobile number with WhatsApp.
    required BrazilianMobilePhone phone,

    /// The e-mail of the account. It is not changed in the app.
    required String email,

    /// Where her photo is: an asset path or a URL. Null without one.
    String? photoRef,

    /// The ways of signing in linked to the account.
    @Default(<SignInMethod>{}) Set<SignInMethod> signInMethods,
  }) = _Account;
}

/// What deleting the account undoes, said before the confirmation (CLI-64).
@freezed
abstract class AccountDeletionSummary with _$AccountDeletionSummary {
  const factory AccountDeletionSummary({
    /// Her first name, for the goodbye.
    required String firstName,

    /// The appointments still ahead, which are cancelled with the account.
    required int upcomingAppointments,

    /// The e-mail of the account, where the code that confirms the deletion
    /// goes (FR-028).
    required String email,

    /// The establishments where she is the only active owner and that are
    /// in review, approved or suspended: while there is one, the account
    /// cannot be deleted, and no code is sent (spec 003, research R3).
    @Default(<String>[]) List<String> blockingEstablishments,

    /// The drafts of establishments where she is the only owner, closed with
    /// the account (P1).
    @Default(<String>[]) List<String> draftsToClose,

    /// How many of her devices get notifications today: they stop on all of
    /// them with the account (spec 006, FR-040).
    @Default(0) int pushDevices,

    /// Her reviews on the air: they stay, without her name (spec 007,
    /// rule 12).
    @Default(0) int liveReviews,

    /// The photos of those reviews: they are deleted.
    @Default(0) int reviewPhotos,
  }) = _AccountDeletionSummary;
}

/// A request for a copy of her data (spec 003, FR-037): the copy reaches
/// the e-mail of the account in up to 15 days.
@freezed
abstract class DataCopyRequest with _$DataCopyRequest {
  const factory DataCopyRequest({
    /// When it was asked, in UTC.
    required DateTime requestedAt,

    /// A request was already open: this is the same one.
    @Default(false) bool alreadyRequested,
  }) = _DataCopyRequest;
}

/// How a request to delete the account ended (spec 003): the account is
/// gone and the app goes back to Entrar. Any other end is a failure.
enum AccountDeletion {
  /// The account is gone.
  deleted,
}
