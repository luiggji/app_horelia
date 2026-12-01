import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/push/domain/entities/notification_offer.dart';
import 'package:horelia_cliente/features/push/domain/repositories/notification_offer_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// The answer to the offer in the demonstration, in memory.
class DemoOfferMemory {
  NotificationOffer offer = NotificationOffer.never;
}

/// [NotificationOfferRepository] of the demonstration: one answer, in
/// memory, only with an account.
class DemoNotificationOfferRepository implements NotificationOfferRepository {
  DemoNotificationOfferRepository(this._demo);

  final DemoController _demo;

  DemoOfferMemory get _memory => _demo.memory(DemoOfferMemory.new);

  bool get _signedIn => _demo.session.value == DemoSession.signedIn;

  @override
  Future<Result<NotificationOffer>> current() async => _signedIn
      ? Success(_memory.offer)
      : const Failure(UnauthenticatedFailure());

  @override
  Future<Result<void>> save(NotificationOffer offer) async {
    if (!_signedIn) return const Failure(UnauthenticatedFailure());
    _memory.offer = offer;
    return const Success(null);
  }

  @override
  Future<Result<void>> forget() async {
    _memory.offer = NotificationOffer.never;
    return const Success(null);
  }
}
