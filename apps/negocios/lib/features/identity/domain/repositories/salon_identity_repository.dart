import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/identity/domain/entities/salon_identity.dart';

/// The identity of a salon (spec 009, US-095; contracts/rpc.md). A refusal
/// comes as `ConflictFailure(code, detail)`.
abstract interface class SalonIdentityRepository {
  /// The identity with the logo, the cover and the gallery
  /// (`get_salon_identity`). Not hers: `NotFoundFailure`.
  Future<Result<SalonIdentity>> load(String establishmentId);

  /// Saves the text and the color (the update of `establishments`); logo
  /// and cover go as photos (`CatalogPhotosRepository`).
  Future<Result<void>> save(String establishmentId, IdentityDraft draft);

  /// Whether [color] gives reading and, when not, the darker tone that
  /// does (`suggest_accent_color`).
  Future<Result<ColorSuggestion>> suggestColor(String color);
}
