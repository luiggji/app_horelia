import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/team_access/domain/entities/team_access.dart';
import 'package:horelia_negocios/features/team_access/domain/repositories/team_access_repository.dart';
import 'package:horelia_negocios/features/team_access/domain/use_cases/invite_new_professional.dart';
import 'package:horelia_negocios/features/team_access/ui/view_models/team_access_state.dart';

/// NGW-35: invite, resend, cancel, confirm, decline, change the role, take
/// away and give back access (FR-014 to FR-021, FR-059 to FR-062). Every
/// rule is the database's: the limit of the plan, the last owner, the
/// suspended salon. One action at a time (rule 13); after each, the list
/// is read again.
class TeamAccessViewModel extends Cubit<TeamAccessState> {
  TeamAccessViewModel(
    this._repository,
    this._newProfessional, {
    required this.establishmentId,
  }) : super(const TeamAccessState.loading());

  final TeamAccessRepository _repository;
  final InviteNewProfessional _newProfessional;
  final String establishmentId;

  Future<void> load() async {
    emit(const TeamAccessState.loading());
    final result = await _repository.list(establishmentId);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => TeamAccessState.ready(value),
      Failure(failure: PermissionFailure()) =>
        const TeamAccessState.ownerOnly(),
      Failure(:final failure) => TeamAccessState.failure(failure),
    });
  }

  TeamAccessReady? get _idle {
    final current = state;
    return current is TeamAccessReady && !current.busy
        ? current.copyWith(
            done: null,
            doneName: null,
            link: null,
            refusal: null,
          )
        : null;
  }

  Future<void> _run<T>(
    Future<Result<T>> Function() action,
    TeamDone done, {
    String? name,
    bool keepLink = false,
  }) async {
    final current = _idle;
    if (current == null) return;
    emit(current.copyWith(busy: true));
    final result = await action();
    if (isClosed) return;
    if (result case Failure(:final failure)) {
      emit(current.copyWith(refusal: failure));
      return;
    }
    final list = await _repository.list(establishmentId);
    if (isClosed) return;
    final value = result.valueOrNull;
    emit(
      TeamAccessState.ready(
        list.valueOrNull ?? current.entries,
        done: done,
        doneName: name,
        link: keepLink && value is InviteResult ? value : null,
      ),
    );
  }

  /// Invites to [role]: by e-mail with [email], by link without. A
  /// professional points at [staffMemberId], or at a new record named
  /// [newName], made first by the rule of spec 009 (FR-059).
  Future<void> invite({
    required MembershipRole role,
    String? email,
    String? staffMemberId,
    String? newName,
  }) {
    final byLink = email == null || email.trim().isEmpty;
    final name = newName?.trim();
    return _run(
      () =>
          role == MembershipRole.professional &&
              staffMemberId == null &&
              name != null &&
              name.isNotEmpty
          ? _newProfessional(establishmentId, name: name, email: email)
          : _repository.invite(
              establishmentId,
              role: role,
              email: email,
              staffMemberId: role == MembershipRole.professional
                  ? staffMemberId
                  : null,
            ),
      byLink ? TeamDone.invitedByLink : TeamDone.invitedByEmail,
      keepLink: true,
    );
  }

  /// "Mandar de novo": a new invitation, the old one cancelled; the link is
  /// kept when the e-mail failed.
  Future<void> resend(TeamAccessEntry entry) {
    final invitation = entry.invitation;
    if (invitation == null) return Future.value();
    return _run(
      () => _repository.resend(invitation.id),
      TeamDone.resent,
      name: entry.displayName,
      keepLink: true,
    );
  }

  Future<void> cancel(TeamAccessEntry entry) =>
      _invitationAction(entry, _repository.cancel, TeamDone.cancelled);

  Future<void> confirm(TeamAccessEntry entry) =>
      _invitationAction(entry, _repository.confirm, TeamDone.confirmed);

  Future<void> decline(TeamAccessEntry entry) =>
      _invitationAction(entry, _repository.decline, TeamDone.declined);

  Future<void> _invitationAction(
    TeamAccessEntry entry,
    Future<Result<void>> Function(String) action,
    TeamDone done,
  ) {
    final invitation = entry.invitation;
    if (invitation == null) return Future.value();
    return _run(() => action(invitation.id), done, name: entry.displayName);
  }

  Future<void> changeRole(TeamAccessEntry entry, MembershipRole role) {
    final membership = entry.membershipId;
    if (membership == null || role == entry.role) return Future.value();
    return _run(
      () => _repository.changeRole(membership, role),
      TeamDone.roleChanged,
      name: entry.displayName,
    );
  }

  Future<void> remove(TeamAccessEntry entry) =>
      _membershipAction(entry, _repository.deactivate, TeamDone.removed);

  Future<void> restore(TeamAccessEntry entry) =>
      _membershipAction(entry, _repository.reactivate, TeamDone.restored);

  Future<void> _membershipAction(
    TeamAccessEntry entry,
    Future<Result<void>> Function(String) action,
    TeamDone done,
  ) {
    final membership = entry.membershipId;
    if (membership == null) return Future.value();
    return _run(() => action(membership), done, name: entry.displayName);
  }
}
