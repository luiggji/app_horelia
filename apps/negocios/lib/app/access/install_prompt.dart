import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/app/web/browser.dart';
import 'package:horelia_negocios/app/web/install.dart';

/// What the panel suggests about installing it (FR-039).
enum InstallOffer {
  /// Nothing: installed, already answered or nothing to offer.
  none,

  /// Chrome or Edge can install it: "Instalar".
  prompt,

  /// iPhone or iPad: the steps of Safari.
  appleSteps,
}

/// The suggestion and whether the panel runs installed here.
@immutable
class InstallState {
  const InstallState({this.offer = InstallOffer.none, this.installed = false});

  final InstallOffer offer;

  /// It runs on its own screen, or was installed just now.
  final bool installed;

  @override
  bool operator ==(Object other) =>
      other is InstallState &&
      other.offer == offer &&
      other.installed == installed;

  @override
  int get hashCode => Object.hash(offer, installed);
}

/// The suggestion to install the panel, once (FR-039): "Agora não" and
/// "Entendi" are remembered on this device (`localStorage`, nothing of the
/// salon). When it runs installed, the first steps item `install` of each
/// salon is marked once, by the database.
class InstallPrompt extends Cubit<InstallState> {
  InstallPrompt({
    required this._bridge,
    required this._browser,
    this._mark,
    this._onInstalled,
  }) : super(const InstallState());

  /// The device answered the suggestion.
  static const String answeredKey = 'horelia.install-answered';

  static String _markedKey(String establishmentId) =>
      'horelia.install-marked:$establishmentId';

  final InstallBridge _bridge;
  final Browser _browser;
  final Future<void> Function(String establishmentId)? _mark;
  final VoidCallback? _onInstalled;
  final List<StreamSubscription<void>> _subscriptions = [];
  bool _installedNow = false;

  /// Listens to the browser; the app calls it once.
  void start() {
    if (_subscriptions.isNotEmpty) return;
    _subscriptions
      ..add(_bridge.changes.listen((_) => _update()))
      ..add(
        _bridge.installed.listen((_) {
          _installedNow = true;
          _onInstalled?.call();
          _update();
        }),
      );
    _update();
  }

  bool get _answered => _browser.readDevice(answeredKey) != null;

  void _update() {
    if (isClosed) return;
    final installed = _installedNow || _bridge.standalone;
    final offer = installed || _answered
        ? InstallOffer.none
        : _bridge.apple
        ? InstallOffer.appleSteps
        : _bridge.canPrompt
        ? InstallOffer.prompt
        : InstallOffer.none;
    emit(InstallState(offer: offer, installed: installed));
  }

  /// "Instalar": the browser's own question. A "no" there counts as an
  /// answer too: the suggestion shows once.
  Future<void> install() async {
    final accepted = await _bridge.prompt();
    if (!accepted) _remember();
    _update();
  }

  /// "Agora não" or "Entendi".
  void answer() {
    _remember();
    _update();
  }

  void _remember() => _browser.writeDevice(answeredKey, '1');

  /// Marks the `install` item of [establishmentId] once on this device,
  /// when the panel runs installed.
  Future<void> markFor(String establishmentId) async {
    final mark = _mark;
    if (mark == null || !state.installed) return;
    final key = _markedKey(establishmentId);
    if (_browser.readDevice(key) != null) return;
    _browser.writeDevice(key, '1');
    await mark(establishmentId);
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await super.close();
  }
}
