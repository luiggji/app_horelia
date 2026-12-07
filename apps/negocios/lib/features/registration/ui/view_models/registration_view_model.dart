import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/registration/domain/entities/salon_registration.dart';
import 'package:horelia_negocios/features/registration/domain/repositories/registration_repository.dart';
import 'package:horelia_negocios/features/registration/ui/view_models/registration_state.dart';

/// NGW-34: the owner reads and saves the registration data, the
/// management only reads, the professional sees that it is the owner's
/// (FR-055, FR-056). The validations are the database's; a refusal points
/// at its field and what she typed stays.
class RegistrationViewModel extends Cubit<RegistrationState> {
  RegistrationViewModel(
    this._repository, {
    required this.establishmentId,
    required this.newRequestId,
  }) : super(const RegistrationState.loading());

  final RegistrationRepository _repository;
  final String establishmentId;

  /// Makes the id of one save (`p_request_id`).
  final String Function() newRequestId;

  Future<void> load() async {
    emit(const RegistrationState.loading());
    final result = await _repository.get(establishmentId);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => RegistrationState.ready(value),
      Failure(failure: PermissionFailure()) =>
        const RegistrationState.ownerOnly(),
      Failure(:final failure) => RegistrationState.failure(failure),
    });
  }

  RegistrationReady? get _idle {
    final current = state;
    return current is RegistrationReady &&
            current.action == RegistrationAction.none
        ? current.copyWith(refusal: null, field: null, saved: false)
        : null;
  }

  /// Saves [draft]; a second tap while it goes does nothing (rule 13).
  Future<void> save(RegistrationDraft draft) async {
    final current = _idle;
    if (current == null || !current.registration.canEdit) return;
    emit(current.copyWith(action: RegistrationAction.saving));
    final result = await _repository.save(
      establishmentId,
      draft,
      requestId: newRequestId(),
    );
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => RegistrationState.ready(value, saved: true),
      Failure(:final failure) => current.copyWith(
        refusal: failure,
        field: switch (failure) {
          ConflictFailure(:final code) => fieldOfRefusal(code),
          _ => null,
        },
      ),
    });
  }

  /// "Aparecer na busca" (FR-058).
  Future<void> setListed({required bool listed}) async {
    final current = _idle;
    if (current == null || !current.registration.canEdit) return;
    emit(current.copyWith(action: RegistrationAction.listing));
    final result = await _repository.setListed(establishmentId, listed: listed);
    if (isClosed) return;
    emit(switch (result) {
      Success() => current.copyWith(
        registration: current.registration.copyWith(listed: listed),
      ),
      Failure(:final failure) => current.copyWith(refusal: failure),
    });
  }
}
