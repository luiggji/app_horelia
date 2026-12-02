import 'dart:convert';
import 'dart:io';

/// The example answer [name] the database generates for the apps
/// (`supabase/tests/fixtures/rpc/<name>.json`, refreshed by
/// `supabase/tests/fixtures/generate.sh`).
///
/// `HORELIA_RPC_FIXTURES` points at another folder of examples, to run the
/// suite against a database branch that is not on main yet.
Object? rpcFixture(String name) => _read(_rpcPath(name));

/// The example the database generates for the admin function [name], or
/// null while the generator does not cover it (it does from the review
/// follow-ups of spec 007 on).
Object? generatedRpcFixture(String name) {
  final file = File(_rpcPath(name));
  return file.existsSync() ? jsonDecode(file.readAsStringSync()) : null;
}

String _rpcPath(String name) =>
    '${Platform.environment['HORELIA_RPC_FIXTURES'] ?? _rpcFolder}/$name.json';

const String _rpcFolder = '../../supabase/tests/fixtures/rpc';

/// The example answer [name] of an admin function of spec 007
/// (`test/fixtures/rpc_admin/<name>.json`), in the shape of the migration
/// `20261202120500_add_review_replies_and_reports.sql`. The generator of
/// the database does not cover the admin functions.
Object? adminFixture(String name) =>
    _read('test/fixtures/rpc_admin/$name.json');

/// The text of the migration [file] of `supabase/migrations`.
String migration(String file) =>
    File('../../supabase/migrations/$file').readAsStringSync();

Object? _read(String path) => jsonDecode(File(path).readAsStringSync());

/// A deep copy of [json], to change one answer without touching another.
Map<String, dynamic> copyOf(Object? json) =>
    (jsonDecode(jsonEncode(json)) as Map).cast<String, dynamic>();

/// The reviews of `list_salon_reviews.json`: the salon's shape
/// (`private.review_json(..., 'salon')`), the same the admin's
/// `admin_take_down_review` and `admin_restore_review` answer.
List<Map<String, dynamic>> salonReviews() => [
  for (final r in (rpcFixture('list_salon_reviews')! as Map)['reviews'] as List)
    copyOf(r),
];

/// The answer of `admin_take_down_review`: the first salon review (the one
/// with the open request), taken down with [reason] and its request upheld.
Map<String, dynamic> takenDownReview(String reason) {
  final review = salonReviews().first;
  review['status'] = 'taken_down';
  review['taken_down_reason'] = reason;
  (review['report'] as Map)
    ..['status'] = 'upheld'
    ..['decision_reason'] = reason
    ..['decided_at'] = '2026-12-02T10:00:00+00:00';
  return review;
}

/// The answer of `admin_restore_review`: the taken down review of the
/// salon's example, back as [status].
Map<String, dynamic> restoredReview(String status) {
  final review = salonReviews().firstWhere((r) => r['status'] == 'taken_down');
  review['status'] = status;
  review['taken_down_reason'] = null;
  return review;
}
