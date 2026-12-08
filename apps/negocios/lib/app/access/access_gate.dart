import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/entities/salon_access.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';

/// Where the gate stops her before a screen of the salon, in the order of
/// contracts/app.md ("Rotas"). The database decides each one
/// (`get_my_access`); the gate only follows it, and the database refuses
/// the same way if a screen gets it wrong (FR-017).
enum GateStop {
  /// The session was ended ("Sair de todos os lugares", or the 8 hours of
  /// the salon computer): back to the sign-in with the notice.
  sessionEnded,

  /// This build is older than the minimum: reload first (FR-040).
  outdated,

  /// Create the second step (NGW-31).
  enrollSecondStep,

  /// Ask for the code of the second step (NGW-31).
  verifySecondStep,

  /// Accept the terms of the version in force (NGW-32).
  terms,
}

/// The first stop of [access], or null when she goes on.
GateStop? gateStop(SalonAccess access) {
  if (access.sessionEnded) return GateStop.sessionEnded;
  if (access.clientOutdated) return GateStop.outdated;
  switch (access.secondStep) {
    case SecondStepNeed.enroll:
      return GateStop.enrollSecondStep;
    case SecondStepNeed.verify:
      return GateStop.verifySecondStep;
    case SecondStepNeed.ok:
      break;
  }
  if (access.terms == TermsNeed.accept) return GateStop.terms;
  return null;
}

/// The salon of an address `/e/<id>/...`, or null for the others (the
/// sign-in, the choice of the salon, the invitation, the account).
String? salonIdOf(Uri uri) {
  final segments = uri.pathSegments;
  if (segments.length < 2 || segments.first != 'e' || segments[1].isEmpty) {
    return null;
  }
  return segments[1];
}

/// The addresses the gate sends her to (spec 010, contracts/app.md).
abstract final class GatePaths {
  static const String update = '/update';
  static const String secondStep = '/second-step';
  static const String secondStepEnroll = '/second-step/enroll';

  /// The terms of [establishmentId].
  static String terms(String establishmentId) => '/e/$establishmentId/terms';

  /// The first screen of [establishmentId] for her: the first steps for
  /// an owner of a salon not on the air yet (FR-008), the agenda for the
  /// others.
  /// [approvalSeen] false: the owner of an approved salon sees once that
  /// it is on the air (EST-10).
  static String home(
    String establishmentId,
    SalonAccess? access, {
    bool approvalSeen = true,
  }) =>
      access != null &&
          (AccessGate.opensFirstSteps(access) ||
              !approvalSeen &&
                  access.isOwner &&
                  access.establishmentStatus == EstablishmentStatus.approved)
      ? '/e/$establishmentId/start'
      : '/e/$establishmentId/agenda';

  /// [path] with `from` pointing back to [from].
  static String withFrom(String path, Uri from) =>
      Uri(path: path, queryParameters: {'from': from.toString()}).toString();
}

/// Where [uri] goes for [access] in [establishmentId], or null to stay.
/// The screen a stop opens never stops on itself.
String? gateLocation(
  SalonAccess access,
  String establishmentId,
  Uri uri, {
  bool approvalSeen = true,
}) {
  final stop = gateStop(access);
  final terms = GatePaths.terms(establishmentId);
  final location = switch (stop) {
    null => null,
    // The router follows the end of the session to the sign-in; the gate
    // only ends it ([AccessGate.onSessionEnded]).
    GateStop.sessionEnded => null,
    GateStop.outdated => GatePaths.withFrom(GatePaths.update, uri),
    GateStop.enrollSecondStep => GatePaths.withFrom(
      GatePaths.secondStepEnroll,
      uri,
    ),
    GateStop.verifySecondStep => GatePaths.withFrom(GatePaths.secondStep, uri),
    GateStop.terms when uri.path == terms => null,
    GateStop.terms => GatePaths.withFrom(terms, uri),
  };
  if (location != null) return location;
  // The address of the salon alone (`/e/<id>`) opens her first screen.
  if (uri.pathSegments.length == 2 ||
      uri.pathSegments.length == 3 && uri.pathSegments[2].isEmpty) {
    return GatePaths.home(establishmentId, access, approvalSeen: approvalSeen);
  }
  return null;
}

