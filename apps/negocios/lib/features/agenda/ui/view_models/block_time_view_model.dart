import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/block_time_state.dart';

/// The arguments of [BlockTimeViewModel] for the service locator.
class BlockTimeArgs {
  const BlockTimeArgs({
    required this.establishmentId,
    required this.zone,
    required this.initial,
  });

  final String establishmentId;
  final EstablishmentTimeZone zone;
  final BlockForm initial;
}

/// Blocks time in the agenda and releases a block (FR-024). The server
/// decides the conflicts and the rules; this only keeps the form, sends it
/// once and shows what came back.
class BlockTimeViewModel extends Cubit<BlockTimeState> {
  BlockTimeViewModel(
    this._repository, {
    required this.establishmentId,
    required this.zone,
    required BlockForm initial,
    this._analytics = const DisabledAnalytics(),
  }) : super(BlockTimeState.editing(form: initial));

  final SalonAgendaRepository _repository;
  final Analytics _analytics;
  final String establishmentId;

  /// The salon's zone: the times of the form are wall times there.
  final EstablishmentTimeZone zone;

  static const int maxNoteLength = SalonConflictCodes.maxTextLength;

  BlockForm? get form => switch (state) {
    BlockEditing(:final form) || BlockSending(:final form) => form,
    BlockDone() => null,
  };

  /// Changes the form; a change clears the last refusal, since it may no
  /// longer hold (rule 14).
  void edit(BlockForm Function(BlockForm form) change) {
    final current = state;
    if (current is! BlockEditing) return;
    emit(BlockTimeState.editing(form: change(current.form)));
  }

  /// Whether the form can be sent: someone chosen, the end after the start
  /// and a note that fits.
  bool get canSend {
    final current = state;
    if (current is! BlockEditing) return false;
    final value = current.form;
    return value.staffMemberId != null &&
        value.endMinute > value.startMinute &&
        value.note.length <= maxNoteLength;
  }

  DateTime _instant(SalonDate date, int minute) => ZonedDateTime.local(
    zone,
    date.year,
    date.month,
    date.day,
    minute ~/ 60,
    minute % 60,
  ).utc;

  /// Sends the block once.
  Future<void> submit() async {
    if (!canSend) return;
    final value = form!;
    emit(BlockTimeState.sending(form: value));
    final note = value.note.trim();
    final result = await _repository.blockTime(
      establishmentId: establishmentId,
      staffMemberId: value.staffMemberId!,
      startsAt: _instant(value.date, value.startMinute),
      endsAt: _instant(value.date, value.endMinute),
      note: note.isEmpty ? null : note,
    );
    if (isClosed) return;
    unawaited(switch (result) {
      Success(value: BlockCreated()) => _analytics.track(
        'agenda_block_created',
      ),
      Success(value: BlockConflict()) => _analytics.track(
        'agenda_block_refused',
        properties: {'failure': 'agenda_conflict'},
      ),
      Failure(:final failure) => _analytics.track(
        'agenda_block_refused',
        properties: {'failure': failureEventName(failure)},
      ),
    });
    emit(switch (result) {
      Success(value: BlockCreated()) => const BlockTimeState.done(),
      Success(value: BlockConflict(:final items)) => BlockTimeState.editing(
        form: value,
        conflicts: items,
      ),
      Failure(:final failure) => BlockTimeState.editing(
        form: value,
        failure: failure,
      ),
    });
  }
}
