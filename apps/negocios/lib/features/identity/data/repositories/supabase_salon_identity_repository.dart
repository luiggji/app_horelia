import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/identity/data/mappers/identity_mapper.dart';
import 'package:horelia_negocios/features/identity/data/models/identity_dto.dart';
import 'package:horelia_negocios/features/identity/data/repositories/guard_with_detail.dart';
import 'package:horelia_negocios/features/identity/data/services/salon_identity_service.dart';
import 'package:horelia_negocios/features/identity/domain/entities/salon_identity.dart';
import 'package:horelia_negocios/features/identity/domain/repositories/salon_identity_repository.dart';

/// [SalonIdentityRepository] over a [SalonIdentityService].
class SupabaseSalonIdentityRepository implements SalonIdentityRepository {
  SupabaseSalonIdentityRepository(this._service, this._mapper);

  final SalonIdentityService _service;
  final IdentityMapper _mapper;

  @override
  Future<Result<SalonIdentity>> load(String establishmentId) => guardWithDetail(
    () async => _mapper.identity(
      SalonIdentityDto.fromJson(
        await _service.getSalonIdentity(establishmentId),
      ),
    ),
  );

  @override
  Future<Result<void>> save(String establishmentId, IdentityDraft draft) async {
    final result = await guardWithDetail(
      () => _service.updateEstablishment(
        establishmentId,
        IdentityMapper.draft(draft),
      ),
    );
    return switch (result) {
      // No row changed: the salon is not hers to change (RLS).
      Success(:final value) when value is List && value.isEmpty =>
        const Failure(PermissionFailure()),
      Success() => const Success(null),
      Failure(:final failure) => Failure(failure),
    };
  }

  @override
  Future<Result<ColorSuggestion>> suggestColor(String color) => guardWithDetail(
    () async => IdentityMapper.suggestion(
      ColorSuggestionDto.fromJson(await _service.suggestAccentColor(color)),
      color,
    ),
  );
}
