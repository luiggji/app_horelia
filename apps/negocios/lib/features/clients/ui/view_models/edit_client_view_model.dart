import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/repositories/clients_repository.dart';
import 'package:horelia_negocios/features/clients/domain/use_cases/create_or_find_client.dart';

part 'edit_client_view_model.freezed.dart';

/// "Corrigir nome e celular" (NGW-25-Estados).
@freezed
abstract class EditClientState with _$EditClientState {
  const factory EditClientState({
    @Default('') String name,
    @Default('') String phone,
    @Default(false) bool foreign,
    ValidationReason? nameError,
    ValidationReason? phoneError,

    /// The phone is in another record of the salon: whose.
    String? phoneInUseBy,
    @Default(false) bool saving,
    AppFailure? failure,

    /// Corrected.
    ClientContact? done,
  }) = _EditClientState;
}

/// Corrects the name and phone of a record without the app (FR-018, owner
/// and management). What she typed stays after any refusal (rule 13).
class EditClientViewModel extends Cubit<EditClientState> {
  EditClientViewModel(
    this._repository, {
    required this.clientId,
    required String name,
    required String? phoneE164,
  }) : super(
         EditClientState(
           name: name,
           phone: phoneE164 ?? '',
           foreign: phoneE164 != null && !phoneE164.startsWith('+55'),
         ),
       );

  final ClientsRepository _repository;
  final String clientId;

  void editName(String name) {
    if (state.saving) return;
    emit(state.copyWith(name: name, nameError: null, failure: null));
  }

  void editPhone(String phone) {
    if (state.saving) return;
    emit(
      state.copyWith(
        phone: phone,
        phoneError: null,
        phoneInUseBy: null,
        failure: null,
      ),
    );
  }

  void setForeign({required bool foreign}) {
    if (state.saving) return;
    emit(state.copyWith(foreign: foreign, phoneError: null));
  }

  Future<void> save() async {
    if (state.saving) return;
    final name = ClientContactInput.name(state.name);
    final phone = ClientContactInput.phone(state.phone, foreign: state.foreign);
    if (name case Failure(failure: ValidationFailure(:final reason))) {
      emit(state.copyWith(nameError: reason));
      return;
    }
    if (phone case Failure(failure: ValidationFailure(:final reason))) {
      emit(state.copyWith(phoneError: reason));
      return;
    }
    emit(state.copyWith(saving: true, failure: null, phoneInUseBy: null));
    final result = await _repository.updateContact(
      clientId,
      fullName: (name as Success<String>).value,
      phoneE164: (phone as Success<String>).value,
    );
    if (isClosed) return;
    final next = state.copyWith(saving: false);
    emit(switch (result) {
      Success(value: ContactUpdated(:final contact)) => next.copyWith(
        done: contact,
      ),
      Success(value: ContactPhoneInUse(:final name)) => next.copyWith(
        phoneInUseBy: name ?? '',
      ),
      Failure(
        failure: ConflictFailure(code: ConflictCodes.invalidClientName),
      ) =>
        next.copyWith(nameError: ValidationReason.invalidFormat),
      Failure(failure: ConflictFailure(code: ConflictCodes.invalidPhone)) =>
        next.copyWith(phoneError: ValidationReason.invalidFormat),
      Failure(:final failure) => next.copyWith(failure: failure),
    });
  }
}
