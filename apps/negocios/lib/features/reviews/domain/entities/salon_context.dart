import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/place_review_stats.dart';

part 'salon_context.freezed.dart';

/// São Paulo time: only while the salon's own zone is unknown (it has no
/// public place and its agenda could not be read). Every launch city of
/// the beta is in it.
final EstablishmentTimeZone fallbackSalonZone = EstablishmentTimeZone.saoPaulo;

/// What NGW-05 shows around the reviews: the salon (name and color), its
/// time zone and the public numbers of its rating.
@freezed
abstract class SalonContext with _$SalonContext {
  const factory SalonContext({
    required EstablishmentTimeZone zone,
    MyEstablishment? salon,
    PlaceReviewStats? stats,
  }) = _SalonContext;
}
