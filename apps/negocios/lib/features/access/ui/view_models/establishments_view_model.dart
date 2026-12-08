import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/access/ui/view_models/establishments_state.dart';

/// NGW-02: the salons of the account, the closed ones read-only, and the
/// invitations with "Aceitar" (P7).
class EstablishmentsViewModel extends Cubit<EstablishmentsState> {
  EstablishmentsViewModel(
    this._repository, {
    this._analytics = const DisabledAnalytics(),
  }) : super(const EstablishmentsState.initial());

  final EstablishmentsRepository _repository;
  final Analytics _analytics;

  /// Reads the salons. [autoOpen] sends her straight to the only salon, as
  /// on the first opening; coming back to the list on purpose shows it.
  Future<void> load({bool autoOpen = true}) async {
    if (state is EstablishmentsLoading) return;
    emit(const EstablishmentsState.loading());
    final result = await _repository.list();
    if (isClosed) return;
    switch (result) {
      case Failure(:final failure):
        emit(EstablishmentsState.failure(failure));
      case Success(:final value) when value.isEmpty:
        emit(const EstablishmentsState.empty());
      case Success(:final value)
          when autoOpen &&
              value.invitations.isEmpty &&
              value.establishments.length == 1:
        emit(EstablishmentsState.single(value.establishments.single.id));
      case Success(:final value):
        emit(EstablishmentsState.success(data: value));
    }
  }

  /// Accepts [invitationId]. A second tap, or a tap on another one while it
  /// is on its way, does nothing (rule 13).
  Future<void> accept(String invitationId) async {
    final current = state;
    if (current is! EstablishmentsSuccess || current.accepting != null) return;
    emit(current.copyWith(accepting: invitationId, acceptFailure: null));
    final result = await _repository.acceptInvitation(invitationId);
    if (isClosed) return;
    switch (result) {
      case Failure(:final failure):
        unawaited(
          _analytics.track(
            'invitation_accept_failed',
            properties: {'failure': failureEventName(failure)},
          ),
        );
        emit(current.copyWith(accepting: null, acceptFailure: failure));
      case Success():
        unawaited(_analytics.track('invitation_accepted'));
        final list = await _repository.list();
        if (isClosed) return;
        final after = list.valueOrNull ?? current.data;
        // The answer is the membership: the salon is the new one in the
        // list. Not found, the list read again stays on screen.
        emit(
          EstablishmentsState.success(
            data: after,
            joined: after.joinedSince(current.data),
          ),
        );
    }
  }

  /// The agenda of the salon just joined was opened.
  void joinedOpened() {
    final current = state;
    if (current is EstablishmentsSuccess && current.joined != null) {
      emit(current.copyWith(joined: null));
    }
  }
}
