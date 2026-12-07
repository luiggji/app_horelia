import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/security/domain/entities/second_step.dart';

/// The second step of the salon panel (spec 010, contracts/app.md): the
/// authenticator app of the Auth and the function `second-step`, which
/// counts the attempts and locks after five (FR-025). Whether her role
/// needs it is the database's call (`get_my_access`).
///
/// A wrong code fails with `ConflictFailure(second_step_invalid)`; a lock
/// with `ConflictFailure(second_step_locked)`, its `detail` the end of the
/// lock in UTC (ISO 8601).
abstract interface class SecondFactorRepository {
  /// Whether the account has an authenticator app confirmed.
  Future<Result<SecondStepStatus>> status();

  /// Starts a new authenticator app (an unfinished one goes first): the QR
  /// and the key.
  Future<Result<MfaEnrollment>> enroll();

  /// Confirms [enrollment] with the first code: the session of this tab
  /// goes to the second level.
  Future<Result<void>> confirm(MfaEnrollment enrollment, String code);

  /// Answers the second step of this browser with the code of the app.
  Future<Result<void>> verify(String code);

  /// Enters with a recovery code: it is spent and the authenticator app is
  /// removed, so dona and gerência create it again.
  Future<Result<void>> recover(String code);

  /// 10 new recovery codes, the old ones gone (needs the second level).
  Future<Result<RecoveryCodes>> createRecoveryCodes();
}
