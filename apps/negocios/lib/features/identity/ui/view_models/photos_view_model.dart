import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:horelia_negocios/features/identity/domain/repositories/catalog_photos_repository.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/photos_state.dart';

/// Where NGW-15 opens (`?kind=gallery|portfolio&staff=<id>` or
/// `?kind=service&service=<id>`).
typedef PhotosArgs = ({
  String establishmentId,
  PhotoSection section,
  String? staffMemberId,
  String? serviceId,
});

/// NGW-15 (FR-037 to FR-039): the gallery (up to 12), the photo of each
/// service and the photo and portfolio of each professional (up to 30),
/// with the photos taken down marked with the reason. Choosing another
/// professional reads her portfolio (rule 14); moving, describing and
/// deleting lock and send once; a photo deleted leaves the Storage too.
class PhotosViewModel extends Cubit<PhotosState> {
  PhotosViewModel(
    this._photos,
    this._files, {
    required this.establishmentId,
    this.section = PhotoSection.gallery,
    this.staffMemberId,
    this.serviceId,
  }) : super(const PhotosState.loading());

  final CatalogPhotosRepository _photos;
  final CatalogPhotoFiles _files;
  final String establishmentId;

  /// Where the screen opens.
  final PhotoSection section;
  final String? staffMemberId;

  /// The service whose photo NGW-08 opened, checked against the salon.
  final String? serviceId;

  PhotosView? get view => switch (state) {
    PhotosSuccess(:final view) => view,
    _ => null,
  };

  bool get busy => state is PhotosSuccess && (state as PhotosSuccess).busy;

  Future<void> open() async {
    emit(const PhotosState.loading());
    final result = await _photos.load(establishmentId);
    if (isClosed) return;
    switch (result) {
      case Failure(:final failure):
        emit(PhotosState.failure(failure));
      case Success(:final value):
        final asked = staffMemberId;
        final shown = value.shownTeam;
        // A professional of another salon (or, for a professional, a
        // colleague), by the address: not found.
        if (asked != null &&
            !shown.any((staff) => staff.staffMemberId == asked)) {
          emit(const PhotosState.failure(NotFoundFailure()));
          return;
        }
        // A service of another salon, or deleted, by the address too.
        final service = serviceId;
        if (service != null && value.serviceName(service) == null) {
          emit(const PhotosState.failure(NotFoundFailure()));
          return;
        }
        final staff =
            asked ?? (shown.isEmpty ? null : shown.first.staffMemberId);
        // A professional sees only her photo and portfolio (T077).
        final opened = value.onlyHers ? PhotoSection.portfolio : section;
        emit(
          PhotosState.success(
            PhotosView(photos: value, section: opened, staffMemberId: staff),
          ),
        );
        if (opened == PhotoSection.portfolio && staff != null) {
          await _readPortfolio(staff);
        }
    }
  }

  Future<void> retry() => open();

  /// The gallery, the services or the portfolio.
  Future<void> selectSection(PhotoSection next) async {
    final current = state;
    if (current is! PhotosSuccess || current.busy) return;
    if (current.view.photos.onlyHers && next != PhotoSection.portfolio) {
      return;
    }
    emit(current.copyWith(view: current.view.copyWith(section: next)));
    final staff = current.view.staffMemberId;
    if (next == PhotoSection.portfolio && staff != null) {
      await _readPortfolio(staff);
    }
  }

  /// Another professional in the portfolio: her photos are read (rule 14).
  Future<void> selectStaff(String id) async {
    final current = state;
    if (current is! PhotosSuccess || current.busy) return;
    if (current.view.staffMemberId == id && current.view.portfolio.isNotEmpty) {
      return;
    }
    await _readPortfolio(id);
  }

  Future<void> _readPortfolio(String id) async {
    final current = state;
    if (current is! PhotosSuccess) return;
    emit(
      current.copyWith(
        view: current.view.copyWith(
          staffMemberId: id,
          portfolio: const [],
          portfolioLoading: true,
          portfolioFailure: null,
        ),
      ),
    );
    final result = await _photos.portfolio(establishmentId, id);
    if (isClosed) return;
    final now = state;
    // Another professional was chosen meanwhile: her own answer counts.
    if (now is! PhotosSuccess || now.view.staffMemberId != id) return;
    emit(
      now.copyWith(
        view: now.view.copyWith(
          portfolio: result.valueOrNull ?? const [],
          portfolioLoading: false,
          portfolioFailure: result.failureOrNull,
        ),
      ),
    );
  }

  /// Reads everything again, keeping the part and the professional chosen,
  /// and says [notice].
  Future<void> _reload(PhotosNotice notice) async {
    final current = state;
    if (current is! PhotosSuccess) return;
    final result = await _photos.load(establishmentId);
    if (isClosed) return;
    switch (result) {
      case Failure(:final failure):
        emit(current.copyWith(busy: false, failure: failure));
      case Success(:final value):
        emit(
          PhotosState.success(
            current.view.copyWith(photos: value),
            notice: notice,
          ),
        );
        final staff = current.view.staffMemberId;
        if (current.view.section == PhotoSection.portfolio && staff != null) {
          await _readPortfolio(staff);
        }
    }
  }

  /// A new photo was published by the sheet.
  Future<void> published() => _reload(PhotosNotice.published);

  Future<void> _act(
    Future<Result<Object?>> Function() action,
    PhotosNotice notice,
  ) async {
    final current = state;
    if (current is! PhotosSuccess || current.busy) return;
    emit(current.copyWith(busy: true, failure: null, notice: null));
    final result = await action();
    if (isClosed) return;
    switch (result) {
      case Failure(:final failure):
        emit(current.copyWith(busy: false, failure: failure, notice: null));
      case Success():
        await _reload(notice);
    }
  }

  /// The description and, in the portfolio, the title, the label and the
  /// service.
  Future<void> saveDetails(
    CatalogPhoto photo,
    PhotoKind kind,
    PhotoDetails details,
  ) => _act(() => _photos.update(photo.id, kind, details), PhotosNotice.saved);

  /// Deletes [photo]; its files leave the Storage (a failure there is left
  /// to the daily clean-up).
  Future<void> delete(CatalogPhoto photo) => _act(() async {
    final result = await _photos.delete(photo.id);
    if (result case Success(:final value) when value.isNotEmpty) {
      await _files.remove(value);
    }
    return result;
  }, PhotosNotice.deleted);

  /// "Mover para a frente" ([by] -1) or "Mover para trás" ([by] 1) in the
  /// gallery or in the portfolio shown.
  Future<void> move(CatalogPhoto photo, int by) async {
    final current = view;
    if (current == null) return;
    final portfolio = current.section == PhotoSection.portfolio;
    final list = [...(portfolio ? current.portfolio : current.photos.gallery)];
    final from = list.indexWhere((p) => p.id == photo.id);
    final to = from + by;
    if (from < 0 || to < 0 || to >= list.length) return;
    list
      ..removeAt(from)
      ..insert(to, photo);
    await _act(
      () => _photos.reorder(
        establishmentId,
        portfolio ? PhotoKind.portfolio : PhotoKind.gallery,
        [for (final p in list) p.id],
        staffMemberId: portfolio ? current.staffMemberId : null,
      ),
      PhotosNotice.moved,
    );
  }
}
