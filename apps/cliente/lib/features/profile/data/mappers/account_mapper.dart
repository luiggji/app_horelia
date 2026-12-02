import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Reads the account from the Auth user and her line of `profiles`, and the
/// answer of `get_account_deletion_summary` (spec 003, contracts/app.md,
/// "mappers").
abstract final class AccountMapper {
  /// The ways of signing in linked to the account, from the identities of
  /// Supabase Auth: `email` is the code by e-mail.
  static Set<SignInMethod> signInMethodsOf(User user) {
    final providers = <String>{
      for (final identity in user.identities ?? const <UserIdentity>[])
        identity.provider,
    };
    if (providers.isEmpty) {
      final listed = user.appMetadata['providers'];
      if (listed is List) providers.addAll(listed.whereType<String>());
    }
    return {
      for (final provider in providers)
        ?switch (provider) {
          'google' => SignInMethod.google,
          'apple' => SignInMethod.apple,
          'email' => SignInMethod.emailCode,
          _ => null,
        },
    };
  }

  /// The account, or null while the sign-up is not complete.
  static Account? toAccount(Map<String, dynamic>? row, User user) {
    final profile = ProfileRowMapper.toProfile(row);
    if (profile == null) return null;
    return Account(
      name: profile.name,
      phone: profile.phone,
      email: user.email ?? '',
      signInMethods: signInMethodsOf(user),
    );
  }

  /// The answer of `request_data_copy`. Throws [FormatException] for an
  /// answer of another shape.
  static DataCopyRequest dataCopyRequestOf(Object? json) {
    final row = switch (json) {
      final Map<String, dynamic> map => map,
      [final Map<String, dynamic> map] => map,
      _ => throw const FormatException('data copy request'),
    };
    final requestedAt = DateTime.parse(row['requested_at'] as String).toUtc();
    return DataCopyRequest(
      requestedAt: requestedAt,
      alreadyRequested: row['already_requested'] == true,
    );
  }

  /// What deleting the account undoes. Throws [FormatException] for an
  /// answer of another shape, which the repository turns into a failure.
  static AccountDeletionSummary deletionSummaryOf(
    Object? json, {
    required String email,
  }) {
    final row = switch (json) {
      final Map<String, dynamic> map => map,
      [final Map<String, dynamic> map] => map,
      _ => throw const FormatException('account deletion summary'),
    };
    int count(String key) => switch (row[key]) {
      final num count when count > 0 => count.toInt(),
      _ => 0,
    };
    List<String> names(String key) => [
      for (final name in row[key] as List<dynamic>? ?? const <dynamic>[])
        if (name is String && name.trim().isNotEmpty) name.trim(),
    ];
    return AccountDeletionSummary(
      firstName: row['first_name'] as String? ?? '',
      upcomingAppointments:
          (row['upcoming_appointments'] as num?)?.toInt() ?? 0,
      email: email,
      blockingEstablishments: names('blocking_establishments'),
      draftsToClose: names('drafts_to_close'),
      pushDevices: count('push_devices'),
      liveReviews: count('live_reviews'),
      reviewPhotos: count('review_photos'),
    );
  }
}
