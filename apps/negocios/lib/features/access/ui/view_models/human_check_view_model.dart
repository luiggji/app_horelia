import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

/// Where the entry check (Turnstile, ADR-0039) stands on NGW-01.
enum HumanCheckStep {
  /// No site key: the code is asked for as before the check existed.
  off,

  /// Checking, almost always without anything to do.
  checking,

  /// The check needs her: the challenge shows in place of the button.
  challenge,

  /// Checked: the token goes with the code request.
  ready,

  /// The check could not run ("Não conseguimos confirmar agora").
  failed,
}

/// The entry check and its token. The token is used once: after a request
/// the check runs again (`HumanCheckViewModel.used`). It never goes to a log.
@immutable
class HumanCheckState {
  const HumanCheckState(this.step, {this.token, this.round = 0});

  final HumanCheckStep step;
  final String? token;

  /// Grows each time the check must run again, so the box resets.
  final int round;

  @override
  bool operator ==(Object other) =>
      other is HumanCheckState &&
      other.step == step &&
      other.token == token &&
      other.round == round;

  @override
  int get hashCode => Object.hash(step, token, round);

  /// Never prints the token.
  @override
  String toString() => 'HumanCheckState(${step.name}, $round)';
}

/// The entry check of NGW-01 (FR-030): off without the site key.
class HumanCheckViewModel extends Cubit<HumanCheckState> {
  HumanCheckViewModel({required bool enabled})
    : super(
        HumanCheckState(enabled ? HumanCheckStep.checking : HumanCheckStep.off),
      );

  bool get _off => state.step == HumanCheckStep.off;

  /// The check answered with [token].
  void passed(String token) {
    if (_off || token.isEmpty) return;
    emit(
      HumanCheckState(HumanCheckStep.ready, token: token, round: state.round),
    );
  }

  /// The check needs her to act.
  void needsChallenge() {
    if (_off) return;
    emit(HumanCheckState(HumanCheckStep.challenge, round: state.round));
  }

  /// The check could not run.
  void failed() {
    if (_off) return;
    emit(HumanCheckState(HumanCheckStep.failed, round: state.round));
  }

  /// "Tentar de novo", a token that expired, or a token already used: the
  /// check runs again.
  void again() {
    if (_off) return;
    emit(HumanCheckState(HumanCheckStep.checking, round: state.round + 1));
  }

  /// The token went with a request: the next one needs a new check.
  void used() => again();
}
