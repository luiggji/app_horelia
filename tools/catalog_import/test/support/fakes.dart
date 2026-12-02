import 'dart:io';
import 'dart:typed_data';

import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:image/image.dart' as img;

/// A project in memory: the files of each bucket, the answers of each
/// function and every call made.
class FakeGateway implements CatalogGateway {
  /// Files by bucket and path.
  final Map<String, Map<String, Uint8List>> files = {
    mediaBucket: {},
    heldBucket: {},
    reviewMediaBucket: {},
    reviewHeldBucket: {},
  };

  /// What each function answers, or throws when it is a [RemoteError].
  final Map<String, Object? Function(Map<String, Object?> params)> functions =
      {};

  /// Rows each table answers.
  final Map<String, List<Map<String, dynamic>>> tables = {};

  /// Every call to a function, in order.
  final List<(String, Map<String, Object?>)> calls = [];

  /// Every upload, in order.
  final List<String> uploads = [];

  /// Every path removed, in order.
  final List<String> removed = [];

  /// Fails the upload of paths that match.
  bool Function(String path) failUpload = (_) => false;

  bool closed = false;

  @override
  Future<Object?> rpc(
    String name, [
    Map<String, Object?> params = const {},
  ]) async {
    calls.add((name, params));
    final answer = functions[name];
    if (answer == null) return null;
    final result = answer(params);
    if (result is RemoteError) throw result;
    return result;
  }

  @override
  Future<List<Map<String, dynamic>>> select(
    String table,
    String columns, {
    Map<String, Object> equals = const {},
    String? orderBy,
  }) async => [
    for (final row in tables[table] ?? const <Map<String, dynamic>>[])
      if (equals.entries.every((e) => row[e.key] == e.value)) row,
  ];

  @override
  Future<void> upload(String bucket, String path, Uint8List bytes) async {
    if (failUpload(path)) {
      throw const RemoteError('upload refused', sqlState: '403');
    }
    if (files[bucket]!.containsKey(path)) {
      throw const RemoteError('The resource already exists', sqlState: '409');
    }
    uploads.add('$bucket/$path');
    files[bucket]![path] = bytes;
  }

  @override
  Future<Uint8List?> download(String bucket, String path) async =>
      files[bucket]![path];

  @override
  Future<void> remove(String bucket, List<String> paths) async {
    for (final path in paths) {
      removed.add('$bucket/$path');
      files[bucket]!.remove(path);
    }
  }

  @override
  Future<void> close() async => closed = true;
}

/// A terminal that keeps what it shows and answers from a list.
class FakeTerminal implements Terminal {
  FakeTerminal([List<String> answers = const []]) : _answers = [...answers];

  final List<String> _answers;

  /// What it showed.
  final List<String> lines = [];

  /// What it showed as problems.
  final List<String> warnings = [];

  @override
  void say(String line) => lines.add(line);

  @override
  void warn(String line) => warnings.add(line);

  @override
  Future<String> ask(String prompt) async =>
      _answers.isEmpty ? '' : _answers.removeAt(0);
}

/// A prepared photo with fake bytes, for documents without decoding.
PreparedPhoto fakePhoto(String hash) => PreparedPhoto(
  sourceHash: hash.padRight(64, '0'),
  large: Uint8List.fromList([0xFF, 0xD8, 0xFF, 1, 2, 3]),
  small: Uint8List.fromList([0xFF, 0xD8, 0xFF, 4]),
  width: 2048,
  height: 1365,
);

/// A photo folder with a small JPEG for each file the example sheet cites,
/// so the tests do not depend on the demonstration photos of the app
/// (they leave before the store builds, spec 002).
Directory examplePhotoFolder() {
  final dir = Directory.systemTemp.createTempSync('fotos');
  final read = SheetReader().read(
    Workbook.decode(
      File('test/fixtures/demonstracao.xlsx').readAsBytesSync(),
      headerMarkers: headerMarkers,
    ),
  );
  for (final (i, name) in {
    for (final salon in read.salons) ...salon.photoFiles,
  }.indexed) {
    final image = img.Image(width: 64, height: 48)
      ..clear(img.ColorRgb8(180, 60 + i, 100));
    File('${dir.path}/$name').writeAsBytesSync(img.encodeJpg(image));
  }
  return dir;
}
