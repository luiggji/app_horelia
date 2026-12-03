import 'dart:convert';

import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/schedule/data/mappers/salon_schedule_mapper.dart';
import 'package:horelia_negocios/features/schedule/data/models/salon_schedule_dto.dart';
import 'package:horelia_negocios/features/schedule/data/services/salon_schedule_service.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/salon_schedule.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/time_off.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';
import 'package:horelia_negocios/features/schedule/domain/repositories/salon_schedule_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [SalonScheduleRepository] over a [SalonScheduleService] (Supabase, or
/// the demonstration shaped by the same contract), through
/// `guardSupabase`. A refusal keeps what it points at (`detail`: the day of
/// `invalid_time_range`, the list of `work_schedule_outside_business_hours`).
class SupabaseSalonScheduleRepository implements SalonScheduleRepository {
  SupabaseSalonScheduleRepository(this._service);

  final SalonScheduleService _service;

  /// Adds the `detail` of the database to a refusal ([ConflictFailure]);
  /// a detail that is not text (a list) is kept as JSON.
  static Future<Result<T>> _guard<T>(Future<T> Function() body) async {
    final result = await guardSupabase(body);
    if (result case Failure(:final ConflictFailure failure)) {
      final cause = failure.cause;
      final raw = cause is PostgrestException ? cause.details : null;
      final detail = switch (raw) {
        final String text => text.trim(),
        null => '',
        final Object other => jsonEncode(other),
      };
      if (detail.isNotEmpty) {
        return Failure(
          ConflictFailure(
            code: failure.code,
            detail: detail,
            cause: failure.cause,
            stackTrace: failure.stackTrace,
          ),
        );
      }
    }
    return result;
  }

  @override
  Future<Result<SalonSchedule>> load(
    String establishmentId, {
    String? staffMemberId,
  }) => _guard(
    () async => SalonScheduleMapper.schedule(
      SalonScheduleDto.fromJson(
        await _service.getSalonSchedule(
          establishmentId,
          staffMemberId: staffMemberId,
        ),
      ),
    ),
  );

  @override
  Future<Result<List<TrimmedSchedule>>> saveBusinessHours(
    String establishmentId,
    WeekHours week, {
    bool trim = false,
  }) => _guard(
    () async => SalonScheduleMapper.trimmed(
      TrimmedScheduleDto.listFrom(
        await _service.updateBusinessHours(
          establishmentId,
          week.toJson(),
          trim: trim,
        ),
      ),
    ),
  );

  @override
  Future<Result<void>> saveWorkSchedule(String staffMemberId, WeekHours week) =>
      _guard(() => _service.setWorkSchedule(staffMemberId, week.toJson()));

  @override
  Future<Result<String>> addClosure(
    String establishmentId, {
    required SalonDate startsOn,
    required SalonDate endsOn,
    String? note,
  }) => _guard(() async {
    final text = note?.trim();
    final id = await _service.addClosure(
      establishmentId,
      startsOn: startsOn.toIso(),
      endsOn: endsOn.toIso(),
      note: text == null || text.isEmpty ? null : text,
    );
    if (id is! String) throw const FormatException('add_establishment_closure');
    return id;
  });

  @override
  Future<Result<void>> removeClosure(String closureId) =>
      _guard(() => _service.removeClosure(closureId));

  @override
  Future<Result<void>> setHolidayOpening(
    String establishmentId,
    String holidayId, {
    required bool opens,
  }) => _guard(
    () => _service.setHolidayOpening(establishmentId, holidayId, opens: opens),
  );

  @override
  Future<Result<String>> createTimeOff(TimeOffRequest request) =>
      _guard(() async {
        final id = await _service.createTimeOff(
          staffMemberId: request.staffMemberId,
          kind: SalonScheduleMapper.kindCode(request.kind),
          startsAt: request.startsAt.toUtc().toIso8601String(),
          endsAt: SalonScheduleMapper.endParameter(request)
              .toUtc()
              .toIso8601String(),
          allDay: request.allDay,
          reason: request.reason,
        );
        if (id is! String) throw const FormatException('create_time_off');
        return id;
      });

  @override
  Future<Result<void>> cancelTimeOff(String timeOffId) =>
      _guard(() => _service.cancelTimeOff(timeOffId));
}
