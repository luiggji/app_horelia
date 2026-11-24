import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/account_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// Meus dados (CLI-61): the name and the mobile number can be changed; the
/// e-mail and the ways of signing in are only shown.
class AccountViewModel extends Cubit<AccountState> {
  AccountViewModel(this._accounts) : super(const AccountState.initial());

  final AccountRepository _accounts;

  /// Loads the account, also to try again.
  Future<void> load() async {
    emit(const AccountState.loading());
    final result = await _accounts.getAccount();
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => AccountState.form(value),
      Failure(:final failure) => AccountState.failure(failure),
    });
  }

  /// Validates and saves the name and the mobile number.
  Future<void> submit({required String name, required String phone}) async {
    final current = state;
    if (current is! AccountForm || current.saving) return;
    final parsedName = PersonName.parse(name);
    final parsedPhone = BrazilianMobilePhone.parse(phone);
    ValidationReason? reasonOf<T>(Result<T> result) => switch (result) {
      Failure(failure: ValidationFailure(:final reason)) => reason,
      _ => null,
    };
    if (parsedName case Success(value: final validName)) {
      if (parsedPhone case Success(value: final validPhone)) {
        emit(AccountState.form(current.account, saving: true));
        final result = await _accounts.updateAccount(
          name: validName,
          phone: validPhone,
        );
        if (isClosed) return;
        emit(switch (result) {
          Success(:final value) => AccountState.saved(value),
          // The database refused the name or the mobile: the error goes to
          // its field and what she typed stays (FR-036).
          Failure(
            failure: ValidationFailure(field: PersonName.field, :final reason),
          ) =>
            AccountState.form(current.account, nameError: reason),
          Failure(
            failure: ValidationFailure(
              field: BrazilianMobilePhone.field,
              :final reason,
            ),
          ) =>
            AccountState.form(current.account, phoneError: reason),
          Failure(:final failure) => AccountState.form(
            current.account,
            saveFailure: failure,
          ),
        });
        return;
      }
    }
    emit(
      AccountState.form(
        current.account,
        nameError: reasonOf(parsedName),
        phoneError: reasonOf(parsedPhone),
      ),
    );
  }
}
