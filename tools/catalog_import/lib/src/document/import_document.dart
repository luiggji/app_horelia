import 'dart:typed_data';

import 'package:horelia_catalog_import/src/photos/photo_prep.dart';
import 'package:horelia_catalog_import/src/photos/random_name.dart';
import 'package:horelia_catalog_import/src/sheet/catalog_sheet.dart';
import 'package:horelia_catalog_import/src/sheet/vocabulary.dart';

/// A photo the database already has for an import key.
class StatePhoto {
  /// The photo [id], its [path], [sourceHash] and whether it is taken down.
  const StatePhoto(
    this.id,
    this.path,
    this.sourceHash, {
    this.takenDown = false,
  });

  /// The id of the row.
  final String id;

  /// The path of its large version.
  final String path;

  /// SHA-256 of its source, or `null`.
  final String? sourceHash;

  /// Whether the admin took it down.
  final bool takenDown;
}

/// What `admin_get_import_state` says of a salon born by import: its id and
/// the ids and photos of each code. Empty for a new address.
class ImportState {
  /// The state of salon [establishmentId].
  const ImportState({
    this.establishmentId,
    this.services = const {},
    this.staff = const {},
    this.photos = const {},
    this.salonEditedAt,
  });

  /// Reads the answer of `admin_get_import_state` (`null` for a new
  /// address).
  factory ImportState.fromJson(Object? json) {
    if (json is! Map) return const ImportState();
    Map<String, String> ids(Object? map) => {
      if (map is Map)
        for (final e in map.entries) '${e.key}': '${e.value}',
    };
    final photos = json['photos'];
    return ImportState(
      establishmentId: json['establishment_id'] as String?,
      services: ids(json['services']),
      staff: ids(json['staff']),
      photos: {
        if (photos is Map)
          for (final e in photos.entries)
            if (e.value is Map)
              '${e.key}': StatePhoto(
                '${(e.value as Map)['id']}',
                '${(e.value as Map)['path']}',
                (e.value as Map)['source_hash'] as String?,
                takenDown: (e.value as Map)['taken_down'] == true,
              ),
      },
      salonEditedAt: parseTimestamp(json['salon_edited_at']),
    );
  }

  /// The salon id, or `null` for a new salon.
  final String? establishmentId;

  /// Service ids by code.
  final Map<String, String> services;

  /// Staff ids by code.
  final Map<String, String> staff;

  /// Photos by import key (`logo`, `cover`, `service:S01`, `staff:P01`,
  /// `F01`).
  final Map<String, StatePhoto> photos;

  /// When the salon last changed its catalog in Horélia Negócios after the
  /// last import (spec 009, FR-045), or `null`: an import then needs
  /// `--replace-salon-edits`.
  final DateTime? salonEditedAt;
}

