import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/booking_rules/data/mappers/booking_rules_mapper.dart';
import 'package:horelia_negocios/features/booking_rules/data/models/booking_rules_dto.dart';
import 'package:horelia_negocios/features/booking_rules/data/services/booking_rules_service.dart';
import 'package:horelia_negocios/features/booking_rules/domain/entities/booking_rules.dart';
import 'package:horelia_negocios/features/booking_rules/domain/repositories/booking_rules_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [BookingRulesRepository] over a [BookingRulesService] (Supabase, or the
/// demonstration shaped by the same contract), through `guardSupabase`. A
/// refusal keeps the rule it points at (`detail`).
class SupabaseBookingRulesRepository implements BookingRulesRepository {
  SupabaseBookingRulesRepository(this._service);

  final BookingRulesService _service;

  static Future<Result<T>> _guard<T>(Future<T> Function() body) async {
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

  @override
  Future<Result<BookingRules>> load(String establishmentId) => _guard(
    () async => BookingRulesMapper.rules(
      BookingRulesDto.fromJson(await _service.getBookingRules(establishmentId)),
    ),
  );

  @override
  Future<Result<BookingRuleValues>> save(
    String establishmentId,
    BookingRuleValues values,
    Iterable<BookingRule> rules,
  ) => _guard(() async {
    final answer = await _service.updateBookingRules(
      establishmentId,
      BookingRulesMapper.changes(values, rules),
    );
    return BookingRulesMapper.values(
      BookingRuleValuesDto.fromJson(answer),
      orElse: values,
    );
  });
}
