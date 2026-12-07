import 'package:horelia_catalog_import/src/remote/gateway.dart';

/// The refusal of `second-step` when the code does not match (spec 010,
/// contracts/rpc.md, "Function second-step").
const String secondStepInvalid = 'second_step_invalid';

/// The refusal of `second-step` after 5 wrong codes in a row; the detail
/// of the [RemoteError] is the end of the lock (UTC ISO).
const String secondStepLocked = 'second_step_locked';

/// A factor of the authenticator app (TOTP) of the account.
class TotpFactor {
  /// The factor [id], [verified] when its first code was confirmed.
  const TotpFactor(this.id, {required this.verified});

  /// The id of the factor in Auth.
  final String id;

  /// Whether the factor was confirmed (an unconfirmed one is a leftover of
  /// an enrollment that stopped halfway).
  final bool verified;
}

/// A factor just created, still to be confirmed with a code of the app.
class TotpEnrollment {
  /// The factor [id], its [secret] and the `otpauth://` [uri].
  const TotpEnrollment(this.id, {required this.secret, required this.uri});

  /// The id of the factor in Auth.
  final String id;

  /// The key typed in the authenticator app when the QR cannot be read.
  final String secret;

  /// The `otpauth://` address with the key (ADR-0038).
  final String uri;
}

/// What the sign-in of the admin needs of Auth (ADR-0011, ADR-0038,
/// ADR-0039): the code by e-mail with the Turnstile token, and the second
/// step through the `second-step` function. Never a secret key.
abstract interface class AdminAuth {
  /// Sends the 6-digit code to [email] (no account is created), with the
  /// Turnstile [captchaToken] when the project asks for one.
  Future<void> sendCode(String email, {String? captchaToken});

  /// Signs in with the [code] sent to [email] (`aal1`).
  Future<void> verifyCode(String email, String code);

  /// The authenticator-app factors of the account, confirmed or not.
  Future<List<TotpFactor>> totpFactors();

  /// Creates a factor of the authenticator app, still unconfirmed.
  Future<TotpEnrollment> enrollTotp();

  /// Removes the factor [id] (only unconfirmed ones, at `aal1`).
  Future<void> removeFactor(String id);

  /// `second-step /verify`: the [code] of the app for the factor
  /// [factorId]; the session becomes `aal2`. Refuses with
  /// [secondStepInvalid] or [secondStepLocked].
  Future<void> verifySecondStep(String factorId, String code);

  /// `second-step /recover`: spends a recovery [code]; the factors of the
  /// account leave Auth. Refuses like [verifySecondStep].
  Future<void> recover(String code);
}

/// A session of the admin: the reads and functions of [CatalogGateway] and
/// the sign-in of [AdminAuth].
abstract interface class AdminSession implements CatalogGateway, AdminAuth;
