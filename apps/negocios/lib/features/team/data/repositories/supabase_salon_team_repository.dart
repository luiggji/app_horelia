import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/salon_changes/data/mappers/change_preview_mapper.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/hour_range.dart';
import 'package:horelia_negocios/features/team/data/mappers/salon_team_mapper.dart';
import 'package:horelia_negocios/features/team/data/models/salon_team_dto.dart';
import 'package:horelia_negocios/features/team/data/services/salon_team_service.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_draft.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_week.dart';
import 'package:horelia_negocios/features/team/domain/repositories/salon_team_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Adds the `detail` of the database to a refusal ([ConflictFailure]): the
/// field of `text_too_long`, the next plan of `staff_limit_reached`.
Future<Result<T>> _guard<T>(Future<T> Function() body) async {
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

/// [SalonTeamRepository] over a [SalonTeamService] (Supabase, or the
/// demonstration shaped by the same contract), through `guardSupabase`.
class SupabaseSalonTeamRepository implements SalonTeamRepository {
  SupabaseSalonTeamRepository(this._service);

  final SalonTeamService _service;

  @override
  Future<Result<SalonTeam>> load(String establishmentId) => _guard(
    () async => SalonTeamMapper.team(
      SalonTeamDto.fromJson(await _service.getSalonTeam(establishmentId)),
    ),
  );

  @override
  Future<Result<SalonTeam>> loadMember(
    String establishmentId,
    String staffMemberId,
  ) async {
    final result = await _guard(
      () async => SalonTeamMapper.team(
        SalonTeamDto.fromJson(
          await _service.getSalonTeam(
            establishmentId,
            staffMemberId: staffMemberId,
          ),
        ),
      ),
    );
    // Of another salon: she is not in the answer.
    if (result case Success(:final value)
        when value.byId(staffMemberId) == null) {
      return const Failure(NotFoundFailure());
    }
    return result;
  }

  static String _id(Object? value, String function) {
    if (value is! String) throw FormatException(function);
    return value;
  }

  @override
  Future<Result<String>> save(String establishmentId, StaffDraft draft) =>
      _guard(
        () async => _id(
          await _service.saveStaffMember(
            establishmentId,
            SalonTeamMapper.draft(draft),
          ),
          'save_staff_member',
        ),
      );

  @override
  Future<Result<void>> updateProfile(String staffMemberId, StaffDraft draft) =>
      _guard(
        () => _service.updateStaffProfile(
          staffMemberId,
          SalonTeamMapper.profile(draft),
        ),
      );

  @override
  Future<Result<void>> setActive(
    String staffMemberId, {
    required bool active,
  }) => _guard(
    () => _service.setStaffMemberActive(staffMemberId, active: active),
  );

  @override
  Future<Result<void>> setServices(
    String staffMemberId,
    List<String> serviceIds,
  ) => _guard(() => _service.setStaffServices(staffMemberId, serviceIds));

  @override
  Future<Result<void>> reorder(
    String establishmentId,
    List<String> staffMemberIds,
  ) => _guard(
    () => _service.reorderStaffMembers(establishmentId, staffMemberIds),
  );

  @override
  Future<Result<String>> addMe(String establishmentId, StaffDraft draft) =>
      _guard(
        () async => _id(
          await _service.addMeAsStaffMember(
            establishmentId,
            SalonTeamMapper.draft(draft),
          ),
          'add_me_as_staff_member',
        ),
      );

  @override
  Future<Result<List<String>>> eraseData(String staffMemberId) => _guard(
    () async => SalonTeamMapper.paths(
      await _service.eraseStaffMemberData(staffMemberId),
    ),
  );

  @override
  Future<Result<void>> removeFiles(List<String> paths) =>
      _guard(() => _service.removeFiles(paths));
}

/// [StaffScheduleSource] over the same [SalonTeamService], until the
/// repository of the hours (feature `schedule`, T065) takes its place.
class SupabaseStaffScheduleSource implements StaffScheduleSource {
  SupabaseStaffScheduleSource(this._service);

  final SalonTeamService _service;

  @override
  Future<Result<StaffWeek>> load(
    String establishmentId,
    String staffMemberId,
  ) => _guard(
    () async => SalonTeamMapper.week(
      await _service.getSalonSchedule(
        establishmentId,
        staffMemberId: staffMemberId,
      ),
      staffMemberId,
    ),
  );

  @override
  Future<Result<void>> save(String staffMemberId, List<HourRange> week) =>
      _guard(
        () => _service.setWorkSchedule(
          staffMemberId,
          ChangePreviewMapper.week(week),
        ),
      );
}
