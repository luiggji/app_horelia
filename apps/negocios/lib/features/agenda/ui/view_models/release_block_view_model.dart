import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/release_block_state.dart';

/// Releases a block of the agenda: the time is free again at once and goes
/// to the waitlist (US-043). Releasing again is no error on the server; a
/// block that is no longer there is `not_found` and ends as gone (T149).
class ReleaseBlockViewModel extends Cubit<ReleaseBlockState> {
  ReleaseBlockViewModel(
    this._repository, {
    required this.blockId,
    this._analytics = const DisabledAnalytics(),
  }) : super(const ReleaseBlockState.idle());

  final SalonAgendaRepository _repository;
  final Analytics _analytics;
  final String blockId;

  Future<void> release() async {
    if (state is! ReleaseIdle) return;
    emit(const ReleaseBlockState.sending());
    final result = await _repository.releaseBlock(blockId);
    if (isClosed) return;
    if (result is Success) unawaited(_analytics.track('agenda_block_released'));
    emit(switch (result) {
      Success() => const ReleaseBlockState.done(),
      Failure(failure: NotFoundFailure()) => const ReleaseBlockState.gone(),
      Failure(:final failure) => ReleaseBlockState.idle(failure: failure),
    });
  }
}
