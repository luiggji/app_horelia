import 'package:horelia_cliente/features/push/domain/entities/notification_offer.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_permission.dart';
import 'package:horelia_cliente/features/push/domain/repositories/notification_offer_repository.dart';
import 'package:horelia_cliente/features/push/domain/repositories/push_repository.dart';

/// What the client answered to the offer of notifications at
/// [OfferMoment], kept for the account on this phone (research R9).
class AnswerNotificationOffer {
  const AnswerNotificationOffer(this._push, this._offers);

  final PushRepository _push;
  final NotificationOfferRepository _offers;

  /// "Ativar notificações": the phone asks (FR-014). Allowed, this phone is
  /// registered for the account; a registration that fails keeps the
  /// permission and tries again at the next opening. Denied, the offer
  /// never shows again.
  Future<OfferAnswer> allow() async {
    final permission = (await _push.requestPermission()).valueOrNull;
    final granted = permission == PushPermission.granted;
    await _offers.save(
      granted ? NotificationOffer.granted : NotificationOffer.deniedBySystem,
    );
    if (granted) await _push.syncDevice();
    return granted ? OfferAnswer.granted : OfferAnswer.denied;
  }

  /// "Agora não", without asking the phone: once more on "Horário marcado"
  /// after the sign-up or the sign-in, never after that.
  Future<OfferAnswer> later(OfferMoment moment) async {
    await _offers.save(switch (moment) {
      OfferMoment.signUp ||
      OfferMoment.signIn => NotificationOffer.laterAtSignUp,
      OfferMoment.booked => NotificationOffer.laterTwice,
    });
    return OfferAnswer.later;
  }
}
