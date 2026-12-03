import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/identity/domain/entities/salon_identity.dart';

part 'identity_state.freezed.dart';

/// What NGW-14 holds: the identity as saved, what she typed and what the
/// database said of the color chosen.
@freezed
abstract class IdentityForm with _$IdentityForm {
  const factory IdentityForm({
    required SalonIdentity identity,
    required IdentityDraft draft,

    /// What `suggest_accent_color` said of `draft.accentColor`; null while
    /// it is asked or for the color saved.
    ColorSuggestion? color,
    @Default(false) bool colorChecking,
  }) = _IdentityForm;

  const IdentityForm._();

  factory IdentityForm.of(SalonIdentity identity) =>
      IdentityForm(identity: identity, draft: identity.saved);

  bool get canEdit => identity.canEdit;

  bool get dirty => draft != identity.saved;

  /// The color chosen gives no reading: the screen shows the tone
  /// suggested and saving waits.
  bool get colorUnreadable =>
      color != null &&
      !color!.valid &&
      color!.chosen == draft.accentColor?.toUpperCase();
}

/// NGW-14, the identity and the public profile.
@freezed
sealed class IdentityState with _$IdentityState {
  const factory IdentityState.loading() = IdentityLoading;

  const factory IdentityState.failure(AppFailure failure) = IdentityFailure;

  /// Editing. [errors]: the fields a refusal or a limit points at, with the
  /// code; [failure]: the last action failed, with everything typed kept;
  /// [saved]: the last save worked (said once).
  const factory IdentityState.editing(
    IdentityForm form, {
    @Default({}) Map<IdentityField, String> errors,
    AppFailure? failure,
    @Default(false) bool saved,
  }) = IdentityEditing;

  /// Saving: locked (rule 13).
  const factory IdentityState.saving(IdentityForm form) = IdentitySaving;
}
