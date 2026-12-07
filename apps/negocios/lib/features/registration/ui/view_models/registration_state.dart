import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/registration/domain/entities/salon_registration.dart';

part 'registration_state.freezed.dart';

/// What NGW-34 is sending.
enum RegistrationAction { none, saving, listing }

/// NGW-34, the registration data of the salon.
@freezed
sealed class RegistrationState with _$RegistrationState {
  const factory RegistrationState.loading() = RegistrationLoading;

  /// The data her role may read. [refusal]: the last save or "Aparecer na
  /// busca" failed, [field] the field it points at; [saved]: the last save
  /// went through.
  const factory RegistrationState.ready(
    SalonRegistration registration, {
    @Default(RegistrationAction.none) RegistrationAction action,
    AppFailure? refusal,
    RegistrationField? field,
    @Default(false) bool saved,
  }) = RegistrationReady;

  /// The professional: the data are only the owner's (FR-056).
  const factory RegistrationState.ownerOnly() = RegistrationOwnerOnly;

  const factory RegistrationState.failure(AppFailure failure) =
      RegistrationFailure;
}
