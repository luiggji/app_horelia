import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/clients/domain/repositories/clients_repository.dart';

part 'erase_client_view_model.freezed.dart';

/// "Apagar dados da cliente" (NGW-27).
@freezed
sealed class EraseClientState with _$EraseClientState {
  const factory EraseClientState.idle() = EraseIdle;

  const factory EraseClientState.sending() = EraseSending;

  /// Erased; [cancelled] appointments still to come were cancelled.
  const factory EraseClientState.done(int cancelled) = EraseDone;

  const factory EraseClientState.failure(AppFailure failure) = EraseFailure;
}

/// Erases the data of a record without the app (US-087, FR-021, owner):
/// the name, the phone and the note go, the appointments still to come are
/// cancelled and the attended ones stay in the numbers without a name.
class EraseClientViewModel extends Cubit<EraseClientState> {
  EraseClientViewModel(this._repository, {required this.clientId})
    : super(const EraseClientState.idle());

  final ClientsRepository _repository;
  final String clientId;

  /// A second tap while it sends does nothing.
  Future<void> erase() async {
    if (state is EraseSending) return;
    emit(const EraseClientState.sending());
    final result = await _repository.erase(clientId);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => EraseClientState.done(value),
      Failure(:final failure) => EraseClientState.failure(failure),
    });
  }

  void reset() {
    if (state is! EraseSending) emit(const EraseClientState.idle());
  }
}
