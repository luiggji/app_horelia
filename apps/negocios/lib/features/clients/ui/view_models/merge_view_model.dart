import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/repositories/clients_repository.dart';

part 'merge_view_model.freezed.dart';

/// "Juntar" (NGW-27).
@freezed
sealed class MergeRequestState with _$MergeRequestState {
  const factory MergeRequestState.idle() = MergeIdle;

  const factory MergeRequestState.sending() = MergeSending;

  /// Asked: waiting for the client until [MergeState.expiresAt].
  const factory MergeRequestState.done(MergeState merge) = MergeDone;

  /// Refused. `merge_request_open` keeps until when it waits and
  /// `merge_request_too_soon` from when she can ask again ([date]).
  const factory MergeRequestState.failure(
    AppFailure failure, {
    DateTime? date,
  }) = MergeFailure;
}

/// Asks the client with the app to join the history of the record without
/// it (US-086, FR-024). Nothing changes until she accepts.
class MergeViewModel extends Cubit<MergeRequestState> {
  MergeViewModel(this._repository, {required this._analytics})
    : super(const MergeRequestState.idle());

  final ClientsRepository _repository;
  final Analytics _analytics;

  /// A second tap while it sends does nothing.
  Future<void> request({
    required String unlinkedClientId,
    required String linkedClientId,
  }) async {
    if (state is MergeSending) return;
    emit(const MergeRequestState.sending());
    final result = await _repository.requestMerge(
      unlinkedClientId: unlinkedClientId,
      linkedClientId: linkedClientId,
    );
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        unawaited(SalonBookingEvents.mergeRequested(_analytics));
        emit(MergeRequestState.done(value));
      case Failure(:final ConflictFailure failure):
        emit(
          MergeRequestState.failure(
            failure,
            date: DateTime.tryParse(failure.detail ?? '')?.toUtc(),
          ),
        );
      case Failure(:final failure):
        emit(MergeRequestState.failure(failure));
    }
  }

  /// Back to the question after a failure.
  void reset() {
    if (state is! MergeSending) emit(const MergeRequestState.idle());
  }
}
