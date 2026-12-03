import 'dart:convert';
import 'dart:typed_data';

import 'package:horelia_catalog_import/src/remote/project_config.dart';
import 'package:supabase/supabase.dart';

/// The refusal of an import over the edits the salon made in Horélia
/// Negócios since the last import (spec 009, FR-045).
const String salonEditedSinceImport = 'salon_edited_since_import';

/// A refusal of the database or of the Storage: the [code] of the rule
/// (`import_invalid`, `42501`...) and its [detail].
class RemoteError implements Exception {
  /// A refusal [code] with [detail] and the [sqlState] of the database.
  const RemoteError(this.code, {this.detail, this.sqlState});

  /// The code of the rule, or the message.
  final String code;

  /// The detail of the refusal (for `import_invalid`, the list of errors in
  /// JSON).
  final String? detail;

  /// The SQLSTATE (`42501`, `P0001`...), or the HTTP status of the
  /// Storage.
  final String? sqlState;

  /// Whether the caller lacks the permission.
  bool get forbidden => sqlState == '42501' || sqlState == '403';

  /// The errors of `import_invalid`, each with sheet, row, field and code.
  List<Map<String, Object?>> get importErrors {
    if (code != 'import_invalid' || detail == null) return const [];
    final json = jsonDecode(detail!);
    return [
      if (json is List)
        for (final e in json)
          if (e is Map) e.cast<String, Object?>(),
    ];
  }

  /// For `salon_edited_since_import` (spec 009, FR-045), when the salon
  /// last changed its catalog in Horélia Negócios, read from the detail
  /// `{"salon_edited_at": "..."}`; `null` otherwise.
  DateTime? get salonEditedAt {
    if (code != salonEditedSinceImport || detail == null) return null;
    Object? json;
    try {
      json = jsonDecode(detail!);
    } on FormatException {
      json = detail;
    }
    final value = json is Map ? json['salon_edited_at'] : json;
    return value is String ? DateTime.tryParse(value)?.toUtc() : null;
  }

  @override
  String toString() => detail == null ? code : '$code: $detail';
}

/// What the tool needs of the project: the functions of the admin, a few
/// reads the admin's policies allow, and the files of the two buckets.
abstract interface class CatalogGateway {
  /// Calls the database function [name] with [params].
  Future<Object?> rpc(String name, [Map<String, Object?> params = const {}]);

  /// Reads [columns] of [table] where every column of [equals] has its
  /// value, ordered by the columns of [orderBy] (separated by commas),
  /// ascending.
  Future<List<Map<String, dynamic>>> select(
    String table,
    String columns, {
    Map<String, Object> equals = const {},
    String? orderBy,
  });

  /// Uploads [bytes] (JPEG) to [path] of [bucket], never over a file.
  Future<void> upload(String bucket, String path, Uint8List bytes);

  /// The file at [path] of [bucket], or `null` when there is none.
  Future<Uint8List?> download(String bucket, String path);

  /// Deletes [paths] of [bucket]; a path that is not there is fine.
  Future<void> remove(String bucket, List<String> paths);

  /// Ends the session and frees the connections.
  Future<void> close();
}

/// [CatalogGateway] over the Supabase client, signed in as the admin.
class SupabaseGateway implements CatalogGateway {
  /// A gateway over [client].
  SupabaseGateway(this.client);

  /// A client of [config]: publishable key, no session kept on disk, no
  /// automatic refresh (an import fits in the hour of a session).
  factory SupabaseGateway.connect(ProjectConfig config) => SupabaseGateway(
    SupabaseClient(
      config.url,
      config.key,
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    ),
  );

  /// The client.
  final SupabaseClient client;

  /// Sends the 6-digit code to [email] (ADR-0011); no account is created.
  Future<void> sendCode(String email) => _guard(
    () => client.auth.signInWithOtp(email: email, shouldCreateUser: false),
  );

  /// Signs in with the [code] sent to [email].
  Future<void> verifyCode(String email, String code) => _guard(
    () => client.auth.verifyOTP(email: email, token: code, type: OtpType.email),
  );

  @override
  Future<Object?> rpc(String name, [Map<String, Object?> params = const {}]) =>
      _guard(() async => await client.rpc<Object?>(name, params: params));

  @override
  Future<List<Map<String, dynamic>>> select(
    String table,
    String columns, {
    Map<String, Object> equals = const {},
    String? orderBy,
  }) => _guard(() async {
    var query = client.from(table).select(columns);
    for (final e in equals.entries) {
      query = query.eq(e.key, e.value);
    }
    if (orderBy == null) return await query;
    // Each column of [orderBy] ascending, in turn.
    final order = orderBy.split(',').map((c) => c.trim()).toList();
    var ordered = query.order(order.first, ascending: true);
    for (final column in order.skip(1)) {
      ordered = ordered.order(column, ascending: true);
    }
    return await ordered;
  });

  @override
  Future<void> upload(String bucket, String path, Uint8List bytes) => _guard(
    () => client.storage
        .from(bucket)
        .uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        ),
  );

  @override
  Future<Uint8List?> download(String bucket, String path) async {
    try {
      return await client.storage.from(bucket).download(path);
    } on StorageException catch (e) {
      if (e.statusCode == '404' || e.statusCode == '400') return null;
      throw RemoteError(e.message, sqlState: e.statusCode);
    }
  }

  @override
  Future<void> remove(String bucket, List<String> paths) async {
    for (var i = 0; i < paths.length; i += 500) {
      final batch = paths.sublist(
        i,
        i + 500 > paths.length ? paths.length : i + 500,
      );
      await _guard(() => client.storage.from(bucket).remove(batch));
    }
  }

  @override
  Future<void> close() async {
    try {
      await client.auth.signOut();
    } on AuthException {
      // The session ends on its own when the token expires.
    }
    await client.dispose();
  }

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PostgrestException catch (e) {
      throw RemoteError(
        e.message,
        detail: e.details?.toString(),
        sqlState: e.code,
      );
    } on StorageException catch (e) {
      throw RemoteError(e.message, sqlState: e.statusCode);
    } on AuthException catch (e) {
      throw RemoteError(e.message, sqlState: e.statusCode);
    }
  }
}
