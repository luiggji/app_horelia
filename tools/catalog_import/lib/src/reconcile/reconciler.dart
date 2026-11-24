import 'package:horelia_catalog_import/src/importing/importer.dart';
import 'package:horelia_catalog_import/src/photos/random_name.dart';
import 'package:horelia_catalog_import/src/remote/gateway.dart';

/// One line of `admin_plan_media_reconcile`.
class MediaAction {
  /// [action] (`delete`, `hold`, `release`, `missing`) on [name] of
  /// [bucket], because of [reason].
  const MediaAction(this.action, this.bucket, this.name, this.reason);

  /// Reads a row of the function.
  factory MediaAction.fromJson(Map<dynamic, dynamic> row) => MediaAction(
    '${row['action']}',
    '${row['bucket']}',
    '${row['name']}',
    '${row['reason']}',
  );

  /// What to do.
  final String action;

  /// Where the file is.
  final String bucket;

  /// The path of the file.
  final String name;

  /// Why (`unregistered`, `closed_establishment`, `deleted_photo`,
  /// `taken_down`, `restored`, `no_file`).
  final String reason;
}

/// What the reconcile did.
class ReconcileReport {
  /// Counts of what was [deleted], [held], [released] and the [missing]
  /// files reported, with the [failed] paths.
  const ReconcileReport({
    this.deleted = 0,
    this.held = 0,
    this.released = 0,
    this.missing = const [],
    this.failed = const [],
  });

  /// Files deleted.
  final int deleted;

  /// Files moved to `catalog-held`.
  final int held;

  /// Files moved back to `catalog-media`.
  final int released;

  /// Versions of published photos that are in no bucket.
  final List<String> missing;

  /// Paths that could not be handled, with the reason.
  final List<String> failed;
}

/// The reconcile of the Storage against the database (contracts/import.md,
/// "Conferência"; FR-037): the database plans, the tool deletes and moves.
/// Moving copies first and deletes after, so a failure never loses a file.
class Reconciler {
  /// A reconcile over [gateway].
  const Reconciler(this.gateway);

  /// The project.
  final CatalogGateway gateway;

  /// The plan of the database, for files older than [olderThan] when they
  /// have no row.
  Future<List<MediaAction>> plan({
    Duration olderThan = const Duration(hours: 1),
  }) async {
    final rows = await gateway.rpc('admin_plan_media_reconcile', {
      'p_older_than': '${olderThan.inMinutes} minutes',
    });
    return [
      if (rows is List)
        for (final row in rows)
          if (row is Map) MediaAction.fromJson(row),
    ];
  }

  /// Does [actions].
  Future<ReconcileReport> apply(List<MediaAction> actions) async {
    var deleted = 0;
    var held = 0;
    var released = 0;
    final failed = <String>[];
    for (final bucket in {mediaBucket, heldBucket}) {
      final names = [
        for (final a in actions)
          if (a.action == 'delete' && a.bucket == bucket) a.name,
      ];
      if (names.isEmpty) continue;
      try {
        await gateway.remove(bucket, names);
        deleted += names.length;
      } on RemoteError catch (e) {
        failed.addAll(names.map((n) => '$bucket/$n: ${e.code}'));
      }
    }
    for (final a in actions) {
      if (a.action != 'hold' && a.action != 'release') continue;
      final from = a.action == 'hold' ? mediaBucket : heldBucket;
      final to = a.action == 'hold' ? heldBucket : mediaBucket;
      try {
        await moveFile(gateway, a.name, from: from, to: to);
        if (a.action == 'hold') {
          held++;
        } else {
          released++;
        }
      } on RemoteError catch (e) {
        failed.add('$from/${a.name}: ${e.code}');
      }
    }
    return ReconcileReport(
      deleted: deleted,
      held: held,
      released: released,
      missing: [
        for (final a in actions)
          if (a.action == 'missing') a.name,
      ],
      failed: failed,
    );
  }
}

/// Moves [name] from bucket [from] to [to]: copies when it is not there yet
/// (the Storage has no `move` without `update`, which the policies do not
/// give), then deletes the original. A file that is in neither is fine.
Future<void> moveFile(
  CatalogGateway gateway,
  String name, {
  required String from,
  required String to,
}) async {
  final bytes = await gateway.download(from, name);
  if (bytes == null) return;
  if (await gateway.download(to, name) == null) {
    await gateway.upload(to, name, bytes);
  }
  await gateway.remove(from, [name]);
}

/// Moves both versions of the photo at [path].
Future<void> movePhoto(
  CatalogGateway gateway,
  String path, {
  required String from,
  required String to,
}) async {
  await moveFile(gateway, path, from: from, to: to);
  await moveFile(gateway, smallPathOf(path), from: from, to: to);
}
