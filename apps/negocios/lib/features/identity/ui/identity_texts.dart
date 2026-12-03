import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/l10n/salon_refusals.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:horelia_negocios/features/identity/domain/entities/salon_identity.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';

/// The words of NGW-14 and NGW-15.
extension IdentityTexts on AppLocalizations {
  String amenityLabel(Amenity amenity) => switch (amenity) {
    Amenity.wifi => amenityWifi,
    Amenity.coffee => amenityCoffee,
    Amenity.parking => amenityParking,
    Amenity.accessible => amenityAccessible,
    Amenity.kidsArea => amenityKidsArea,
    Amenity.privateRoom => amenityPrivateRoom,
  };

  String paymentLabel(PaymentMethod method) => switch (method) {
    PaymentMethod.pix => paymentPix,
    PaymentMethod.card => paymentCard,
    PaymentMethod.cash => paymentCash,
  };

  /// The line under a field of NGW-14 that [code] points at.
  String identityFieldLine(IdentityField field, String code) => switch (code) {
    ConflictCodes.textTooLong => identityTooLong(switch (field) {
      IdentityField.tagline => IdentityLimits.tagline,
      IdentityField.initials => IdentityLimits.initials,
      IdentityField.description => IdentityLimits.description,
      IdentityField.instagram ||
      IdentityField.color => IdentityLimits.instagram,
    }),
    PhotoCodes.invalidAccentColor => identityColorRefused,
    PhotoCodes.invalidInstagram => identityInstagramRefused,
    PhotoCodes.invalidInitials => identityInitialsRefused,
    PhotoCodes.invalidTagline => identityTaglineRefused,
    PhotoCodes.invalidDescription => identityDescriptionRefused,
    _ => salonRefusalLine(this, ConflictFailure(code: code)),
  };

  /// One line for a refusal or a failure of a photo.
  String photoRefusalLine(AppFailure failure, PhotoLimits limits) {
    if (failure is! ConflictFailure) return salonRefusalLine(this, failure);
    return switch (failure.code) {
      PhotoCodes.formatNotAccepted => photoRefusalFormat,
      PhotoCodes.tooLarge => photoRefusalTooLarge,
      PhotoCodes.limitReached when failure.detail == 'portfolio' =>
        photoRefusalLimitPortfolio(limits.portfolio),
      PhotoCodes.limitReached => photoRefusalLimitGallery(limits.gallery),
      PhotoCodes.authorizationRequired => photoAuthorizationNeeded,
      PhotoCodes.portfolioServiceRequired ||
      PhotoCodes.portfolioServiceNotDone => photoRefusalPortfolioService,
      PhotoCodes.titleRequired => photoRefusalTitle,
      ConflictCodes.takenDown => photoRefusalTakenDown,
      PhotoCodes.invalidMediaPath => photoRefusalMedia,
      _ => salonRefusalLine(this, failure),
    };
  }
}

/// "3,2 MB", "480 KB".
String fileSizeText(int bytes) {
  if (bytes >= 1024 * 1024) {
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1).replaceAll('.', ',')} MB';
  }
  return '${(bytes / 1024).ceil()} KB';
}
