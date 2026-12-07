import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/app/observability/panel_events.dart';
import 'package:horelia_negocios/features/onboarding/domain/entities/onboarding.dart';
import 'package:horelia_negocios/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:horelia_negocios/features/onboarding/ui/view_models/onboarding_view_state.dart';
import 'package:horelia_negocios/features/registration/domain/repositories/registration_repository.dart';

/// NGW-33: what is done and what is missing come from the database, read
/// again whenever she comes back to the screen (FR-009); only the owner
/// sends the salon to the review, and the database refuses an incomplete
/// one saying what is missing (FR-011).
class OnboardingViewModel extends Cubit<OnboardingViewState> {
  OnboardingViewModel(
    this._repository, {
    required this.establishmentId,
    this._registration,
    this._analytics = const DisabledAnalytics(),
  }) : super(const OnboardingViewState.loading());

  final Analytics _analytics;

  final OnboardingRepository _repository;

  /// "Aparecer na busca" once the salon is on the air (FR-012, FR-058).
  final RegistrationRepository? _registration;
  final String establishmentId;

  /// Reads the list; [quiet] keeps the screen while it comes (the return
  /// from another screen).
  Future<void> load({bool quiet = false}) async {
    if (!quiet || state is! OnboardingReady) {
      emit(const OnboardingViewState.loading());
    }
    final result = await _repository.state(establishmentId);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => OnboardingViewState.ready(value),
      Failure(:final failure) => OnboardingViewState.failure(failure),
    });
  }

  /// "Pular por enquanto" (or bring it back).
  Future<void> skip(RecommendedItem item, {bool skip = true}) async {
    final current = state;
    if (current is! OnboardingReady || current.submitting) return;
    final result = await _repository.skip(establishmentId, item, skip: skip);
    if (isClosed) return;
    if (result case Failure(:final failure)) {
      emit(current.copyWith(refusal: failure, stillMissing: const []));
      return;
    }
    await load(quiet: true);
  }

  /// "Aparecer na busca" on the notice that the salon is on the air.
  Future<void> setListed({required bool listed}) async {
    final current = state;
    final registration = _registration;
    if (current is! OnboardingReady ||
        current.submitting ||
        registration == null) {
      return;
    }
    final result = await registration.setListed(
      establishmentId,
      listed: listed,
    );
    if (isClosed) return;
    if (result case Failure(:final failure)) {
      emit(current.copyWith(refusal: failure, stillMissing: const []));
      return;
    }
    await load(quiet: true);
  }

  /// "Enviar para a Horélia analisar"; a second tap does nothing.
  Future<void> submit() async {
    final current = state;
    if (current is! OnboardingReady || current.submitting) return;
    emit(
      current.copyWith(submitting: true, refusal: null, stillMissing: const []),
    );
    final result = await _repository.submit(establishmentId);
    if (isClosed) return;
    switch (result) {
      case Success():
        unawaited(_analytics.track(PanelEvents.onboardingSubmitted));
        await load(quiet: true);
      case Failure(:final failure):
        // What the database says is missing, and the list read again.
        final again = await _repository.state(establishmentId);
        if (isClosed) return;
        emit(
          OnboardingViewState.ready(
            again.valueOrNull ?? current.state,
            refusal: failure,
            stillMissing: switch (failure) {
              ConflictFailure(:final detail) => OnboardingState.missingOf(
                detail,
              ),
              _ => const [],
            },
          ),
        );
    }
  }
}
