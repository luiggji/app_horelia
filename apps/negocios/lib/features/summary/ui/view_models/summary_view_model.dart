import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/summary/domain/entities/salon_summary.dart';
import 'package:horelia_negocios/features/summary/domain/repositories/summary_repository.dart';
import 'package:horelia_negocios/features/summary/ui/view_models/summary_state.dart';

/// NGW-36: the trial or the plan and the numbers of a month in the salon's
/// zone (FR-031 to FR-035). Changing the month reads it again and drops an
/// answer for a month already left (rule 14); a month the database refuses
/// (`invalid_month`) turns into the current one.
class SummaryViewModel extends Cubit<SummaryState> {
  SummaryViewModel(
    this._repository, {
    required this.establishmentId,
    required this.currentMonth,
  }) : super(SummaryState.loading(currentMonth));

  final SummaryRepository _repository;
  final String establishmentId;

  /// This month in the salon's zone, from the clock of the app.
  final SummaryMonth currentMonth;

  int _generation = 0;

  Future<void> open(SummaryMonth? month) => _load(month ?? currentMonth);

  Future<void> previous() => _move(-1);

  Future<void> next() => _move(1);

  Future<void> retry() => _load(_month);

  SummaryMonth get _month => switch (state) {
    SummaryLoading(:final month) ||
    SummaryReady(:final month) ||
    SummaryFailure(:final month) => month,
    SummaryOwnerOnly() => currentMonth,
  };

  Future<void> _move(int step) {
    final month = step < 0 ? _month.previous : _month.next;
    // No month after the current one: nothing happened yet.
    if (month.compareTo(currentMonth) > 0) return Future.value();
    return _load(month);
  }

  Future<void> _load(SummaryMonth month) async {
    final generation = ++_generation;
    final kept = switch (state) {
      SummaryReady(:final summary) => summary,
      SummaryLoading(:final kept) => kept,
      _ => null,
    };
    emit(SummaryState.loading(month, kept: kept));
    final result = await _repository.get(establishmentId, month);
    if (isClosed || generation != _generation) return;
    switch (result) {
      case Success(:final value):
        emit(SummaryState.ready(month, value));
      case Failure(failure: PermissionFailure()):
        emit(const SummaryState.ownerOnly());
      case Failure(failure: ConflictFailure(code: ConflictCodes.invalidMonth))
          when month != currentMonth:
        await _load(currentMonth);
      case Failure(:final failure):
        emit(SummaryState.failure(month, failure));
    }
  }
}
