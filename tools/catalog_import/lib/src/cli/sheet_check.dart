import 'dart:io';

import 'package:horelia_catalog_import/src/photos/photo_prep.dart';
import 'package:horelia_catalog_import/src/sheet/catalog_sheet.dart';
import 'package:horelia_catalog_import/src/sheet/layout.dart';
import 'package:horelia_catalog_import/src/sheet/sheet_reader.dart';
import 'package:horelia_catalog_import/src/sheet/workbook.dart';
import 'package:path/path.dart' as p;

/// The sheet and its photos, checked without the database.
class SheetCheck {
  /// The [salons] read, their prepared [photos] by file name and every
  /// [issues] found.
  const SheetCheck({
    required this.fileName,
    required this.documentHash,
    required this.salons,
    required this.photos,
    required this.issues,
  });

  /// The name of the sheet file (for `catalog_imports`).
  final String fileName;

  /// SHA-256 of the sheet file.
  final String documentHash;

  /// The salons of the sheet.
  final List<SalonSheet> salons;

  /// The prepared photos, by file name.
  final Map<String, PreparedPhoto> photos;

  /// Every problem, with sheet, row and column.
  final List<SheetIssue> issues;

  /// Whether nothing is wrong.
  bool get ok => issues.isEmpty;
}

/// Reads the sheet at [sheetPath] and prepares the photos it cites from
/// [photosDir] (`check`, and the first step of `import`). A photo that is
/// not in the folder, in another format, larger than 15 MB or that does
/// not open is an error on the row that cites it (CHK006).
Future<SheetCheck> checkSheet(
  String sheetPath,
  String photosDir, {
  PhotoPreparer preparer = const PhotoPreparer(),
}) async {
  final fileName = p.basename(sheetPath);
  final file = File(sheetPath);
  if (!file.existsSync()) {
    return SheetCheck(
      fileName: fileName,
      documentHash: '',
      salons: const [],
      photos: const {},
      issues: const [SheetIssue(null, null, null, 'sheet_not_found')],
    );
  }
  final bytes = await file.readAsBytes();
  final hash = PhotoPreparer.sha256Of(bytes);
  Workbook workbook;
  try {
    workbook = Workbook.decode(bytes, headerMarkers: headerMarkers);
  } on Object {
    return SheetCheck(
      fileName: fileName,
      documentHash: hash,
      salons: const [],
      photos: const {},
      issues: const [SheetIssue(null, null, null, 'sheet_unreadable')],
    );
  }
  final read = SheetReader().read(workbook);
  final issues = [...read.issues];

  // Where each file is cited, for the errors of its photo.
  final citations = <String, List<(String, int, String)>>{};
  void cite(String? file, Source source, String column) {
    if (file != null) {
      (citations[file] ??= []).add((source.sheet, source.row, column));
    }
  }

  for (final salon in read.salons) {
    cite(salon.logo?.file, salon.source, 'logo');
    cite(salon.cover?.file, salon.source, 'capa');
    for (final s in salon.services) {
      cite(s.photo?.file, s.source, 'foto');
    }
    for (final m in salon.staff) {
      cite(m.photo?.file, m.source, 'foto');
    }
    for (final photo in salon.photos) {
      cite(photo.photo.file, photo.source, 'arquivo');
    }
  }

  final paths = <String, String>{};
  for (final name in citations.keys) {
    if (p.basename(name) != name || name.startsWith('.')) {
      for (final (sheet, row, column) in citations[name]!) {
        issues.add(SheetIssue(sheet, row, column, 'invalid_file_name'));
      }
    } else {
      paths[name] = p.join(photosDir, name);
    }
  }
  final prepared = await preparer.prepareAll(paths.values);
  final photos = <String, PreparedPhoto>{};
  for (final entry in paths.entries) {
    final result = prepared[entry.value];
    if (result is PreparedPhoto) {
      photos[entry.key] = result;
    } else {
      for (final (sheet, row, column) in citations[entry.key]!) {
        issues.add(SheetIssue(sheet, row, column, '$result'));
      }
    }
  }
  return SheetCheck(
    fileName: fileName,
    documentHash: hash,
    salons: read.salons,
    photos: photos,
    issues: SheetIssue.sorted(issues, [for (final s in dataSheets) s.name]),
  );
}
