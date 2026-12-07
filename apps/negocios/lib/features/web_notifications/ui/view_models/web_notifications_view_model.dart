import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/web_notifications/domain/entities/web_push.dart';
import 'package:horelia_negocios/features/web_notifications/domain/repositories/web_push_repository.dart';
import 'package:horelia_negocios/features/web_notifications/ui/view_models/web_notifications_state.dart';

/// NGW-37: turns the notices of this browser on and off. The browser asks
/// only after "Ligar" (never alone), and a refusal is never asked again.
class WebNotificationsViewModel extends Cubit<WebNotificationsState> {
  WebNotificationsViewModel(this._repository, {this._onEnabled})
    : super(const WebNotificationsState.loading());

  final WebPushRepository _repository;
  final void Function()? _onEnabled;

  WebPushStatus? get _status => switch (state) {
    WebNotificationsReady(:final status) => status,
    WebNotificationsLoading() => null,
  };

  bool get _busy => switch (state) {
    WebNotificationsReady(:final busy) => busy,
    WebNotificationsLoading() => false,
  };

  Future<void> load() async {
    final status = await _repository.status();
    if (!isClosed) emit(WebNotificationsState.ready(status));
  }

  /// "Ligar".
  Future<void> enable() => _run(_repository.enable, enabling: true);

  /// The switch off.
  Future<void> disable() => _run(_repository.disable);

  Future<void> _run(
    Future<Result<WebPushStatus>> Function() action, {
    bool enabling = false,
  }) async {
    final status = _status;
    if (status == null || _busy) return;
    emit(WebNotificationsState.ready(status, busy: true));
    final result = await action();
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        if (enabling && value == WebPushStatus.on) _onEnabled?.call();
        emit(WebNotificationsState.ready(value));
      case Failure(:final failure):
        emit(WebNotificationsState.ready(status, failure: failure));
    }
  }
}
