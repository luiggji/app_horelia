import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/repositories/clients_repository.dart';

part 'client_record_view_model.freezed.dart';

/// NGW-25, the record of a client.
@freezed
sealed class ClientRecordState with _$ClientRecordState {
  const factory ClientRecordState.loading() = ClientRecordLoading;

  const factory ClientRecordState.failure(AppFailure failure) =
      ClientRecordFailure;

  /// Erased, of another salon or unknown: "Não encontramos esta cliente".
  const factory ClientRecordState.notFound() = ClientRecordNotFound;

  /// Merged into [clientId]: the screen opens that one (rule 15).
  const factory ClientRecordState.merged(String clientId) =
      ClientRecordMergedState;

  const factory ClientRecordState.success({
    required SalonClientRecord record,

    /// The history read so far, newest first.
    required List<ClientAppointment> appointments,
    DateTime? nextBefore,
    @Default(false) bool loadingMore,
    AppFailure? moreFailure,
  }) = ClientRecordSuccess;
}

/// The record (US-084, FR-016): the data, the numbers, the note, the
/// history a page at a time, the merge and what she may do, as the
/// database says (rule 17). A professional sees only her clients and
/// without the buttons she does not have (choice 4).
class ClientRecordViewModel extends Cubit<ClientRecordState> {
  ClientRecordViewModel(
    this._repository, {
    required this.clientId,
    required this._analytics,
  }) : super(const ClientRecordState.loading());

  final ClientsRepository _repository;
  final Analytics _analytics;
  final String clientId;

  bool _tracked = false;

  Future<void> load() async {
    emit(const ClientRecordState.loading());
    await _read();
  }

  /// Reads the record again (after a change), keeping it on screen.
  Future<void> refresh() => _read();

  Future<void> _read() async {
    final result = await _repository.record(clientId);
    if (isClosed) return;
    emit(switch (result) {
      Success(value: ClientRecordFound(:final record)) => _found(record),
      Success(value: ClientRecordMerged(:final clientId)) =>
        ClientRecordState.merged(clientId),
      Failure(failure: NotFoundFailure()) ||
      Failure(
        failure: ConflictFailure(code: ConflictCodes.clientUnavailable),
      ) => const ClientRecordState.notFound(),
      Failure(:final failure) => ClientRecordState.failure(failure),
    });
  }

  ClientRecordState _found(SalonClientRecord record) {
    if (!_tracked) {
      _tracked = true;
      unawaited(SalonBookingEvents.recordOpened(_analytics));
    }
    return ClientRecordState.success(
      record: record,
      appointments: record.appointments,
      nextBefore: record.nextBefore,
    );
  }

  /// The next page of the history.
  Future<void> loadMore() async {
    final current = state;
    if (current is! ClientRecordSuccess ||
        current.nextBefore == null ||
        current.loadingMore) {
      return;
    }
    emit(current.copyWith(loadingMore: true, moreFailure: null));
    final result = await _repository.record(
      clientId,
      before: current.nextBefore,
    );
    final now = state;
    if (isClosed || now is! ClientRecordSuccess) return;
    emit(switch (result) {
      Success(value: ClientRecordFound(:final record)) => now.copyWith(
        appointments: [...now.appointments, ...record.appointments],
        nextBefore: record.nextBefore,
        loadingMore: false,
      ),
      Success() => now.copyWith(loadingMore: false, nextBefore: null),
      Failure(:final failure) => now.copyWith(
        loadingMore: false,
        moreFailure: failure,
      ),
    });
  }
}
