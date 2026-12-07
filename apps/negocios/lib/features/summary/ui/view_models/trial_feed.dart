import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/web/browser.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/summary/domain/entities/salon_summary.dart';
import 'package:horelia_negocios/features/summary/domain/repositories/summary_repository.dart';

/// The trial of each salon for the owner's banner (FR-033): read once from
/// the summary, shown with 7 days or less or when it ended without a plan,
/// and closed "for today" on this device. The database decides the days.
class TrialFeed extends ChangeNotifier {
  TrialFeed(
    this._repository, {
    required this._browser,
    required this._clock,
    EstablishmentTimeZone? zone,
  }) : _zone = zone ?? EstablishmentTimeZone.saoPaulo;

  final SummaryRepository _repository;
  final Browser _browser;
  final Clock _clock;
  final EstablishmentTimeZone _zone;
  final Map<String, SummaryTrial?> _trials = {};
  final Set<String> _loading = {};
  int _generation = 0;

  static String _key(String establishmentId) =>
      'horelia.trial-closed:$establishmentId';

  SalonDate get _today => SalonDate.of(_clock.nowUtc(), _zone);

  /// The trial to warn about in [establishmentId], or null. The first call
  /// reads it; the answer comes with a notification.
  SummaryTrial? trialOf(String establishmentId) {
    if (!_trials.containsKey(establishmentId)) {
      if (_loading.add(establishmentId)) unawaited(_load(establishmentId));
      return null;
    }
    final trial = _trials[establishmentId];
    if (trial == null) return null;
    if (_browser.readDevice(_key(establishmentId)) == _today.toIso()) {
      return null;
    }
    return trial;
  }

  /// "Fechar por hoje": it comes back tomorrow.
  void dismiss(String establishmentId) {
    _browser.writeDevice(_key(establishmentId), _today.toIso());
    notifyListeners();
  }

  /// Another person: nothing read before stays.
  void forget() {
    _generation++;
    _trials.clear();
    _loading.clear();
    notifyListeners();
  }

  Future<void> _load(String establishmentId) async {
    final generation = _generation;
    final today = _today;
    final result = await _repository.get(
      establishmentId,
      SummaryMonth(today.year, today.month),
    );
    if (generation != _generation) return;
    _loading.remove(establishmentId);
    _trials[establishmentId] = switch (result) {
      Success(:final value)
          when value.plan == null &&
              value.trial != null &&
              (value.trial!.endingSoon || value.trial!.ended) =>
        value.trial,
      _ => null,
    };
    notifyListeners();
  }
}
