import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_core/horelia_core.dart';

part 'waitlist_state.freezed.dart';

/// How a tap on "Entrar na lista de espera" ended, for the screen to act on.
enum WaitlistJoin {
  /// She is on the list: the state is [WaitlistDone].
  done,

  /// She is a guest: sign in and come back.
  needsSignIn,

  /// It did not work: the state carries why.
  failed,

  /// Nothing to send, or it is already on its way.
  ignored,
}

@freezed
sealed class WaitlistState with _$WaitlistState {
  /// Before the first load.
  const factory WaitlistState.initial() = WaitlistInitial;

  /// Loading the place and the days around the one she wanted.
  const factory WaitlistState.loading() = WaitlistLoading;

  /// The place could not load, or the link brought no service.
  const factory WaitlistState.failure(AppFailure failure) = WaitlistFailure;

  /// Choosing the days and the parts of the day (CLI-36).
  const factory WaitlistState.ready({
    required BookingDraft draft,

    /// The days she can mark: the one she wanted and the open days around
    /// it.
    required List<ZonedDateTime> dayOptions,
    required List<ZonedDateTime> days,
    required List<DayPart> periods,

    /// Joining the list.
    @Default(false) bool submitting,

    /// Why joining the list did not work.
    AppFailure? failure,
  }) = WaitlistReady;

  /// On the list.
  const factory WaitlistState.done() = WaitlistDone;
}

/// What the screen asks of the choices so far.
extension WaitlistReadyDetails on WaitlistReady {
  /// At least one day and one part of the day are marked.
  bool get canJoin => days.isNotEmpty && periods.isNotEmpty;
}

/// Whether joining is on its way: nothing on the screen moves until it
/// answers.
extension WaitlistBusy on WaitlistState {
  bool get isBusy => switch (this) {
    WaitlistReady(:final submitting) => submitting,
    _ => false,
  };
}
