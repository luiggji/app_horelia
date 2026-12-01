import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/permissions_repository.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_state.dart';
import 'package:horelia_cliente/features/push/domain/entities/notification_offer.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/answer_notification_offer.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/should_offer_notifications.dart';

/// One permission screen of CLI-06, and the offer of notifications under
/// "Horário marcado" (CLI-35). Whatever the answer (or a failure), the flow
/// goes on: the app works without the permission.
///
/// The notifications follow spec 006: they are offered only when
/// [ShouldOfferNotifications] says so at [moment], the phone asks only after
/// "Ativar notificações", and the answer is kept for the account on this
/// phone ([AnswerNotificationOffer]).
class PermissionViewModel extends Cubit<PermissionState> {
  PermissionViewModel(
    this._permissions, {
    required this.kind,
    this.moment = OfferMoment.signUp,
    this._shouldOffer,
    this._answer,
    this._analytics = const DisabledAnalytics(),
  }) : super(const PermissionState.initial());

  final PermissionsRepository _permissions;
  final ShouldOfferNotifications? _shouldOffer;
  final AnswerNotificationOffer? _answer;
  final Analytics _analytics;

  /// Which permission this screen asks.
  final PermissionKind kind;

  /// Where the offer of notifications shows.
  final OfferMoment moment;

  bool get _offersNotifications =>
      kind == PermissionKind.notifications &&
      _shouldOffer != null &&
      _answer != null;

  /// "Ativar": asks the phone once; more taps while it asks do nothing.
  Future<void> allow() async {
    if (state is PermissionLoading || state is PermissionSuccess) return;
    emit(const PermissionState.loading());
    final answer = _answer;
    if (_offersNotifications && answer != null) {
      _track(await answer.allow());
    } else {
      await _permissions.request(kind);
    }
    if (!isClosed) emit(const PermissionState.success());
  }

  /// "Agora não": kept, without asking the phone (FR-014).
  void skip() {
    if (state is PermissionLoading || state is PermissionSuccess) return;
    final answer = _answer;
    if (_offersNotifications && answer != null) {
      unawaited(answer.later(moment).then(_track));
    } else {
      unawaited(_permissions.decline(kind));
    }
    emit(const PermissionState.success());
  }

  /// Offers the notifications only when they should show (FR-013): when
  /// not, it is done at once. [entryHasCaller] says the entry flow was
  /// opened over another screen.
  Future<void> check({bool entryHasCaller = false}) async {
    final shouldOffer = _shouldOffer;
    if (!_offersNotifications || shouldOffer == null) return;
    emit(const PermissionState.checking());
    final offer = await shouldOffer(moment, entryHasCaller: entryHasCaller);
    if (isClosed) return;
    emit(
      offer ? const PermissionState.initial() : const PermissionState.success(),
    );
  }

  void _track(OfferAnswer answer) => unawaited(
    _analytics.track(
      'notification_permission_answered',
      properties: {
        'moment': switch (moment) {
          OfferMoment.signUp => 'sign_up',
          OfferMoment.signIn => 'sign_in',
          OfferMoment.booked => 'booked',
        },
        'answer': answer.name,
      },
    ),
  );
}
