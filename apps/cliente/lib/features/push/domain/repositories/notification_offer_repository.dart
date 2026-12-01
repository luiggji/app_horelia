import 'package:horelia_cliente/features/push/domain/entities/notification_offer.dart';
import 'package:horelia_core/horelia_core.dart';

/// What the account signed in answered to the offer of notifications on
/// this phone (research R9). A guest gets `UnauthenticatedFailure`.
abstract interface class NotificationOfferRepository {
  /// The answer so far; `never` when there is none.
  Future<Result<NotificationOffer>> current();

  /// Keeps [offer] as the answer of the account on this phone.
  Future<Result<void>> save(NotificationOffer offer);
}
