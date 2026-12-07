import 'package:freezed_annotation/freezed_annotation.dart';

/// Whether an authenticator app factor was confirmed with a first code.
enum MfaFactorStatus {
  /// Created, waiting for the first code (an unfinished enrollment).
  unverified,

  /// Confirmed: it is the second step of the account (ADR-0038).
  verified,
}

/// An authenticator app (TOTP) linked to the account, the second step of
/// the salon panel (spec 010, ADR-0038). Only the authenticator app: no SMS
/// and no other factor kind in the beta.
@immutable
final class MfaFactor {
  /// Creates a factor.
  const MfaFactor({
    required this.id,
    required this.status,
    required this.createdAt,
    this.friendlyName,
  });

  /// The id the Auth gave it; never logged.
  final String id;

  /// Whether the first code confirmed it.
  final MfaFactorStatus status;

  /// When it was created, in UTC.
  final DateTime createdAt;

  /// The name shown in the authenticator app list, if any.
  final String? friendlyName;

  /// Confirmed and in use.
  bool get isVerified => status == MfaFactorStatus.verified;

  @override
  bool operator ==(Object other) =>
      other is MfaFactor &&
      other.id == id &&
      other.status == status &&
      other.createdAt == createdAt &&
      other.friendlyName == friendlyName;

  @override
  int get hashCode => Object.hash(id, status, createdAt, friendlyName);

  /// Never prints the id.
  @override
  String toString() => 'MfaFactor(${status.name})';
}

/// A new authenticator app factor, waiting for its first code: the QR and
/// the key to type (NGW-31).
@immutable
final class MfaEnrollment {
  /// Creates an enrollment.
  const MfaEnrollment({
    required this.factorId,
    required this.qrCode,
    required this.secret,
    required this.uri,
  });

  /// The id of the new factor, to confirm it; never logged.
  final String factorId;

  /// The QR as a `data:image/svg+xml` address, ready for an image.
  final String qrCode;

  /// The key to type in the authenticator app (base32).
  final String secret;

  /// The `otpauth://` address the QR holds.
  final String uri;

  @override
  bool operator ==(Object other) =>
      other is MfaEnrollment &&
      other.factorId == factorId &&
      other.qrCode == qrCode &&
      other.secret == secret &&
      other.uri == uri;

  @override
  int get hashCode => Object.hash(factorId, qrCode, secret, uri);

  /// Never prints the key nor the QR.
  @override
  String toString() => 'MfaEnrollment(***)';
}

/// A challenge of a factor, answered with the code of the app.
@immutable
final class MfaChallenge {
  /// Creates a challenge.
  const MfaChallenge({required this.id, required this.expiresAt});

  /// The id to send with the code; never logged.
  final String id;

  /// Until when the challenge takes a code, in UTC.
  final DateTime expiresAt;

  @override
  bool operator ==(Object other) =>
      other is MfaChallenge && other.id == id && other.expiresAt == expiresAt;

  @override
  int get hashCode => Object.hash(id, expiresAt);

  /// Never prints the id.
  @override
  String toString() => 'MfaChallenge(***)';
}
