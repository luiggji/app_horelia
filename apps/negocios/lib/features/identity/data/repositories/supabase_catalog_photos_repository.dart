import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/identity/data/mappers/identity_mapper.dart';
import 'package:horelia_negocios/features/identity/data/models/identity_dto.dart';
import 'package:horelia_negocios/features/identity/data/repositories/guard_with_detail.dart';
import 'package:horelia_negocios/features/identity/data/services/salon_identity_service.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_slots.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:horelia_negocios/features/identity/domain/repositories/catalog_photos_repository.dart';

/// [CatalogPhotosRepository] over a [SalonIdentityService].
class SupabaseCatalogPhotosRepository implements CatalogPhotosRepository {
  SupabaseCatalogPhotosRepository(this._service, this._mapper);

  final SalonIdentityService _service;
  final IdentityMapper _mapper;

  @override
  Future<Result<SalonPhotos>> load(String establishmentId) =>
      guardWithDetail(() async {
        // Future.wait rethrows the first error as it came, for the guard.
        final [identity, services, team] = await Future.wait([
          _service.getSalonIdentity(establishmentId),
          _service.getSalonServices(establishmentId),
          _service.getSalonTeam(establishmentId),
        ]);
        return _mapper.salonPhotos(
          identity: SalonIdentityDto.fromJson(identity),
          services: ServicePhotoDto.listFromJson(services),
          team: StaffPhotoDto.listFromJson(team),
        );
      });

  @override
  Future<Result<List<CatalogPhoto>>> portfolio(
    String establishmentId,
    String staffMemberId,
  ) => guardWithDetail(() async {
    final staff = StaffPhotoDto.listFromJson(
      await _service.getSalonTeam(
        establishmentId,
        staffMemberId: staffMemberId,
      ),
    );
    return staff.isEmpty
        ? const <CatalogPhoto>[]
        : _mapper.photos(staff.first.portfolio);
  });

  @override
  Future<Result<AddedPhoto>> add(
    String establishmentId,
    PhotoTarget target,
    UploadedPhoto files,
    PhotoDetails details,
  ) => guardWithDetail(() async {
    final dto = AddedPhotoDto.fromJson(
      await _service.addPhoto(
        establishmentId,
        IdentityMapper.newPhoto(target, files, details),
      ),
    );
    final id = dto.photoId;
    if (id == null) throw const FormatException('add_photo');
    return AddedPhoto(id: id, replacedPaths: dto.replacedPaths);
  });

  @override
  Future<Result<void>> update(
    String photoId,
    PhotoKind kind,
    PhotoDetails details,
  ) => guardWithDetail(
    () => _service.updatePhoto(
      photoId,
      IdentityMapper.photoFields(
        details,
        portfolio: kind == PhotoKind.portfolio,
      ),
    ),
  );

  @override
  Future<Result<List<String>>> delete(String photoId) => guardWithDetail(
    () async => JsonReader.strings(await _service.deletePhoto(photoId)),
  );

  @override
  Future<Result<void>> reorder(
    String establishmentId,
    PhotoKind kind,
    List<String> photoIds, {
    String? staffMemberId,
  }) => guardWithDetail(
    () => _service.reorderPhotos(
      establishmentId,
      kind.key,
      photoIds,
      staffMemberId: staffMemberId,
    ),
  );
}
