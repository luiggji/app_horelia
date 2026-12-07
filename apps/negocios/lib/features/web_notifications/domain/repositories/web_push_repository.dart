import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/web_notifications/domain/entities/web_push.dart';

/// The notices of this browser (spec 010, US-107): the browser holds the
/// permission and the subscription, the database who receives what.
abstract interface class WebPushRepository {
  /// Off while the public VAPID key is empty: the screen hides.
  bool get available;

  Future<WebPushStatus> status();

  /// Asks the browser when it was never asked, subscribes this browser and
  /// registers it; the status after it (a refusal is `denied`).
  Future<Result<WebPushStatus>> enable();

  /// Unsubscribes this browser and forgets it in the database.
  Future<Result<WebPushStatus>> disable();

  /// Before signing out: this browser stops receiving (FR-046). Never
  /// fails the sign out.
  Future<void> beforeSignOut();

  /// Answers the service worker whether a visible window already shows the
  /// salon (no second notice for the same thing).
  void answerShowing(bool Function(String establishmentId) showing);
}
