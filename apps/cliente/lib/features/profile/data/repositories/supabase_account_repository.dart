import 'package:horelia_cliente/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:horelia_cliente/features/auth/data/repositories/supabase_profile_repository.dart';
import 'package:horelia_cliente/features/auth/data/services/profile_service.dart';
import 'package:horelia_cliente/features/auth/data/services/supabase_auth_service.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_cliente/features/profile/data/mappers/account_mapper.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';

/// [AccountRepository] on Supabase (spec 003): her line of `profiles`, the
/// identities of Auth and the account functions. A guest, or an account
/// with the sign-up still open, gets `UnauthenticatedFailure`.
class SupabaseAccountRepository implements AccountRepository {
  SupabaseAccountRepository({
    required this._auth,
    required this._session,
    required this._profiles,
  });

  final SupabaseAuthService _auth;
  final SupabaseAuthRepository _session;
  final ProfileService _profiles;

  Future<Result<T>> _failed<T>(AppFailure failure) async {
    await _session.endIfRefused(failure);
    return Failure(failure);
  }

  @override
  Future<Result<Account>> getAccount() async {
    final user = _auth.currentUser;
    if (user == null) return const Failure(UnauthenticatedFailure());
    final row = await guardSupabase(() => _profiles.readOwn(user.id));
    switch (row) {
      case Success(:final value):
        final account = AccountMapper.toAccount(value, user);
        if (account == null) return const Failure(UnauthenticatedFailure());
        _session.profileChanged(
          ClientProfile(name: account.name, phone: account.phone),
        );
        return Success(account);
      case Failure(:final failure):
        return await _failed(failure);
    }
  }

  @override
  Future<Result<Account>> updateAccount({
    required PersonName name,
    required BrazilianMobilePhone phone,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return const Failure(UnauthenticatedFailure());
    final saved = await guardSupabase(
      () => _profiles.updateOwn(
        user.id,
        fullName: name.value,
        phoneE164: phone.e164,
      ),
    );
    switch (saved) {
      case Success(:final value):
        final account = AccountMapper.toAccount(value, user);
        if (account == null) {
          return const Failure(ServerFailure(code: 'profile_not_saved'));
        }
        _session.profileChanged(ClientProfile(name: name, phone: phone));
        return Success(account);
      case Failure(:final failure):
        final field = SupabaseProfileRepository.fieldFailure(failure);
        if (field != null) return Failure(field);
        return await _failed(failure);
    }
  }

  @override
  Future<Result<AccountDeletionSummary>> deletionSummary() async {
    final user = _auth.currentUser;
    if (user == null) return const Failure(UnauthenticatedFailure());
    final summary = await guardSupabase(
      () async => AccountMapper.deletionSummaryOf(
        await _profiles.accountDeletionSummary(),
        email: user.email ?? '',
      ),
    );
    return switch (summary) {
      Success() => summary,
      Failure(:final failure) => await _failed(failure),
    };
  }

  @override
  Future<Result<void>> requestDeletionCode() async {
    final email = _auth.currentUser?.email;
    if (email == null) return const Failure(UnauthenticatedFailure());
    final sent = await guardSupabase(
      () => _auth.sendEmailCode(email, createUser: false),
    );
    return switch (sent) {
      Success() => sent,
      Failure(:final failure) => await _failed(failure),
    };
  }

  @override
  Future<Result<DataCopyRequest>> requestDataCopy() async {
    if (_auth.currentUser == null) {
      return const Failure(UnauthenticatedFailure());
    }
    final request = await guardSupabase(
      () async =>
          AccountMapper.dataCopyRequestOf(await _profiles.requestDataCopy()),
    );
    return switch (request) {
      Success() => request,
      Failure(:final failure) => await _failed(failure),
    };
  }

  @override
  Future<Result<AccountDeletion>> deleteAccount({required String code}) async {
    final email = _auth.currentUser?.email;
    if (email == null) return const Failure(UnauthenticatedFailure());
    // The code proves it is her, now: the session gets a fresh e-mail code
    // in its `amr`, which `delete_my_account` asks for (research R2).
    final checked = await guardSupabase(
      () => _auth.verifyEmailCode(email: email, code: code),
    );
    if (checked case Failure(:final failure)) return Failure(failure);
    final deleted = await guardSupabase(_profiles.deleteMyAccount);
    switch (deleted) {
      case Success():
        await _session.accountDeleted();
        return const Success(AccountDeletion.deleted);
      case Failure(:final failure):
        // Nothing was deleted: the session she just confirmed stays.
        if (failure is ConflictFailure &&
            failure.code != ConflictCodes.accountDeleted) {
          return Failure(failure);
        }
        return await _failed(failure);
    }
  }
}
