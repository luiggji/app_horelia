import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/schedule/domain/repositories/salon_schedule_repository.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_draft.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';
import 'package:horelia_negocios/features/team/domain/repositories/salon_team_repository.dart';
import 'package:horelia_negocios/features/team/domain/use_cases/deactivate_staff_member.dart';
import 'package:horelia_negocios/features/team/ui/view_models/team_state.dart';

/// NGW-09 (FR-016 to FR-024): the team in the order the client sees it,
/// with the plan's usage; adding (within the plan), "Eu também atendo",
/// deactivating (made by the preview sheet), reactivating and moving up or
/// down, one action at a time. After each action the team is read again:
/// the database decides (rule 17).
class TeamViewModel extends Cubit<TeamState> {
  TeamViewModel(
    this._repository,
    this._deactivate,
    this._schedule, {
    required this.establishmentId,
    this._currentName,
    this._analytics = const DisabledAnalytics(),
  }) : super(const TeamState.loading());

  final SalonTeamRepository _repository;
  final DeactivateStaffMember _deactivate;
  final SalonScheduleRepository _schedule;
  final String establishmentId;
  final String? Function()? _currentName;
  final Analytics _analytics;

  /// An action is being sent: the others wait.
  bool get busy => switch (state) {
    TeamSuccess(:final busyId) => busyId != null,
    _ => false,
  };

  SalonTeam? get _team => switch (state) {
    TeamSuccess(:final team) || TeamEmpty(:final team) => team,
    _ => null,
  };

  /// The plan has room for one more active professional, as the database
  /// counted it ("3 de 3" or "4 de 3": no). The database still refuses.
  bool get canActivateMore {
    final plan = _team?.plan;
    return plan == null || !plan.full;
  }

  /// The salon's zone, for the days of the preview sheet: the team does
  /// not carry it, the schedule of [staffMemberId] does. São Paulo time
  /// when it cannot be read.
  Future<EstablishmentTimeZone> zoneOf(String staffMemberId) async {
    final schedule = await _schedule.load(
      establishmentId,
      staffMemberId: staffMemberId,
    );
    return schedule.valueOrNull?.zone ?? EstablishmentTimeZone.saoPaulo;
  }

  Future<void> load() async {
    emit(const TeamState.loading());
    final result = await _repository.load(establishmentId);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => _shown(value),
      Failure(:final failure) => TeamState.failure(failure),
    });
  }

  Future<void> retry() => load();

  TeamState _shown(
    SalonTeam team, {
    AppFailure? failure,
    TeamMoveAnnouncement? moved,
    bool limit = false,
  }) => team.isEmpty
      ? TeamState.empty(team)
      : TeamState.success(team, failure: failure, moved: moved, limit: limit);

  static bool _isLimit(AppFailure? failure) =>
      failure is ConflictFailure &&
      failure.code == ConflictCodes.staffLimitReached;

  /// Reads the team again without the loading state; a failure keeps what
  /// is on screen with [failure].
  Future<void> _reload({
    AppFailure? failure,
    TeamMoveAnnouncement? moved,
  }) async {
    final result = await _repository.load(establishmentId);
    if (isClosed) return;
    final limit = _isLimit(failure);
    switch (result) {
      case Success(:final value):
        emit(
          _shown(
            value,
            failure: limit ? null : failure,
            moved: moved,
            limit: limit,
          ),
        );
      case Failure(failure: final readFailure):
        final team = _team;
        emit(
          team == null
              ? TeamState.failure(readFailure)
              : TeamState.success(
                  team,
                  failure: limit ? null : failure ?? readFailure,
                  limit: limit,
                ),
        );
    }
  }

  Future<Result<T>> _act<T>(String id, Future<Result<T>> Function() act) async {
    final team = _team;
    if (team == null || busy) return const Failure(UnexpectedFailure());
    emit(TeamState.success(team, busyId: id));
    final result = await act();
    if (isClosed) return result;
    await _reload(failure: result.failureOrNull);
    return result;
  }

  /// "Adicionar profissional": true when there is room in the plan and the
  /// form may open; otherwise the notice with the next plan shows (FR-018).
  bool tryAdd() {
    final team = _team;
    if (team == null || busy) return false;
    if (canActivateMore) return true;
    emit(TeamState.success(team, limit: true));
    return false;
  }

  /// Hides the notice of the plan.
  void dismissLimit() {
    final current = state;
    if (current is TeamSuccess && current.limit) {
      emit(current.copyWith(limit: false));
    }
  }

  /// Deactivates [staffMemberId]: the commit of the preview sheet.
  Future<Result<void>> deactivate(String staffMemberId) async {
    final result = await _act(staffMemberId, () => _deactivate(staffMemberId));
    if (result.isSuccess) {
      await _analytics.track(
        'team_member_active_changed',
        properties: {'active': false},
      );
    }
    return result;
  }

  /// Puts a deactivated professional back, with the work schedule and the
  /// services she had (FR-022). Without room in the plan, the notice shows
  /// and nothing is sent.
  Future<void> reactivate(String staffMemberId) async {
    final team = _team;
    if (team == null || busy) return;
    if (!canActivateMore) {
      emit(TeamState.success(team, limit: true));
      return;
    }
    final result = await _act(
      staffMemberId,
      () => _repository.setActive(staffMemberId, active: true),
    );
    if (result.isSuccess) {
      await _analytics.track(
        'team_member_active_changed',
        properties: {'active': true},
      );
    }
  }

  /// "Eu também atendo" (FR-017): a record linked to the owner's account,
  /// with her name; it counts for the plan.
  Future<void> addMe() async {
    final team = _team;
    if (team == null || busy) return;
    if (!canActivateMore) {
      emit(TeamState.success(team, limit: true));
      return;
    }
    final result = await _act(
      'me',
      () => _repository.addMe(
        establishmentId,
        StaffDraft(displayName: _currentName?.call() ?? ''),
      ),
    );
    if (result.isSuccess) {
      await _analytics.track(
        'team_member_saved',
        properties: {'created': true, 'me': true},
      );
    }
  }

  /// Moves [staffMemberId] one place up ([delta] -1) or down (1) among the
  /// professionals of the same situation (active or deactivated).
  Future<void> move(String staffMemberId, int delta) async {
    final team = _team;
    if (team == null || busy) return;
    final member = team.byId(staffMemberId);
    if (member == null) return;
    final group = member.active ? team.active : team.inactive;
    final ids = [for (final m in group) m.id];
    final from = ids.indexOf(staffMemberId);
    final to = from + delta;
    if (to < 0 || to >= ids.length) return;
    ids
      ..removeAt(from)
      ..insert(to, staffMemberId);
    final whole = member.active
        ? [...ids, for (final m in team.inactive) m.id]
        : [for (final m in team.active) m.id, ...ids];
    emit(TeamState.success(team, busyId: staffMemberId));
    final result = await _repository.reorder(establishmentId, whole);
    if (isClosed) return;
    await _reload(
      failure: result.failureOrNull,
      moved: result.isSuccess
          ? (name: member.displayName, position: to + 1)
          : null,
    );
  }
}
