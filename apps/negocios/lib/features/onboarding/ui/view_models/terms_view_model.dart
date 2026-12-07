import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/features/access/domain/entities/salon_access.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/onboarding/domain/repositories/terms_repository.dart';
import 'package:horelia_negocios/features/onboarding/ui/view_models/terms_state.dart';

/// NGW-32: the owner accepts the establishment terms and the privacy
/// policy; the team, the terms of the account (FR-006, FR-007). What to
/// accept and which version come from `get_my_access`, through the gate.
class TermsViewModel extends Cubit<TermsState> {
  TermsViewModel(
    this._gate,
    this._establishments,
    this._terms, {
    required this.establishmentId,
  }) : super(const TermsState.loading());

  final AccessGate _gate;
  final EstablishmentsRepository _establishments;
  final TermsRepository _terms;
  final String establishmentId;

  String? _salonName;

  Future<void> load({bool outdated = false}) async {
    if (!outdated) emit(const TermsState.loading());
    final access = await _gate.refresh(establishmentId);
    if (_salonName == null) {
      final salons = await _establishments.list();
      _salonName = salons.valueOrNull?.byId(establishmentId)?.name;
    }
    if (isClosed) return;
    emit(switch (access) {
      Success(value: SalonAccess(terms: TermsNeed.ok)) =>
        const TermsState.done(),
      Success(:final value) => TermsState.ready(
        access: value,
        salonName: _salonName,
        outdated: outdated,
      ),
      Failure(:final failure) => TermsState.failure(failure),
    });
  }

  /// Accepts what is shown; a second tap does nothing (rule 13).
  Future<void> accept() async {
    final current = state;
    if (current is! TermsReady) return;
    final access = current.access;
    emit(TermsState.accepting(access: access, salonName: current.salonName));
    final terms = access.termsVersion;
    final privacy = access.privacyVersion;
    final result = access.isOwner && terms != null && privacy != null
        ? await _terms.acceptEstablishmentTerms(
            establishmentId: establishmentId,
            termsVersion: terms,
            privacyVersion: privacy,
          )
        : await _terms.acceptAccountTerms();
    if (isClosed) return;
    switch (result) {
      case Success():
        await _gate.refresh(establishmentId);
        if (!isClosed) emit(const TermsState.done());
      case Failure(
        failure: ConflictFailure(code: ConflictCodes.termsVersionOutdated),
      ):
        // The version changed while she read: the new one, read again.
        await load(outdated: true);
      case Failure(:final failure):
        emit(current.copyWith(failure: failure, outdated: false));
    }
  }
}
