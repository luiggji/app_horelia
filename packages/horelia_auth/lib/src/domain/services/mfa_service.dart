import 'package:horelia_auth/src/domain/entities/mfa_factor.dart';
import 'package:horelia_core/horelia_core.dart';

/// The authenticator app (TOTP) of the account, the second step of the
/// salon panel (spec 010, contracts/app.md, ADR-0038), behind an interface
/// so both apps and their tests share it. Never throws: every call answers
/// a `Result`. It only talks to the Auth; whether the second step is needed
/// is the database's call (`get_my_access`).
abstract interface class MfaService {
  /// Creates a new authenticator app factor, still unconfirmed, with its QR
  /// and the key to type. [friendlyName] names it in the factor list.
  Future<Result<MfaEnrollment>> enroll({String? friendlyName});

  /// Opens a challenge of [factorId], to be answered with [verify].
  Future<Result<MfaChallenge>> challenge(String factorId);

  /// Answers [challengeId] of [factorId] with the six digits of the app. A
  /// wrong code fails with
  /// `ValidationFailure(field: 'code', reason: invalidCode)`, and the fifth
  /// in a row with `ConflictFailure(code: second_step_locked)` for 15
  /// minutes (FR-025). With the right one, the session of this device goes
  /// to the second level (`aal2`) and a new enrollment becomes the factor of
  /// the account.
  Future<Result<void>> verify({
    required String factorId,
    required String challengeId,
    required String code,
  });

  /// The authenticator app factors of the account, confirmed or not.
  Future<Result<List<MfaFactor>>> factors();

  /// Removes [factorId], such as an unfinished enrollment. A confirmed one
  /// can only go from a session already at the second level.
  Future<Result<void>> unenroll(String factorId);
}
