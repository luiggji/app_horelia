import 'package:horelia_core/horelia_core.dart';

/// What the sign-in window of a provider (Google, Apple) hands over: the ID
/// token Supabase Auth checks, and the raw nonce whose hash went to the
/// provider (spec 003, research R13).
class ProviderToken {
  /// Creates the token of a sign-in.
  const ProviderToken({required this.idToken, this.nonce});

  /// The ID token of the provider.
  final String idToken;

  /// The raw nonce, when the window was opened with one.
  final String? nonce;
}

/// The sign-in window of a provider on the device (spec 003, FR-015).
abstract interface class ProviderSignIn {
  /// Opens the window. `Success(null)` when she closed it without choosing
  /// (no message, FR-015); `ConflictFailure(provider_unavailable)` when the
  /// device or the build cannot use the provider.
  Future<Result<ProviderToken?>> signIn();
}