/// The gate of the routes of a salon: reads `get_my_access` (kept for
/// [fresh], so moving between screens does not ask each time), sends her
/// to the stop the database says, and tells the router when what it read
/// changed ([refresh], by the access watch and after each stop is done).
///
/// A read that fails lets her through: the screen shows the failure (no
/// internet, not found), and the database refuses its own calls.
class AccessGate extends ChangeNotifier {
  AccessGate(
    this._establishments, {
    this._clock = const SystemClock(),
    this.fresh = const Duration(minutes: 1),
    this.onSessionEnded,
    this.approvalSeen,
  });

  /// Whether the owner already saw her salon go on the air (EST-10).
  final bool Function(String establishmentId)? approvalSeen;

  final EstablishmentsRepository _establishments;
  final Clock _clock;

  /// How long a read stays good for the redirects.
  final Duration fresh;

  /// Ends the session here when the database says it ended elsewhere.
  final Future<void> Function()? onSessionEnded;

  final Map<String, ({SalonAccess access, DateTime at})> _read = {};
  final Map<String, Future<Result<SalonAccess>>> _inFlight = {};
  final StreamController<String> _lost = StreamController<String>.broadcast();

  /// A salon she had and lost while the panel was open: its access was
  /// taken away, she left, or it is no longer hers (FR-019). Read by the
  /// app to leave it with the notice, in every tab that had it open.
  Stream<String> get lost => _lost.stream;

  /// The last read of [establishmentId], if any.
  SalonAccess? current(String establishmentId) =>
      _read[establishmentId]?.access;

  /// Where [uri] goes, or null to stay (the `redirect` of the router).
  Future<String?> redirect(Uri uri) async {
    final id = salonIdOf(uri);
    if (id == null) return null;
    final kept = _read[id];
    final access = kept != null && _clock.nowUtc().difference(kept.at) < fresh
        ? kept.access
        : (await refresh(id)).valueOrNull;
    if (access == null) return null;
    if (access.sessionEnded) unawaited(_endSession());
    return gateLocation(
      access,
      id,
      uri,
      approvalSeen: approvalSeen?.call(id) ?? true,
    );
  }

  /// Reads [establishmentId] again; tells the router when it changed.
  Future<Result<SalonAccess>> refresh(String establishmentId) {
    final running = _inFlight[establishmentId];
    if (running != null) return running;
    final read = _establishments.getAccess(establishmentId).then((result) {
      unawaited(_inFlight.remove(establishmentId));
      switch (result) {
        case Success(:final value):
          final before = _read[establishmentId]?.access;
          _read[establishmentId] = (access: value, at: _clock.nowUtc());
          if (before != null && before != value) notifyListeners();
        case Failure(failure: NotFoundFailure() || PermissionFailure()):
          if (_read.remove(establishmentId) != null) {
            notifyListeners();
            if (!_lost.isClosed) _lost.add(establishmentId);
          }
        case Failure():
          break;
      }
      return result;
    });
    return _inFlight[establishmentId] = read;
  }

  /// Forgets every read (the session changed).
  void forget() => _read.clear();

  @override
  void dispose() {
    unawaited(_lost.close());
    super.dispose();
  }

  bool _ending = false;

  Future<void> _endSession() async {
    if (_ending) return;
    _ending = true;
    forget();
    try {
      await onSessionEnded?.call();
    } finally {
      _ending = false;
    }
  }

  /// Whether [access] opens the first steps as the first screen (an owner
  /// of a salon in draft or in review, FR-008, FR-012).
  static bool opensFirstSteps(SalonAccess access) =>
      access.isOwner &&
      (access.establishmentStatus == EstablishmentStatus.draft ||
          access.establishmentStatus == EstablishmentStatus.pendingReview);
}