/// A timestamp of the database (`timestamptz` in ISO 8601) in UTC, or
/// `null` when [value] is not one.
DateTime? parseTimestamp(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toUtc() : null;

/// A file to send to `catalog-media` before the import.
class Upload {
  /// [bytes] at [path].
  const Upload(this.path, this.bytes);

  /// The path in the bucket.
  final String path;

  /// The JPEG.
  final Uint8List bytes;
}

/// The document of one salon for `admin_import_catalog`, the files it
/// needs in the Storage first, and the id of the salon.
class PlannedImport {
  /// The [document] of salon [establishmentId] and its [uploads].
  const PlannedImport(this.establishmentId, this.document, this.uploads);

  /// The salon id (generated for a new salon).
  final String establishmentId;

  /// The document (contracts/import.md, "O documento").
  final Map<String, Object?> document;

  /// The files to upload, large and small versions.
  final List<Upload> uploads;

  /// How many photos are uploaded (two files each).
  int get photoCount => uploads.length ~/ 2;
}

/// Turns a [SalonSheet] and its prepared photos into the document of
/// `admin_import_catalog`. A photo whose code the database already has with
/// the same source keeps its path and is not uploaded again; any other gets
/// a new random name (a new file is a new photo, finding B).
class DocumentBuilder {
  /// A builder that draws ids and file names with [newId].
  const DocumentBuilder({this.newId = randomUuid});

  /// Draws a random uuid.
  final String Function() newId;

  /// The document of [salon].
  PlannedImport build(
    SalonSheet salon, {
    required ImportState state,
    required Map<String, PreparedPhoto> photos,
    required String fileName,
    required String documentHash,
  }) {
    final establishmentId = state.establishmentId ?? newId();
    final uploads = <Upload>[];
    final staffIds = {
      for (final m in salon.staff) m.key: state.staff[m.key] ?? newId(),
    };

    Map<String, Object?> photo(PhotoRef ref, String importKey, String area) {
      final prepared = photos[ref.file]!;
      final known = state.photos[importKey];
      String path;
      if (known != null && known.sourceHash == prepared.sourceHash) {
        path = known.path;
      } else {
        path = '$establishmentId/$area/${newId()}.jpg';
        uploads
          ..add(Upload(path, prepared.large))
          ..add(Upload(smallPathOf(path), prepared.small));
      }
      return {
        'path': path,
        'width': prepared.width,
        'height': prepared.height,
        'byte_size': prepared.large.length,
        'source_hash': prepared.sourceHash,
        'description': ref.description,
      };
    }

    List<Map<String, Object?>> hours(List<HoursRow> rows) => [
      for (final h in rows)
        {
          'weekday': h.weekday,
          'starts_at': h.startsAt,
          'ends_at': h.endsAt,
          'source': h.source.toJson(),
        },
    ];

    Map<String, Object?> item(ItemRow i) => {
      'key': i.key,
      'name': i.name,
      'duration_minutes': i.durationMinutes,
      'price_cents': i.priceCents,
    };

    final document = <String, Object?>{
      'format_version': 1,
      'file_name': fileName,
      'document_hash': documentHash,
      'import_id': newId(),
      'statement_version': authorizationStatementVersion,
      'establishment': {
        'id': establishmentId,
        ...salon.establishment,
        'niche_order': salon.nicheOrder,
        if (salon.logo != null)
          'logo': {
            ...photo(salon.logo!, 'logo', 'brand'),
            'authorization': salon.logo!.authorized,
          },
        if (salon.cover != null)
          'cover': {
            ...photo(salon.cover!, 'cover', 'brand'),
            'authorization': salon.cover!.authorized,
          },
        'source': salon.source.toJson(),
      },
      'business_hours': hours(salon.businessHours),
      'closures': [
        for (final c in salon.closures)
          {
            'starts_on': c.startsOn,
            'ends_on': c.endsOn,
            'note': c.note,
            'source': c.source.toJson(),
          },
      ],
      'holiday_openings': [
        for (final h in salon.holidayOpenings)
          {'holiday_date': h.date, 'source': h.source.toJson()},
      ],
      'services': [
        for (final s in salon.services)
          {
            'key': s.key,
            'niche': s.nicheCode,
            'service_type': s.typeName,
            ...s.fields,
            'variants': [for (final v in s.variants) item(v)],
            'addons': [for (final a in s.addons) item(a)],
            if (s.photo != null)
              'photo': {
                ...photo(s.photo!, 'service:${s.key}', 'services'),
                'authorization': s.photo!.authorized,
              },
            'source': s.source.toJson(),
          },
      ],
      'staff': [
        for (final m in salon.staff)
          {
            'key': m.key,
            'id': staffIds[m.key],
            ...m.fields,
            'service_keys': m.serviceKeys,
            'work_schedule': hours(m.schedule),
            if (m.photo != null) ...{
              'photo': photo(
                m.photo!,
                'staff:${m.key}',
                'staff/${staffIds[m.key]}',
              ),
              'authorization': m.photo!.authorized,
            },
            'is_owner': m.isOwner,
            'email': m.email,
            'role': m.role,
            'source': m.source.toJson(),
          },
      ],
      'photos': [
        for (final p in salon.photos)
          {
            'key': p.key,
            'kind': p.kind,
            ...photo(
              p.photo,
              p.key,
              p.kind == 'gallery' ? 'gallery' : 'staff/${staffIds[p.staffKey]}',
            ),
            'staff_key': p.staffKey,
            'service_key': p.serviceKey,
            'title': p.title,
            'tag': p.tag,
            'authorization': p.photo.authorized,
            'source': p.source.toJson(),
          },
      ],
    };
    return PlannedImport(establishmentId, document, uploads);
  }
}
