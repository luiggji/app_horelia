import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/session/ended_session_notice.dart';
import 'package:horelia_negocios/features/access/ui/view_models/sign_in_state.dart';
import 'package:horelia_negocios/features/access/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_negocios/features/access/ui/views/sign_in_view.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_app.dart';

/// A member whose account was refused by the server (deleted elsewhere):
/// the sign-in says once that the session ended (spec 003, FR-024).
void main() {
  late MockAuthRepository auth;
  late StreamController<void> ended;
  late EndedSessionNotice notice;

  setUp(() {
    ended = StreamController<void>.broadcast();
    auth = signedInAuth();
    when(auth.sessionEnded).thenAnswer((_) => ended.stream);
    notice = EndedSessionNotice(auth);
  });

  tearDown(() async {
    notice.dispose();
    await ended.close();
  });

  group('EndedSessionNotice', () {
    test('nothing to tell at start, nor after her own sign-out', () async {
      // Her own sign-out never announces an end (horelia_auth tests it).
      await auth.signOut();
      await pumpEventQueue();

      expect(notice.take(), isFalse);
    });

    test('a session the server ended is told once', () async {
      ended.add(null);
      await pumpEventQueue();

      expect(notice.take(), isTrue);
      expect(notice.take(), isFalse);
    });
  });

  group('SignInViewModel', () {
    test('opened after the end: the notice, gone once she types', () async {
      ended.add(null);
      await pumpEventQueue();
      final viewModel = SignInViewModel(auth, notice: notice);
      addTearDown(viewModel.close);

      expect(viewModel.state, const SignInState.initial(sessionEnded: true));
      viewModel.edit();
      expect(viewModel.state, const SignInState.initial());
      // Told once: a new sign-in no longer says it.
      final again = SignInViewModel(auth, notice: notice);
      addTearDown(again.close);
      expect(again.state, const SignInState.initial());
    });

    blocTest<SignInViewModel, SignInState>(
      'opened a moment before the end is announced: the notice too',
      build: () => SignInViewModel(auth, notice: notice),
      act: (_) async {
        ended.add(null);
        await pumpEventQueue();
      },
      expect: () => const [SignInState.initial(sessionEnded: true)],
    );

    blocTest<SignInViewModel, SignInState>(
      'a cold start with nobody signed in says nothing',
      build: () => SignInViewModel(auth, notice: notice),
      verify: (viewModel) =>
          expect(viewModel.state, const SignInState.initial()),
    );
  });

  group('NGW-01', () {
    testWidgets('shows the notice once after the end', (tester) async {
      await setUpApp(auth: auth);
      ended.add(null);
      await tester.pumpApp(const SignInView());
      await tester.settle();

      expect(find.text(l10n.sessionEndedNotice), findsOneWidget);
      expect(find.byType(HAlert), findsOneWidget);

      await tester.enterText(find.byType(HTextField), 'm');
      await tester.settle();
      expect(find.text(l10n.sessionEndedNotice), findsNothing);
    });

    testWidgets('says nothing after her own sign-out or at a cold start', (
      tester,
    ) async {
      await setUpApp(auth: auth);
      await getIt<AuthRepository>().signOut();
      await tester.pumpApp(const SignInView());
      await tester.settle();

      expect(find.text(l10n.sessionEndedNotice), findsNothing);
      expect(find.byType(HAlert), findsNothing);
    });
  });
}
