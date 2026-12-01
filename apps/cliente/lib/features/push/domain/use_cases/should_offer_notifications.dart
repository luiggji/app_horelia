import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/push/domain/entities/notification_offer.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_permission.dart';
import 'package:horelia_cliente/features/push/domain/repositories/notification_offer_repository.dart';
import 'package:horelia_cliente/features/push/domain/repositories/push_repository.dart';

/// Whether the offer of notifications (CLI-06) shows at [OfferMoment]
/// (FR-013, Q2, P1, research R9): the phone has never asked (Android 13 or
/// newer, push in the build), Horélia turned push on, and the account did
/// not answer enough on this phone. At the sign-up and right after signing
/// in, only when the entry flow has nothing under it and she never
/// answered; on "Horário marcado", when she never answered or said "Agora
/// não" once. Anything unknown is no.
class ShouldOfferNotifications {
  const ShouldOfferNotifications(this._push, this._offers, this._notifications);

  final PushRepository _push;
  final NotificationOfferRepository _offers;
  final NotificationsRepository _notifications;

  Future<bool> call(OfferMoment moment, {bool entryHasCaller = false}) async {
    if (moment != OfferMoment.booked && entryHasCaller) return false;
    final (permission, offer, channels) = await (
      _push.permission(),
      _offers.current(),
      _notifications.activeChannels(),
    ).wait;
    if (permission.valueOrNull != PushPermission.notAsked) return false;
    if (channels.valueOrNull?.push != true) return false;
    return switch ((moment, offer.valueOrNull)) {
      (_, NotificationOffer.never) => true,
      (OfferMoment.booked, NotificationOffer.laterAtSignUp) => true,
      _ => false,
    };
  }
}
