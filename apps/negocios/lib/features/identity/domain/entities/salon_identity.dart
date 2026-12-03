import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';

part 'salon_identity.freezed.dart';

/// The comforts of the salon (spec 004, `amenity`).
enum Amenity {
  wifi('wifi'),
  coffee('coffee'),
  parking('parking'),
  accessible('accessible'),
  kidsArea('kids_area'),
  privateRoom('private_room');

  Amenity(this.key);

  final String key;

  static Amenity? byKey(String? key) {
    for (final amenity in values) {
      if (amenity.key == key) return amenity;
    }
    return null;
  }
}

/// How the client pays at the salon (spec 004, `payment_method`).
enum PaymentMethod {
  pix('pix'),
  card('card'),
  cash('cash');

  PaymentMethod(this.key);

  final String key;

  static PaymentMethod? byKey(String? key) {
    for (final method in values) {
      if (method.key == key) return method;
    }
    return null;
  }
}

/// The limits of the texts, the same the database checks (specs 001 and
/// 004); the screen counts with them before saving.
abstract final class IdentityLimits {
  static const int tagline = 80;
  static const int initials = 3;
  static const int description = 300;
  static const int instagram = 30;
}

/// What NGW-14 changes, as typed (`establishments`: text and color).
@freezed
abstract class IdentityDraft with _$IdentityDraft {
  const factory IdentityDraft({
    /// `#RRGGBB`, upper case.
    String? accentColor,
    @Default('') String tagline,
    @Default('') String initials,
    @Default('') String description,
    @Default('') String instagramHandle,
    @Default({}) Set<Amenity> amenities,
    @Default({}) Set<PaymentMethod> paymentMethods,
  }) = _IdentityDraft;

  const IdentityDraft._();

  /// Characters of the phrase still free; below zero it is too long.
  int get taglineLeft => IdentityLimits.tagline - tagline.trim().length;

  /// The fields over their limit, told before saving (the database still
  /// refuses).
  Set<IdentityField> get tooLong => {
    if (taglineLeft < 0) IdentityField.tagline,
    if (initials.trim().length > IdentityLimits.initials)
      IdentityField.initials,
    if (description.trim().length > IdentityLimits.description)
      IdentityField.description,
    if (instagramHandle.trim().replaceFirst('@', '').length >
        IdentityLimits.instagram)
      IdentityField.instagram,
  };
}

/// The fields of NGW-14 a refusal can point at.
enum IdentityField { color, tagline, initials, description, instagram }

/// The identity of a salon (`get_salon_identity`).
@freezed
abstract class SalonIdentity with _$SalonIdentity {
  const factory SalonIdentity({
    required bool canEdit,
    required String name,
    required IdentityDraft saved,

    /// The initials the database would use when hers are blank.
    String? suggestedInitials,
    CatalogPhoto? logo,
    CatalogPhoto? cover,
    @Default([]) List<CatalogPhoto> gallery,
    @Default(PhotoLimits()) PhotoLimits limits,
  }) = _SalonIdentity;

  const SalonIdentity._();

  /// The initials shown when there is no logo.
  String get shownInitials {
    final mine = saved.initials.trim();
    return mine.isNotEmpty ? mine : (suggestedInitials ?? '');
  }
}

/// What `suggest_accent_color` says of a color: whether it gives reading
/// on the light background and, when not, the darker tone that does. The
/// rule stays in the database (FR-035).
@freezed
abstract class ColorSuggestion with _$ColorSuggestion {
  const factory ColorSuggestion({
    required String chosen,
    required bool valid,
    String? suggested,
  }) = _ColorSuggestion;
}
