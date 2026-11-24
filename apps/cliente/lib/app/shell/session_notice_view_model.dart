import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';

part 'session_notice_view_model.freezed.dart';

@freezed
sealed class SessionNoticeState with _$SessionNoticeState {
  /// Nothing to say.
  const factory SessionNoticeState.idle() = SessionNoticeIdle;

  /// The server ended the session: the notice shows, once (FR-024).
  const factory SessionNoticeState.ended() = SessionNoticeEnded;
}

/// The notice "A sua sessão terminou" of the shell (spec 003, FR-024): each
/// session the server ended is told once, wherever she is, and the app goes
/// on as a guest.
class SessionNoticeViewModel extends Cubit<SessionNoticeState> {
  SessionNoticeViewModel(AuthRepository auth)
    : super(const SessionNoticeState.idle()) {
    _ended = auth.sessionEnded().listen(
      (_) => emit(const SessionNoticeState.ended()),
    );
  }

  late final StreamSubscription<void> _ended;

  /// The notice was shown.
  void shown() {
    if (state is SessionNoticeEnded) emit(const SessionNoticeState.idle());
  }

  @override
  Future<void> close() async {
    unawaited(_ended.cancel());
    await super.close();
  }
}
