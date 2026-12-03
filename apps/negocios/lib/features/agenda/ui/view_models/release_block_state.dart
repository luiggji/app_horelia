import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'release_block_state.freezed.dart';

/// "Liberar horário" on a block.
@freezed
sealed class ReleaseBlockState with _$ReleaseBlockState {
  const factory ReleaseBlockState.idle({AppFailure? failure}) = ReleaseIdle;

  /// Sending: closing is locked (rule 13).
  const factory ReleaseBlockState.sending() = ReleaseSending;

  const factory ReleaseBlockState.done() = ReleaseDone;

  /// The block is no longer there (`not_found`): the panel closes, the agenda
  /// is read again and says so (T149).
  const factory ReleaseBlockState.gone() = ReleaseGone;
}
