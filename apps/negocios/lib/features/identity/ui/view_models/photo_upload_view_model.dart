import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:horelia_negocios/features/identity/domain/repositories/catalog_photos_repository.dart';
import 'package:horelia_negocios/features/identity/domain/use_cases/upload_catalog_photo.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/photo_upload_state.dart';

/// What the sheet of a new photo needs: the salon and where it goes.
typedef PhotoUploadArgs = ({String establishmentId, PhotoTarget target});

/// A new photo (FR-037, FR-038): chooses the file and prepares the two
/// versions; "Publicar" waits for "Tenho autorização de quem aparece nesta
/// foto"; publishing locks and sends once; a failure keeps the photo chosen
/// for "Tentar de novo". A file refused before sending (format, size) says
/// why and lets her choose another.
class PhotoUploadViewModel extends Cubit<PhotoUploadState> {
  PhotoUploadViewModel(
    this._files,
    this._upload,
    this._analytics, {
    required this.establishmentId,
    required this.target,
  }) : super(const PhotoUploadState.choosing());

  final CatalogPhotoFiles _files;
  final UploadCatalogPhoto _upload;
  final Analytics _analytics;
  final String establishmentId;
  final PhotoTarget target;

  bool get busy => state is PhotoUploadSending || state is PhotoUploadPreparing;

  /// Opens the file chooser; cancelled, what was chosen before stays.
  Future<void> choose() async {
    final before = state;
    if (before is! PhotoUploadChoosing && before is! PhotoUploadReady) return;
    final picked = await _files.pick();
    if (isClosed) return;
    final photo = picked.valueOrNull;
    if (picked case Failure(:final failure)) {
      emit(_keep(before, failure));
      return;
    }
    if (photo == null) return;
    emit(const PhotoUploadState.preparing());
    final prepared = await _files.prepare(photo);
    if (isClosed) return;
    switch (prepared) {
      case Success(:final value):
        final details = switch (before) {
          PhotoUploadReady(:final details) => details,
          _ => const PhotoDetails(),
        };
        emit(PhotoUploadState.ready(value, details));
      case Failure(:final failure):
        emit(_keep(before, failure));
    }
  }

  /// The state before choosing, with [failure] told.
  static PhotoUploadState _keep(PhotoUploadState before, AppFailure failure) =>
      switch (before) {
        PhotoUploadReady(:final photo, :final details) =>
          PhotoUploadState.ready(photo, details, failure: failure),
        _ => PhotoUploadState.choosing(failure: failure),
      };

  void _edit(PhotoDetails Function(PhotoDetails details) change) {
    final current = state;
    if (current is! PhotoUploadReady) return;
    emit(PhotoUploadState.ready(current.photo, change(current.details)));
  }

  void setDescription(String value) =>
      _edit((d) => d.copyWith(description: value));

  void setTitle(String value) => _edit((d) => d.copyWith(title: value));

  void setTag(String value) => _edit((d) => d.copyWith(tag: value));

  void setService(String? serviceId) =>
      _edit((d) => d.copyWith(serviceId: serviceId));

  void setAuthorized({required bool authorized}) =>
      _edit((d) => d.copyWith(authorized: authorized));

  /// "Publicar foto" and "Tentar de novo": once, with the photo chosen.
  Future<void> publish() async {
    final current = state;
    if (current is! PhotoUploadReady || !current.details.authorized) return;
    emit(PhotoUploadState.sending(current.photo, current.details));
    final result = await _upload(
      establishmentId,
      target,
      current.photo,
      current.details,
    );
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        unawaited(
          _analytics.track(
            'photo_added',
            properties: {'kind': target.kind.key},
          ),
        );
        emit(PhotoUploadState.sent(value));
      case Failure(:final failure):
        emit(
          PhotoUploadState.ready(
            current.photo,
            current.details,
            failure: failure,
          ),
        );
    }
  }
}
