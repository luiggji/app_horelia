import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/repositories/clients_repository.dart';
import 'package:horelia_negocios/features/clients/domain/use_cases/create_or_find_client.dart';

part 'client_picker_view_model.freezed.dart';

/// Where the search of the client stands.
enum ClientSearchStatus { loading, success, empty, failure }

/// The step of the client (NGW-20): the search in the records of the salon
/// and "Cliente nova".
@freezed
abstract class ClientPickerState with _$ClientPickerState {
  const factory ClientPickerState({
    @Default('') String query,
    @Default(ClientSearchStatus.loading) ClientSearchStatus status,
    @Default(<SalonClient>[]) List<SalonClient> results,
    AppFailure? failure,

    /// "Cliente nova" is open.
    @Default(false) bool creating,
    @Default('') String name,
    @Default('') String phone,

    /// "Outro país": the phone with its country code.
    @Default(false) bool foreign,
    ValidationReason? nameError,
    ValidationReason? phoneError,
    @Default(false) bool submitting,

    /// The phone is already in a record of the salon ("Já existe uma ficha
    /// com este celular").
    ClientChoice? existing,
    AppFailure? createFailure,

    /// The record chosen or made, for the booking to take (once).
    ClientChoice? chosen,
  }) = _ClientPickerState;
}

/// The step of the client (US-080, US-081). The list comes from the
/// salon's records only, the most recent visit first; a search of 2 letters
/// or more asks the database (FR-015). "Cliente nova" checks the name and
/// the phone, keeps what she typed after an error, and offers the record
/// that already has the phone (FR-006). Never says whether someone has an
/// account beyond "Tem o app" (choice 5).
class ClientPickerViewModel extends Cubit<ClientPickerState> {
  ClientPickerViewModel(
    this._clients,
    this._createOrFind, {
    required this.establishmentId,
    this.debounce = const Duration(milliseconds: 300),
  }) : super(const ClientPickerState());

  final ClientsRepository _clients;
  final CreateOrFindClient _createOrFind;
  final String establishmentId;

  /// The wait after the last letter before searching.
  final Duration debounce;

  Timer? _timer;
  int _generation = 0;

  /// The most recent clients.
  Future<void> open() => _search('');

  /// What she types in the search.
  void search(String query) {
    _timer?.cancel();
    final previous = state.query.trim();
    emit(state.copyWith(query: query));
    final now = query.trim();
    if (now.length < 2 && previous.length < 2) return;
    _timer = Timer(debounce, () => unawaited(_search(now)));
  }

  /// Searches again after a failure ("Tentar de novo").
  Future<void> retry() => _search(state.query.trim());

  Future<void> _search(String query) async {
    final generation = ++_generation;
    emit(state.copyWith(status: ClientSearchStatus.loading, failure: null));
    final result = await _clients.list(
      establishmentId,
      query: query.length >= 2 ? query : null,
    );
    if (isClosed || generation != _generation) return;
    emit(switch (result) {
      Success(:final value) => state.copyWith(
        status: value.items.isEmpty
            ? ClientSearchStatus.empty
            : ClientSearchStatus.success,
        results: value.items,
      ),
      Failure(:final failure) => state.copyWith(
        status: ClientSearchStatus.failure,
        failure: failure,
      ),
    });
  }

  /// A client of the list.
  void choose(SalonClient client) => emit(
    state.copyWith(
      chosen: ClientChoice(
        contact: ClientContact(
          id: client.id,
          name: client.name,
          whatsappE164: client.whatsappE164,
          hasApp: client.hasApp,
        ),
        existing: true,
      ),
    ),
  );

  /// The booking took the record.
  void taken() => emit(state.copyWith(chosen: null));

  /// Opens "Cliente nova", with the search as the name or the phone.
  void startNew() {
    final query = state.query.trim();
    final digits = query.replaceAll(RegExp(r'[\s().\-+]'), '');
    final isPhone = digits.isNotEmpty && int.tryParse(digits) != null;
    emit(
      state.copyWith(
        creating: true,
        name: state.name.isEmpty && !isPhone ? query : state.name,
        phone: state.phone.isEmpty && isPhone ? query : state.phone,
      ),
    );
  }

  /// Closes "Cliente nova"; what she typed stays for later.
  void cancelNew() {
    if (state.submitting) return;
    emit(state.copyWith(creating: false, existing: null, createFailure: null));
  }

  void editName(String name) {
    if (state.submitting) return;
    emit(state.copyWith(name: name, nameError: null, createFailure: null));
  }

  void editPhone(String phone) {
    if (state.submitting) return;
    emit(
      state.copyWith(
        phone: phone,
        phoneError: null,
        existing: null,
        createFailure: null,
      ),
    );
  }

  void setForeign({required bool foreign}) {
    if (state.submitting) return;
    emit(state.copyWith(foreign: foreign, phoneError: null, existing: null));
  }

  /// Makes the record (or finds the one with the phone). A second tap
  /// while it sends does nothing.
  Future<void> create() async {
    if (state.submitting) return;
    emit(
      state.copyWith(
        submitting: true,
        nameError: null,
        phoneError: null,
        createFailure: null,
        existing: null,
      ),
    );
    final result = await _createOrFind(
      establishmentId: establishmentId,
      name: state.name,
      phone: state.phone,
      foreign: state.foreign,
    );
    if (isClosed) return;
    final next = state.copyWith(submitting: false);
    emit(switch (result) {
      Success(:final value) when value.existing => next.copyWith(
        existing: value,
      ),
      Success(:final value) => next.copyWith(chosen: value, creating: false),
      Failure(
        failure: ValidationFailure(
          field: ClientContactInput.nameField,
          :final reason,
        ),
      ) =>
        next.copyWith(nameError: reason),
      Failure(failure: ValidationFailure(:final reason)) => next.copyWith(
        phoneError: reason,
      ),
      Failure(
        failure: ConflictFailure(code: ConflictCodes.invalidClientName),
      ) =>
        next.copyWith(nameError: ValidationReason.invalidFormat),
      Failure(failure: ConflictFailure(code: ConflictCodes.invalidPhone)) =>
        next.copyWith(phoneError: ValidationReason.invalidFormat),
      Failure(:final failure) => next.copyWith(createFailure: failure),
    });
  }

  /// "Usar esta ficha": the record that already has the phone.
  void useExisting() {
    final existing = state.existing;
    if (existing == null) return;
    emit(state.copyWith(chosen: existing, existing: null, creating: false));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
