import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'waitlist_offer.freezed.dart';

/// The time that opened on the waitlist, as "Quero a vaga" reads it (CLI-51,
/// spec 005): what she asked for, to open the booking already on the day.
@freezed
sealed class WaitlistOffer with _$WaitlistOffer {
  /// Still open: the booking opens on [day] with the same services.
  const factory WaitlistOffer.open({
    /// The place, as in `/places/<slug>`.
    required String slug,

    /// One `ServiceChoice.code` for each service she asked for.
    required List<String> serviceCodes,

    /// The day, at its first instant in the time zone of the place.
    required ZonedDateTime day,

    /// Who she was waiting for; null when anyone of the place would do.
    String? professionalId,
  }) = WaitlistOfferOpen;

  /// Her entry is over or she left it: the time is not hers to take.
  const factory WaitlistOffer.expired() = WaitlistOfferExpired;
}
