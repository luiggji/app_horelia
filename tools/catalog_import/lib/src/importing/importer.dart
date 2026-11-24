import 'package:horelia_catalog_import/src/document/import_document.dart';
import 'package:horelia_catalog_import/src/photos/photo_prep.dart';
import 'package:horelia_catalog_import/src/remote/gateway.dart';
import 'package:horelia_catalog_import/src/sheet/catalog_sheet.dart';

/// The bucket of the published photos.
const String mediaBucket = 'catalog-media';

/// The private bucket of the photos the admin took down.
const String heldBucket = 'catalog-held';

/// What happened to one salon of the sheet.
class SalonResult {
  /// The import of [slug].
  const SalonResult(
    this.slug, {
    this.establishmentId,
    this.created = false,
    this.summary = const {},
    this.uploadedPhotos = 0,
    this.deletedFiles = 0,
    this.errors = const [],
  });

  /// The web address of the salon.
  final String slug;

  /// Its id, when the database knows it.
  final String? establishmentId;

  /// Whether the import created the salon.
  final bool created;

  /// The summary `admin_import_catalog` returned.
  final Map<String, Object?> summary;

  /// Photos uploaded (two files each).
  final int uploadedPhotos;

  /// Files of replaced photos deleted from the Storage.
  final int deletedFiles;

  /// Why nothing was written, each with sheet, row and column.
  final List<SheetIssue> errors;

  /// Whether the salon was imported.
  bool get ok => errors.isEmpty;
}

/// Imports each salon of a sheet: asks the database what it already has,
/// uploads only new photos, calls `admin_import_catalog` (all or nothing)
/// and deletes the files the database says were replaced. When the
/// database refuses, the files just uploaded are deleted again.
class Importer {
  /// An importer over [gateway] that builds documents with [builder].
  const Importer(this.gateway, {this.builder = const DocumentBuilder()});

  /// The project.
  final CatalogGateway gateway;

  /// Builds the document of each salon.
  final DocumentBuilder builder;

  /// Imports [salons] with their prepared [photos] (by file name).
  Future<List<SalonResult>> run(
    List<SalonSheet> salons, {
    required Map<String, PreparedPhoto> photos,
    required String fileName,
    required String documentHash,
    bool submit = false,
  }) async => [
    for (final salon in salons)
      await _one(
        salon,
        photos: photos,
        fileName: fileName,
        documentHash: documentHash,
        submit: submit,
      ),
  ];

  Future<SalonResult> _one(
    SalonSheet salon, {
    required Map<String, PreparedPhoto> photos,
    required String fileName,
    required String documentHash,
    required bool submit,
  }) async {
    ImportState state;
    try {
      state = ImportState.fromJson(
        await gateway.rpc('admin_get_import_state', {'p_slug': salon.slug}),
      );
    } on RemoteError catch (e) {
      return SalonResult(salon.slug, errors: [_issue(salon, e.code)]);
    }
    final plan = builder.build(
      salon,
      state: state,
      photos: photos,
      fileName: fileName,
      documentHash: documentHash,
    );

    final uploaded = <String>[];
    try {
      for (final upload in plan.uploads) {
        await gateway.upload(mediaBucket, upload.path, upload.bytes);
        uploaded.add(upload.path);
      }
    } on RemoteError catch (e) {
      await _forget(uploaded);
      return SalonResult(
        salon.slug,
        establishmentId: state.establishmentId,
        errors: [_issue(salon, 'upload_failed: ${e.code}')],
      );
    }

    Object? answer;
    try {
      answer = await gateway.rpc('admin_import_catalog', {
        'p_document': plan.document,
        'p_submit': submit,
      });
    } on RemoteError catch (e) {
      await _forget(uploaded);
      final errors = e.importErrors;
      return SalonResult(
        salon.slug,
        establishmentId: state.establishmentId,
        errors: errors.isEmpty
            ? [_issue(salon, e.code)]
            : [
                for (final error in errors)
                  SheetIssue(
                    error['sheet'] as String?,
                    error['row'] as int?,
                    error['field'] as String?,
                    '${error['code']}',
                  ),
              ],
      );
    }

    final result = answer is Map ? answer : const <String, Object?>{};
    final replaced = [
      for (final path in (result['replaced_paths'] as List?) ?? const [])
        '$path',
    ];
    var deleted = 0;
    if (replaced.isNotEmpty) {
      try {
        await gateway.remove(mediaBucket, replaced);
        deleted = replaced.length;
      } on RemoteError {
        // The reconcile deletes what is left (FR-037).
      }
    }
    return SalonResult(
      salon.slug,
      establishmentId: '${result['establishment_id'] ?? plan.establishmentId}',
      created: result['created'] == true,
      summary: {
        if (result['summary'] is Map)
          ...(result['summary'] as Map).cast<String, Object?>(),
      },
      uploadedPhotos: plan.photoCount,
      deletedFiles: deleted,
    );
  }

  Future<void> _forget(List<String> paths) async {
    if (paths.isEmpty) return;
    try {
      await gateway.remove(mediaBucket, paths);
    } on RemoteError {
      // Left for the reconcile, as unregistered files.
    }
  }

  static SheetIssue _issue(SalonSheet salon, String code) =>
      SheetIssue(salon.source.sheet, salon.source.row, 'endereco_web', code);
}
