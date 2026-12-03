import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// `guardSupabase`, adding the `detail` of the database to a refusal
/// (`ConflictFailure`): the field or the kind it points at.
Future<Result<T>> guardWithDetail<T>(Future<T> Function() body) async {
  final result = await guardSupabase(body);
  if (result case Failure(:final ConflictFailure failure)) {
    final cause = failure.cause;
    final detail = cause is PostgrestException ? cause.details : null;
    if (detail is String && detail.trim().isNotEmpty) {
      return Failure(
        ConflictFailure(
          code: failure.code,
          detail: detail.trim(),
          cause: failure.cause,
          stackTrace: failure.stackTrace,
        ),
      );
    }
  }
  return result;
}
