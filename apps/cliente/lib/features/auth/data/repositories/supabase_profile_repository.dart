import 'package:horelia_cliente/features/auth/data/mappers/profile_row_mapper.dart';
import 'package:horelia_cliente/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:horelia_cliente/features/auth/data/services/profile_service.dart';
import 'package:horelia_cliente/features/auth/data/services/supabase_auth_service.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/profile_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';

/// [ProfileRepository] on her own line of `profiles` (spec 003; the
/// `update` of name and mobile the spec 001 allows).
class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository({
    required this._auth,
    required this._session,
    required this._profiles,
  });

  final SupabaseAuthService _auth;
  final SupabaseAuthRepository _session;
  final ProfileService _profiles;

  @override
  Future<Result<ClientProfileDraft>> getProfile() async {
    final user = _auth.currentUser;
    if (user == null) return const Failure(UnauthenticatedFailure());
    final row = await guardSupabase(() => _profiles.readOwn(user.id));
    switch (row) {
      case Success(:final value):
        final draft = ProfileRowMapper.toDraft(value);
        // An account that existed before Google or Apple was linked keeps
        // the name they sent in the metadata, not in the profile.
        if (draft.name.isNotEmpty) return Success(draft);
        final metadata = user.userMetadata ?? const <String, dynamic>{};
        final sent = metadata['full_name'] ?? metadata['name'];
        return Success(
          ClientProfileDraft(
            name: sent is String ? sent.trim() : '',
            phone: draft.phone,
          ),
        );
      case Failure(:final failure):
        await _session.endIfRefused(failure);
        return Failure(failure);
    }
  }

  @override
  Future<Result<ClientProfile>> saveProfile(ClientProfile profile) async {
    final user = _auth.currentUser;
    if (user == null) return const Failure(UnauthenticatedFailure());
    final saved = await guardSupabase(
      () => _profiles.updateOwn(
        user.id,
        fullName: profile.name.value,
        phoneE164: profile.phone.e164,
      ),
    );
    switch (saved) {
      case Success():
        await _session.completeProfile(user.id, profile);
        return Success(profile);
      case Failure(:final failure):
        final field = fieldFailure(failure);
        if (field != null) return Failure(field);
        await _session.endIfRefused(failure);
        return Failure(failure);
    }
  }

  /// The database refusals of the name and the mobile, as errors in their
  /// fields (spec 001: `invalid_name`, `invalid_phone`).
  static ValidationFailure? fieldFailure(AppFailure failure) =>
      switch (failure) {
        ConflictFailure(code: 'invalid_name') => const ValidationFailure(
          field: PersonName.field,
          reason: ValidationReason.invalidCharacters,
        ),
        ConflictFailure(code: 'invalid_phone') => const ValidationFailure(
          field: BrazilianMobilePhone.field,
          reason: ValidationReason.notMobile,
        ),
        _ => null,
      };
}
