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
    this.salonEditedAt,
  });

  /// The web address of the salon.
  final String slug;

  /// Its id, when the database knows it.
  final String? establishmentId;

  /// Whether the import created the salon.
  final bool created;

  /// The summary `admin_import_salon_catalog` returned: what spec 004
  /// counts plus, from spec 009, `time_off_released`, `blocks_released`
  /// and, when it replaced the salon's edits, `replaced_salon_edits` and
  /// `salon_edited_at`.
  final Map<String, Object?> summary;

  /// Photos uploaded (two files each).
  final int uploadedPhotos;

  /// Files of replaced photos deleted from the Storage.
  final int deletedFiles;

  /// Why nothing was written, each with sheet, row and column.
  final List<SheetIssue> errors;

  /// When the salon last changed its catalog in Horélia Negócios: why the
  /// import stopped (without `--replace-salon-edits`) or what it replaced.
  final DateTime? salonEditedAt;

  /// Whether the salon was imported.
  bool get ok => errors.isEmpty;

  /// Whether nothing was written because the salon edits in Horélia
  /// Negócios and the admin did not confirm the replacement (FR-045).
  bool get stoppedBySalonEdits =>
      errors.any((e) => e.code == salonEditedSinceImport);

  /// Whether the import replaced what the salon changed (FR-045).
  bool get replacedSalonEdits => summary['replaced_salon_edits'] == true;
}

/// Imports each salon of a sheet: asks the database what it already has,
/// uploads only new photos, calls `admin_import_salon_catalog` (all or
/// nothing) and deletes the files the database says were replaced. When the
/// database refuses, the files just uploaded are deleted again. A salon
/// that edits in Horélia Negócios since the last import stops before its
/// photos go up, unless [run] gets `replaceSalonEdits` (spec 009, FR-045).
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
    bool replaceSalonEdits = false,
  }) async => [
    for (final salon in salons)
      await _one(
        salon,
        photos: photos,
        fileName: fileName,
        documentHash: documentHash,
        submit: submit,
        replaceSalonEdits: replaceSalonEdits,
      ),
  ];

  Future<SalonResult> _one(
    SalonSheet salon, {
    required Map<String, PreparedPhoto> photos,
    required String fileName,
    required String documentHash,
    required bool submit,
    required bool replaceSalonEdits,
  }) async {
    ImportState state;
    try {
      state = ImportState.fromJson(
        await gateway.rpc('admin_get_import_state', {'p_slug': salon.slug}),
      );
    } on RemoteError catch (e) {
      return SalonResult(salon.slug, errors: [_issue(salon, e.code)]);
    }
    if (state.salonEditedAt != null && !replaceSalonEdits) {
      // Nothing goes up: the database would refuse the whole import.
      return SalonResult(
        salon.slug,
        establishmentId: state.establishmentId,
        salonEditedAt: state.salonEditedAt,
        errors: [_issue(salon, salonEditedSinceImport)],
      );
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
      answer = await gateway.rpc('admin_import_salon_catalog', {
        'p_document': plan.document,
        'p_submit': submit,
        'p_replace_salon_edits': replaceSalonEdits,
      });
    } on RemoteError catch (e) {
      await _forget(uploaded);
      final errors = e.importErrors;
      return SalonResult(
        salon.slug,
        establishmentId: state.establishmentId,
        // The salon edited between the reading and the import.
        salonEditedAt: e.salonEditedAt,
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
    final summary = {
      if (result['summary'] is Map)
        ...(result['summary'] as Map).cast<String, Object?>(),
    };
    return SalonResult(
      salon.slug,
      establishmentId: '${result['establishment_id'] ?? plan.establishmentId}',
      created: result['created'] == true,
      summary: summary,
      salonEditedAt: parseTimestamp(
        summary['salon_edited_at'] ?? result['salon_edited_at'],
      ),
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

/// The day of [moment] as the admin and the owner read it (`12/12/2026`),
/// in Brasília time: the beta salons are all in Paraná, and Brazil keeps
/// UTC-3 all year since 2019.
String salonEditDay(DateTime moment) {
  final local = moment.toUtc().subtract(const Duration(hours: 3));
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}/${local.year}';
}

/// What the tool says when a salon edits in Horélia Negócios since
/// [editedAt] (or since the last import, when the date is unknown) and the
/// import needs the confirmation (FR-045).
String salonEditsNotice(DateTime? editedAt) =>
    'O salão edita pelo Negócios desde '
    '${editedAt == null ? 'a última importação' : salonEditDay(editedAt)}.';
