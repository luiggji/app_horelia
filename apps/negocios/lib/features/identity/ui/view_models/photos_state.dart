import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_slots.dart';

part 'photos_state.freezed.dart';

/// The three parts of NGW-15.
enum PhotoSection { gallery, services, portfolio }

/// What NGW-15 shows: everything read, the part chosen and, in the
/// portfolio, the professional chosen and her photos.
@freezed
abstract class PhotosView with _$PhotosView {
  const factory PhotosView({
    required SalonPhotos photos,
    @Default(PhotoSection.gallery) PhotoSection section,
    String? staffMemberId,
    @Default([]) List<CatalogPhoto> portfolio,
    @Default(false) bool portfolioLoading,
    AppFailure? portfolioFailure,
  }) = _PhotosView;

  const PhotosView._();

  StaffPhotoSlot? get staff =>
      staffMemberId == null ? null : photos.staffById(staffMemberId!);

  /// She may change the gallery and the photos of the services.
  bool get canEditSalon => photos.canEdit;

  /// She may change the photo and the portfolio of the professional shown.
  bool get canEditStaff => staff?.canEdit ?? false;
}

/// NGW-15, the photos.
@freezed
sealed class PhotosState with _$PhotosState {
  const factory PhotosState.loading() = PhotosLoading;

  const factory PhotosState.failure(AppFailure failure) = PhotosFailure;

  /// Shown. [busy]: an action is being sent (rule 13); [failure]: the last
  /// action failed; [notice]: what the last action did, said once.
  const factory PhotosState.success(
    PhotosView view, {
    @Default(false) bool busy,
    AppFailure? failure,
    PhotosNotice? notice,
  }) = PhotosSuccess;
}

/// What the last action did.
enum PhotosNotice { published, saved, deleted, moved }
