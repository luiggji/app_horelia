import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/web_notifications/domain/entities/web_push.dart';

part 'web_notifications_state.freezed.dart';

/// NGW-37, the notices of this browser.
@freezed
sealed class WebNotificationsState with _$WebNotificationsState {
  const factory WebNotificationsState.loading() = WebNotificationsLoading;

  /// [busy] while the browser answers: the switch stays locked (rule 13).
  const factory WebNotificationsState.ready(
    WebPushStatus status, {
    @Default(false) bool busy,
    AppFailure? failure,
  }) = WebNotificationsReady;
}
