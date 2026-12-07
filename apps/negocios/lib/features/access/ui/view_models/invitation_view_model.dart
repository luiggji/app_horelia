import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/app/observability/panel_events.dart';
import 'package:horelia_negocios/features/access/domain/entities/invitation.dart';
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
  }) : assert(
         (invitationId == null) != (token == null),
         'an invitation id or a token',
       ),
       super(const InvitationState.loading());

  final InvitationsRepository _invitations;
  final Analytics _analytics;
  final String? invitationId;
  final String? token;

  bool get byLink => token != null;

  Future<void> load() async {
    emit(const InvitationState.loading());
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
      case Success(value: JoinedEstablishment(:final establishmentId)):
        emit(InvitationState.joined(establishmentId));
      case Success(value: AwaitingOwnerConfirmation()):
        emit(InvitationState.awaiting(view));
      case Failure(:final failure):
        // What the refusal changed is read again, with the reason on top.
        final again = await _read();
        if (!isClosed) emit(_stateOf(again, acceptFailure: failure));
    }
  }
}
