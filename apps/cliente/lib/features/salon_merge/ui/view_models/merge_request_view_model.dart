import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/features/salon_merge/domain/entities/merge_request.dart';
import 'package:horelia_cliente/features/salon_merge/domain/repositories/merge_request_repository.dart';
import 'package:horelia_cliente/features/salon_merge/ui/view_models/merge_request_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// "Juntar histórico" (CLI-47; spec 008, US7): the request of a salon to
/// join the history it typed for her. It opens by itself from a link, a
/// notice or a notification (rule 15); the database says where it stands
/// and decides the answer (rule 17). Nothing personal goes to the measure
/// (FR-037).
class MergeRequestViewModel extends Cubit<MergeRequestState> {
  MergeRequestViewModel(
    this._requests,
    this._requestId, {
    AuthRepository? auth,
    this._analytics = const DisabledAnalytics(),
  }) : super(const MergeRequestState.initial()) {
    // A guest signs in and comes back: it loads again (rule 16).
    _session = auth?.watchSession().listen((_) {
      if (state is MergeRequestGuest) unawaited(load());
    });
  }

  final MergeRequestRepository _requests;
  final String _requestId;
  final Analytics _analytics;
  StreamSubscription<AuthSession>? _session;

  @override
  Future<void> close() async {
    await _session?.cancel();
    await super.close();
  }

  /// Reads the request, also to try again.
  Future<void> load() async {
    emit(const MergeRequestState.loading());
    final result = await _requests.get(_requestId);
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        emit(_opening(value));
      case Failure(failure: UnauthenticatedFailure()):
      case Failure(
        failure: ConflictFailure(code: ConflictCodes.accountDeleted),
      ):
        emit(const MergeRequestState.guest());
      case Failure(failure: NotFoundFailure()):
        emit(_closed(MergeRequestClosedReason.notFound));
      case Failure(:final failure):
        emit(MergeRequestState.failure(failure));
    }
  }

  MergeRequestState _opening(MergeRequest request) => switch (request.status) {
    MergeRequestStatus.pending => MergeRequestState.pending(request: request),
    MergeRequestStatus.accepted => MergeRequestState.accepted(request: request),
    MergeRequestStatus.declined => MergeRequestState.declined(request: request),
    MergeRequestStatus.expired => _closed(MergeRequestClosedReason.expired),
    MergeRequestStatus.cancelled => _closed(
      MergeRequestClosedReason.noLongerValid,
    ),
  };

  static MergeRequestState _closed(MergeRequestClosedReason reason) =>
      MergeRequestState.closed(reason: reason);

  /// "Aceitar".
  Future<void> accept() => _answer(accept: true);

  /// "Agora não".
  Future<void> decline() => _answer(accept: false);

  /// Sends her choice once: a double tap, or a tap on the other button
  /// while it is being sent, sends nothing (rule 13). A failure keeps the
  /// request and her choice on screen.
  Future<void> _answer({required bool accept}) async {
    final before = state;
    if (before is! MergeRequestPending || before.sending != null) return;
    final request = before.request;
    emit(before.copyWith(sending: accept, failure: null, lastChoice: accept));
    final result = await _requests.answer(request.id, accept: accept);
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        unawaited(
          _analytics.track(
            'merge_request_answered',
            properties: {'accepted': accept},
          ),
        );
        emit(_answered(request, value.status, justNow: true));
      // Answered meanwhile on another phone: the state it has now.
      case Failure(
        failure: ConflictFailure(
          code: ConflictCodes.mergeRequestAnswered,
          :final cause,
        ),
      ):
        if (cause is AnsweredMergeRequest) {
          emit(_answered(request, cause.status, justNow: false));
        } else {
          await load();
        }
      case Failure(
        failure: ConflictFailure(code: ConflictCodes.mergeRequestExpired),
      ):
        emit(_closed(MergeRequestClosedReason.expired));
      case Failure(
        failure: ConflictFailure(code: ConflictCodes.mergeNotSuggested),
      ):
        emit(_closed(MergeRequestClosedReason.noLongerValid));
      case Failure(failure: NotFoundFailure()):
        emit(_closed(MergeRequestClosedReason.notFound));
      // The session is over (it expired, or the account was deleted
      // elsewhere): the same road as opening it as a guest.
      case Failure(failure: UnauthenticatedFailure()):
      case Failure(
        failure: ConflictFailure(code: ConflictCodes.accountDeleted),
      ):
        emit(const MergeRequestState.guest());
      case Failure(:final failure):
        emit(
          MergeRequestState.pending(
            request: request,
            failure: failure,
            lastChoice: accept,
          ),
        );
    }
  }

  MergeRequestState _answered(
    MergeRequest request,
    MergeRequestStatus answered, {
    required bool justNow,
  }) {
    final updated = request.copyWith(status: answered);
    return switch (answered) {
      MergeRequestStatus.accepted => MergeRequestState.accepted(
        request: updated,
        justNow: justNow,
      ),
      MergeRequestStatus.declined => MergeRequestState.declined(
        request: updated,
        justNow: justNow,
      ),
      MergeRequestStatus.expired => _closed(MergeRequestClosedReason.expired),
      MergeRequestStatus.cancelled => _closed(
        MergeRequestClosedReason.noLongerValid,
      ),
      // The database never answers "pending" to an answer: read it again.
      MergeRequestStatus.pending => MergeRequestState.pending(request: updated),
    };
  }
}
