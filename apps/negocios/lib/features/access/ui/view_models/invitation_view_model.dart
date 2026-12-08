import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/app/observability/panel_events.dart';
import 'package:horelia_negocios/features/access/domain/entities/invitation.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/access/domain/repositories/invitations_repository.dart';
import 'package:horelia_negocios/features/access/ui/view_models/invitation_state.dart';

/// NGW-30: reads the invitation of [invitationId] (e-mail) or [token]
/// (link) and accepts it. Its state, the role and the validity come from
/// the database (rule 17); the token never goes to a log.
class InvitationViewModel extends Cubit<InvitationState> {
  InvitationViewModel(
    this._invitations, {
    this.invitationId,
    this.token,
    this._analytics = const DisabledAnalytics(),
    this._salons,
  }) : assert(
         (invitationId == null) != (token == null),
         'an invitation id or a token',
       ),
       super(const InvitationState.loading());

  final InvitationsRepository _invitations;
  final Analytics _analytics;

  /// Her salons, to find the one an accepted invitation joined.
  final EstablishmentsRepository? _salons;
  MyEstablishments? _before;
  final String? invitationId;
  final String? token;

  bool get byLink => token != null;

  Future<void> load() async {
    emit(const InvitationState.loading());
    _before = (await _salons?.list())?.valueOrNull;
    if (isClosed) return;
    final result = await _read();
    if (isClosed) return;
    emit(_stateOf(result));
  }

  Future<Result<InvitationView>> _read() {
    final id = invitationId;
    return id != null ? _invitations.get(id) : _invitations.getByToken(token!);
  }

  static InvitationState _stateOf(
    Result<InvitationView> result, {
    AppFailure? acceptFailure,
  }) => switch (result) {
    Success(:final value) => InvitationState.shown(
      value,
      acceptFailure: acceptFailure,
    ),
    Failure(failure: NotFoundFailure()) => const InvitationState.notFound(),
    Failure(:final failure) => InvitationState.failure(failure),
  };

  /// Accepts it; a second tap while it goes does nothing (rule 13).
  Future<void> accept() async {
    final current = state;
    if (current is! InvitationShown ||
        current.view.state != InvitationStatus.pending) {
      return;
    }
    final view = current.view;
    emit(InvitationState.accepting(view));
    final id = invitationId;
    final result = id != null
        ? await _invitations.accept(id)
        : await _invitations.acceptLink(token!);
    if (isClosed) return;
    if (result case Success()) {
      unawaited(
        _analytics.track(
          PanelEvents.invitationAccepted,
          properties: {'role': view.role?.name ?? 'unknown'},
        ),
      );
    }
    switch (result) {
      case Success(value: JoinedEstablishment()):
        final before = _before;
        final after = (await _salons?.list())?.valueOrNull;
        if (isClosed) return;
        emit(
          InvitationState.joined(
            before == null || after == null ? null : after.joinedSince(before),
          ),
        );
      case Failure(failure: ConflictFailure(code: 'already_member')):
        // Already in the team: the invitation reads as used by her.
        emit(
          InvitationState.shown(
            InvitationView(
              state: InvitationStatus.used,
              establishmentName: view.establishmentName,
              role: view.role,
              alreadyMember: true,
            ),
          ),
        );
      case Success(value: AwaitingOwnerConfirmation()):
        emit(InvitationState.awaiting(view));
      case Failure(:final failure):
        // What the refusal changed is read again, with the reason on top.
        final again = await _read();
        if (!isClosed) emit(_stateOf(again, acceptFailure: failure));
    }
  }
}
