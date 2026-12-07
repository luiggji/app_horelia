import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps the account rows and functions of the database (spec 003,
/// contracts/rpc.md): her own line of `profiles` and the RPCs of the
/// account. Answers come raw; the mappers read them.
class ProfileService {
  /// Creates the service over the Supabase client.
  ProfileService(this._client);

  final SupabaseClient _client;

  /// The columns of `profiles` the app reads and writes.
  static const String columns = 'full_name, phone_e164';

  /// Her own line of `profiles`, or null when RLS shows none.
  Future<Map<String, dynamic>?> readOwn(String accountId) => _client
      .from('profiles')
      .select(columns)
      .eq('id', accountId)
      .maybeSingle();

  /// Writes the name and the mobile of her own line and answers it as saved.
  Future<Map<String, dynamic>> updateOwn(
    String accountId, {
    required String fullName,
    required String phoneE164,
  }) => _client
      .from('profiles')
      .update({'full_name': fullName, 'phone_e164': phoneE164})
      .eq('id', accountId)
      .select(columns)
      .single();

  /// `accept_legal_terms()`: records the current versions of the Terms and
  /// the Privacy Policy.
  Future<Object?> acceptLegalTerms() =>
      _client.rpc<Object?>('accept_legal_terms');

  /// `get_account_deletion_summary()`: what deleting the account undoes.
  Future<Object?> accountDeletionSummary() =>
      _client.rpc<Object?>('get_account_deletion_summary');

  /// `delete_my_account()`: deletes the account of the session.
  Future<Object?> deleteMyAccount() =>
      _client.rpc<Object?>('delete_my_account');

  /// `request_data_copy()`: asks for a copy of her data.
  Future<Object?> requestDataCopy() =>
      _client.rpc<Object?>('request_data_copy');

  /// `sign_out_everywhere()`: records that she ended every session (spec
  /// 010, contracts/rpc.md); the app signs out with `scope: global` next.
  Future<Object?> signOutEverywhere() =>
      _client.rpc<Object?>('sign_out_everywhere');
}
