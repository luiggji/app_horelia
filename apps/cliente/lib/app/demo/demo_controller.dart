import 'package:flutter/foundation.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_core/horelia_core.dart';

/// What the demonstration repositories answer, chosen in the demo panel
/// (spec 002, research R2).
enum DemoScenario {
  /// Data after a short wait.
  normal,

  /// No answer for a long while: the screens stay loading.
  loading,

  /// Lists come back empty.
  empty,

  /// Every call fails with no connection.
  offline,

  /// Every call fails with an error on our side.
  error,

  /// Booking a time fails because someone took it first.
  slotUnavailable,
}

/// Who is using the app, as the demonstration data sees it: a copy of the
/// real session (`demo_session_bridge.dart`; spec 003, research R17).
enum DemoSession {
  /// Nobody yet: the app opens on the entry screen.
  none,

  /// "Continuar como convidada", or an account with the sign-up still open.
  guest,

  /// Signed in, with the sign-up complete.
  signedIn,
}

/// The state of the demonstration: scenario, session and the in-memory data
/// the screens change (spec 002, FR-005). Nothing leaves the device and
/// everything is lost when the app closes. Since spec 003 the session and
/// the account are real: [session] and [accountProfile] are copies of them,
/// for the demonstration data of the places until specs 004 and 005.
class DemoController {
  DemoController({
    this.latency = const Duration(milliseconds: 400),
    this.loadingLatency = const Duration(minutes: 5),
    this.clock = const SystemClock(),
  });

  /// The "now" of the demonstration: its dates are relative to it (today,
  /// tomorrow), so the data never looks old. Tests fix it.
  final Clock clock;

  /// The usual wait of an answer, so loading skeletons show.
  final Duration latency;

  /// The wait in the "loading" scenario.
  final Duration loadingLatency;

  /// The scenario of the next answers.
  final ValueNotifier<DemoScenario> scenario = ValueNotifier(
    DemoScenario.normal,
  );

  /// The current session, copied from the real one.
  final ValueNotifier<DemoSession> session = ValueNotifier(DemoSession.none);

  /// The name and mobile of the real account, for the greeting of Início.
  ClientProfile? accountProfile;

  final Map<Type, Object> _memory = {};

  /// In-memory data of a demonstration repository, created on first use and
  /// dropped by [reset].
  T memory<T extends Object>(T Function() create) =>
      _memory.putIfAbsent(T, create) as T;

  /// Back to the first data: normal scenario and the data of the places as
  /// they were. The session and the account are real, so they stay.
  void reset() {
    scenario.value = DemoScenario.normal;
    _memory.clear();
  }

  /// Answers with [data] as the scenario says.
  Future<Result<T>> respond<T>(T Function() data) async {
    final failure = await _wait();
    return failure == null ? Success(data()) : Failure(failure);
  }

  /// Like [respond], and empty in the "empty" scenario.
  Future<Result<List<T>>> respondList<T>(List<T> Function() data) async {
    final failure = await _wait();
    if (failure != null) return Failure(failure);
    return Success(scenario.value == DemoScenario.empty ? <T>[] : data());
  }

  /// Like [respond], and a taken time in the "slot unavailable" scenario.
  Future<Result<T>> respondBooking<T>(T Function() data) async {
    final failure = await _wait();
    if (failure != null) return Failure(failure);
    if (scenario.value == DemoScenario.slotUnavailable) {
      return const Failure(
        ConflictFailure(code: ConflictCodes.slotUnavailable),
      );
    }
    return Success(data());
  }

  Future<AppFailure?> _wait() async {
    final current = scenario.value;
    await Future<void>.delayed(
      current == DemoScenario.loading ? loadingLatency : latency,
    );
    return switch (current) {
      DemoScenario.offline => const NetworkFailure(),
      DemoScenario.error => const ServerFailure(),
      _ => null,
    };
  }

  void dispose() {
    scenario.dispose();
    session.dispose();
  }
}
