import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/shell/session_notice_host.dart';
import 'package:horelia_cliente/app/shell/session_notice_view_model.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/pump_app.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockAuthRepository auth;
  late StreamController<void> ended;

  setUp(() {
    auth = _MockAuthRepository();
    ended = StreamController<void>.broadcast();
    when(() => auth.sessionEnded()).thenAnswer((_) => ended.stream);
  });

  tearDown(() async {
    await ended.close();
    await getIt.reset();
  });

  group('SessionNoticeViewModel', () {
    blocTest<SessionNoticeViewModel, SessionNoticeState>(
      'tells each ended session, until it was shown',
      build: () => SessionNoticeViewModel(auth),
      act: (viewModel) async {
        ended.add(null);
        await pumpEventQueue();
        viewModel
          ..shown()
          ..shown();
        ended.add(null);
        await pumpEventQueue();
      },
      expect: () => const [
        SessionNoticeState.ended(),
        SessionNoticeState.idle(),
        SessionNoticeState.ended(),
      ],
    );

    test('starts idle', () async {
      final viewModel = SessionNoticeViewModel(auth);
      addTearDown(viewModel.close);

      expect(viewModel.state, const SessionNoticeState.idle());
    });
  });

  testWidgets('the shell shows the notice once over the screen', (
    tester,
  ) async {
    getIt.registerFactory<SessionNoticeViewModel>(
      () => SessionNoticeViewModel(auth),
    );
    await tester.pumpApp(
      const SessionNoticeHost(child: Scaffold(body: Text('tela'))),
    );

    ended.add(null);
    await tester.pump();
    await tester.pump();

    expect(find.text(l10n.sessionEndedNotice), findsOneWidget);
    expect(find.text('tela'), findsOneWidget);
    // Shown once: nothing new while the session stays ended.
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(l10n.sessionEndedNotice), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });
}
