import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';

part 'block_time_state.freezed.dart';

/// The form of "Bloquear horário": who, the day, the start and the end in
/// minutes of the salon's day, and the note for the team.
@freezed
abstract class BlockForm with _$BlockForm {
  const factory BlockForm({
    required String? staffMemberId,
    required SalonDate date,
    required int startMinute,
    required int endMinute,
    @Default('') String note,
  }) = _BlockForm;
}

/// "Bloquear horário" (NGW-04, folha). What was typed stays after a
/// refusal.
@freezed
sealed class BlockTimeState with _$BlockTimeState {
  /// Filling the form. [conflicts] is what is in the way, from
  /// `agenda_conflict`; [failure] any other refusal.
  const factory BlockTimeState.editing({
    required BlockForm form,
    @Default(<AgendaConflictItem>[]) List<AgendaConflictItem> conflicts,
    AppFailure? failure,
  }) = BlockEditing;

  /// Sending: the fields, closing and Esc are locked (rule 13).
  const factory BlockTimeState.sending({required BlockForm form}) =
      BlockSending;

  const factory BlockTimeState.done() = BlockDone;
}
