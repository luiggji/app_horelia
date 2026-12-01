import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_confirmation_state.dart';
import 'package:horelia_cliente/features/push/domain/repositories/notification_offer_repository.dart';
import 'package:horelia_cliente/features/push/domain/repositories/push_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// The final sheet of "Excluir a sua conta?" (FR-028): sends a code to the
/// e-mail of the account and deletes it only with that code. A new code can
/// be asked after [resendAfter], as on the code screen (CLI-04).
class DeleteConfirmationViewModel extends Cubit<DeleteConfirmationState> {
  DeleteConfirmationViewModel(
    this._accounts, {
    this.resendAfter = EmailCodePolicy.resendInterval,
    this._push,
    this._offers,
  }) : super(const DeleteConfirmationState.sending());

  /// How many digits the code has.
  static const int codeLength = EmailCodePolicy.length;

  final AccountRepository _accounts;

  /// The notifications of this phone: with the account deleted, its device
  /// id, the tray and the code go here too (spec 006, contracts/app.md,
  /// steps 1, 2 and 5; the server forgets the devices with the account).
  final PushRepository? _push;

  /// The answer to the offer of notifications, which goes with the account.
  final NotificationOfferRepository? _offers;

  /// Wait before a new code can be asked.
  final Duration resendAfter;

  Timer? _countdown;

  /// The seconds left to "Enviar um código novo", or null while there is
  /// no code to wait for.
  int? get _seconds => switch (state) {
    DeleteConfirmationTyping(:final secondsToResend) ||
    DeleteConfirmationFailure(:final secondsToResend) ||
    DeleteConfirmationDeleting(:final secondsToResend) ||
    DeleteConfirmationWrongCode(:final secondsToResend) ||
    DeleteConfirmationCodeExpired(:final secondsToResend) ||
    DeleteConfirmationDeleteFailed(:final secondsToResend) => secondsToResend,
    DeleteConfirmationSending() ||
    DeleteConfirmationDone() ||
    DeleteConfirmationRefused() => null,
  };

  /// Sends the code as the sheet opens.
  Future<void> start() => _send();

  /// "Enviar um código novo": the one before stops working and the
  /// countdown starts again.
  Future<void> resend() async {
    final current = state;
    if (current is DeleteConfirmationSending ||
        current is DeleteConfirmationDeleting ||
        current is DeleteConfirmationDone ||
        current is DeleteConfirmationRefused) {
      return;
    }
    await _send();
  }

  Future<void> _send() async {
    _countdown?.cancel();
    emit(const DeleteConfirmationState.sending());
    final result = await _accounts.requestDeletionCode();
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(
          DeleteConfirmationState.typing(
            secondsToResend: resendAfter.inSeconds,
          ),
        );
        _startCountdown();
      case Failure(:final failure):
        // Nothing was sent, so there is nothing to wait for.
        emit(
          DeleteConfirmationState.failure(failure: failure, secondsToResend: 0),
        );
    }
  }

  void _startCountdown() {
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      final seconds = _seconds;
      final left = seconds == null || seconds <= 1 ? 0 : seconds - 1;
      if (seconds != null) _emitSeconds(left);
      if (left == 0) timer.cancel();
    });
  }

  void _emitSeconds(int seconds) => emit(switch (state) {
    DeleteConfirmationTyping() => DeleteConfirmationState.typing(
      secondsToResend: seconds,
    ),
    DeleteConfirmationFailure(:final failure) =>
      DeleteConfirmationState.failure(
        failure: failure,
        secondsToResend: seconds,
      ),
    DeleteConfirmationDeleting() => DeleteConfirmationState.deleting(
      secondsToResend: seconds,
    ),
    DeleteConfirmationWrongCode() => DeleteConfirmationState.wrongCode(
      secondsToResend: seconds,
    ),
    DeleteConfirmationCodeExpired() => DeleteConfirmationState.codeExpired(
      secondsToResend: seconds,
    ),
    DeleteConfirmationDeleteFailed(:final failure) =>
      DeleteConfirmationState.deleteFailed(
        failure: failure,
        secondsToResend: seconds,
      ),
    DeleteConfirmationSending() ||
    DeleteConfirmationDone() ||
    DeleteConfirmationRefused() => state,
  });

  /// Clears the error while the code is being retyped.
  void edit() {
    final seconds = _seconds;
    if (seconds == null ||
        state is DeleteConfirmationTyping ||
        state is DeleteConfirmationDeleting) {
      return;
    }
    emit(DeleteConfirmationState.typing(secondsToResend: seconds));
  }

  /// "Sim, excluir": checks [code] and deletes the account. Ignored until
  /// the code has all its digits, and while a deletion is on its way, so a
  /// second tap does not repeat it.
  Future<void> confirm(String code) async {
    final seconds = _seconds;
    if (seconds == null ||
        state is DeleteConfirmationDeleting ||
        code.length != codeLength) {
      return;
    }
    emit(DeleteConfirmationState.deleting(secondsToResend: seconds));
    final result = await _accounts.deleteAccount(code: code);
    if (isClosed) return;
    final left = _seconds ?? 0;
    emit(switch (result) {
      Success(:final value) => DeleteConfirmationState.done(value),
      Failure(failure: ValidationFailure()) =>
        DeleteConfirmationState.wrongCode(secondsToResend: left),
      Failure(failure: ConflictFailure(code: ConflictCodes.soleOwner)) =>
        const DeleteConfirmationState.refused(),
      Failure(
        failure: ConflictFailure(code: ConflictCodes.reauthenticationRequired),
      ) =>
        DeleteConfirmationState.codeExpired(secondsToResend: left),
      Failure(:final failure) => DeleteConfirmationState.deleteFailed(
        failure: failure,
        secondsToResend: left,
      ),
    });
    if (state is DeleteConfirmationDone || state is DeleteConfirmationRefused) {
      _countdown?.cancel();
    }
    if (state is DeleteConfirmationDone) await _forgetThisPhone();
  }

  Future<void> _forgetThisPhone() async {
    final push = _push;
    await _offers?.forget();
    if (push == null) return;
    await push.forgetDevice();
    await push.releaseToken();
  }

  @override
  Future<void> close() {
    _countdown?.cancel();
    return super.close();
  }
}
