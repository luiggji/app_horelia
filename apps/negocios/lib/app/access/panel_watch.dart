import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/web/browser.dart';

/// Runs [onTick] every [every] while the tab is visible and at once when it
/// comes back to the front (spec 010: the check of access and of the build,
/// ADR-0040). A hidden tab asks nothing.
class PanelTicker with WidgetsBindingObserver {
  PanelTicker({required this.onTick, this.every = const Duration(minutes: 5)});

  final VoidCallback onTick;
  final Duration every;
  Timer? _timer;
  bool _started = false;

  void start() {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    _arm();
  }

  void _arm() {
    _timer ??= Timer.periodic(every, (_) => onTick());
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        onTick();
        _arm();
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _stop();
      case AppLifecycleState.inactive || AppLifecycleState.detached:
        break;
    }
  }

  void dispose() {
    _stop();
    if (_started) WidgetsBinding.instance.removeObserver(this);
  }
}

/// The check of access every five minutes and when the tab comes back,
/// for every screen of a salon (moved from the agenda, T067): a change the
/// gate reads moves the router; a salon she lost is told on [lost], so the
/// app leaves it with the notice (FR-019).
class AccessWatch {
  AccessWatch({
    required this._gate,
    required this._currentSalon,
    Duration every = const Duration(minutes: 5),
  }) {
    _ticker = PanelTicker(onTick: () => unawaited(check()), every: every);
  }

  final AccessGate _gate;
  final String? Function() _currentSalon;
  late final PanelTicker _ticker;

  /// The salon on screen when her access went (the gate tells; only the
  /// salon she is in counts).
  Stream<String> get lost =>
      _gate.lost.where((establishmentId) => establishmentId == _currentSalon());

  void start() => _ticker.start();

  /// Reads the access of the salon on screen again.
  Future<void> check() async {
    final id = _currentSalon();
    if (id == null) return;
    await _gate.refresh(id);
  }

  void dispose() => _ticker.dispose();
}

/// The build of the panel against the one published (ADR-0040, FR-040).
@immutable
class VersionState {
  const VersionState({this.newVersion = false, this.updating = false});

  /// A newer build is published: "Atualizar" (never reloads by itself).
  final bool newVersion;

  /// Reloading now.
  final bool updating;

  @override
  bool operator ==(Object other) =>
      other is VersionState &&
      other.newVersion == newVersion &&
      other.updating == updating;

  @override
  int get hashCode => Object.hash(newVersion, updating);
}

/// Reads `version.json` every five minutes and when the tab comes back, and
/// says when a newer build is out. "Atualizar" keeps what she typed in the
/// tab and reloads on the same screen.
class VersionWatch extends Cubit<VersionState> {
  VersionWatch({
    required this.build,
    required this._browser,
    this.keepDrafts,
    this.onReload,
    Duration every = const Duration(minutes: 5),
  }) : super(const VersionState()) {
    _ticker = PanelTicker(onTick: () => unawaited(check()), every: every);
  }

  /// The build of this panel; 0 (development) never asks to update.
  final int build;
  final Browser _browser;

  /// Keeps the forms' drafts before a reload.
  final VoidCallback? keepDrafts;

  /// Told just before "Atualizar" reloads (the event of T089).
  final VoidCallback? onReload;
  late final PanelTicker _ticker;

  /// Starts the checks; a development build (0) has nothing to compare.
  void start() {
    if (build > 0) _ticker.start();
  }

  Future<void> check() async {
    if (build <= 0 || state.newVersion) return;
    final published = await _browser.deployedBuild();
    if (isClosed || published == null || published <= build) return;
    emit(const VersionState(newVersion: true));
  }

  /// Reloads on [location], keeping the drafts first.
  void update(String location) {
    if (state.updating) return;
    emit(VersionState(newVersion: state.newVersion, updating: true));
    keepDrafts?.call();
    onReload?.call();
    _browser.reloadAt(location);
  }

  @override
  Future<void> close() {
    _ticker.dispose();
    return super.close();
  }
}

/// Whether the browser has a connection (FR-041): without one the panel
/// shows "Você está sem internet", never an old agenda.
class ConnectivityWatch extends Cubit<bool> {
  ConnectivityWatch(this._browser) : super(_browser.online) {
    _changes = _browser.onlineChanges.listen((online) {
      if (!isClosed) emit(online);
    });
  }

  final Browser _browser;
  late final StreamSubscription<bool> _changes;

  /// "Tentar de novo": reads the browser again.
  void retry() => emit(_browser.online);

  @override
  Future<void> close() async {
    await _changes.cancel();
    await super.close();
  }
}
