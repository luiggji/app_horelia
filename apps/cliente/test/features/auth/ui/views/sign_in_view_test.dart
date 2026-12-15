import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_in_view.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockSignInViewModel extends MockCubit<SignInState>
    implements SignInViewModel;

/// The entry screen (CLI-03, board F3).
void main() {
  late _MockSignInViewModel viewModel;

  setUp(() {
    viewModel = _MockSignInViewModel();
    when(() => viewModel.state).thenReturn(const SignInState.initial());
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.signInWithGoogle()).thenAnswer((_) async {});
    when(() => viewModel.signInWithApple()).thenAnswer((_) async {});
    when(() => viewModel.continueAsGuest()).thenAnswer((_) async {});
    getIt.registerFactory<SignInViewModel>(() => viewModel);
  });

  tearDown(getIt.reset);

  HSocialButton social(WidgetTester tester, String label) =>
      tester.widget<HSocialButton>(find.widgetWithText(HSocialButton, label));

  testWidgets('shows the photo, the sentence and the ways in; Apple only on '
      'the iPhone', (tester) async {
    await tester.pumpRouted(const SignInView());

    verify(() => viewModel.load()).called(1);
    expect(find.bySemanticsLabel(l10n.entryPhoto), findsOneWidget);
    expect(find.text(l10n.entryTitle), findsOneWidget);
    expect(find.text(l10n.entrySubtitle), findsOneWidget);
    expect(find.text(l10n.entryHeading), findsOneWidget);
    expect(find.text(l10n.signInGoogle), findsOneWidget);
    expect(find.text(l10n.signInEmail), findsOneWidget);
    expect(find.text(l10n.continueAsGuest), findsOneWidget);
    expect(find.text(l10n.signInApple), findsNothing);
    // Opened by the app itself: no back button over the photo.
    expect(find.byType(HPhotoButton), findsNothing);
  });

  testWidgets('the web preview has no Google window: no Google button', (
    tester,
  ) async {
    await tester.pumpRouted(const SignInView(showGoogle: false));

    expect(find.text(l10n.signInGoogle), findsNothing);
    expect(find.text(l10n.signInEmail), findsOneWidget);
  });

  group('"continuar como convidada"', () {
    testWidgets('is offered on a first opening, with no back button', (
      tester,
    ) async {
      await tester.pumpRouted(const SignInView());

      expect(find.text(l10n.continueAsGuest), findsOneWidget);
      expect(find.byType(HPhotoButton), findsNothing);
    });

    testWidgets('gives way to the back button over another screen', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(
        const Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight),
      );
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final router = GoRouter(
        initialLocation: '/places/studio-bela-flor',
        routes: [
          GoRoute(
            path: '/places/:slug',
            builder: (_, _) => const Scaffold(body: Text('route:place')),
          ),
          GoRoute(path: '/sign-in', builder: (_, _) => const SignInView()),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp.router(
            theme: HoreliaTheme.light(),
            routerConfig: router,
            locale: const Locale('pt', 'BR'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
          ),
        ),
      );
      unawaited(router.push<void>('/sign-in'));
      await tester.pumpAndSettle();

      expect(find.text(l10n.signInGoogle), findsOneWidget);
      expect(find.text(l10n.continueAsGuest), findsNothing);

      await tester.tap(find.byType(HPhotoButton));
      await tester.pumpAndSettle();

      expect(routeShown('place'), findsOneWidget);
      verifyNever(() => viewModel.continueAsGuest());
    });
  });

  testWidgets('turns the status bar icons light over the photo', (
    tester,
  ) async {
    await tester.pumpRouted(const SignInView());

    final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byType(AnnotatedRegion<SystemUiOverlayStyle>).last,
    );
    expect(region.value.statusBarIconBrightness, Brightness.light);
  });

  testWidgets('shows Apple on the iPhone, with the last access badge', (
    tester,
  ) async {
    when(() => viewModel.state)
        .thenReturn(const SignInState.initial(lastMethod: SignInMethod.apple));
    await tester.pumpRouted(const SignInView(showApple: true));

    expect(social(tester, l10n.signInApple).badge, l10n.signInLastUsed);
    expect(social(tester, l10n.signInGoogle).badge, isNull);
    await tester.tap(find.text(l10n.signInApple));
    verify(() => viewModel.signInWithApple()).called(1);
  });

  testWidgets('marks the e-mail when the code was the last way in', (
    tester,
  ) async {
    when(
      () => viewModel.state,
    ).thenReturn(const SignInState.initial(lastMethod: SignInMethod.emailCode));
    await tester.pumpRouted(const SignInView());

    expect(social(tester, l10n.signInEmail).badge, l10n.signInLastUsed);
  });

  testWidgets('Google and the guest go to the view model', (tester) async {
    await tester.pumpRouted(const SignInView());

    await tester.tap(find.text(l10n.signInGoogle));
    verify(() => viewModel.signInWithGoogle()).called(1);

    await tester.ensureVisible(find.text(l10n.continueAsGuest));
    await tester.tap(find.text(l10n.continueAsGuest));
    verify(() => viewModel.continueAsGuest()).called(1);
  });

  testWidgets('"continuar com e-mail" opens the e-mail step', (tester) async {
    await tester.pumpRouted(const SignInView());

    await tester.tap(find.text(l10n.signInEmail));
    await tester.pumpAndSettle();

    expect(routeShown('email'), findsOneWidget);
  });

  testWidgets('waits with every way in turned off and back blocked', (
    tester,
  ) async {
    when(() => viewModel.state)
        .thenReturn(const SignInState.loading(busy: SignInBusy.google));
    await tester.pumpRouted(const SignInView());

    expect(social(tester, l10n.signInGoogle).loading, isTrue);
    expect(social(tester, l10n.signInEmail).onPressed, isNull);
    final guest = find.ancestor(
      of: find.text(l10n.continueAsGuest),
      matching: find.byType(HPressable),
    );
    expect(tester.widget<HPressable>(guest).onPressed, isNull);
    expect(
      tester.widget<PopScope<Object?>>(find.byType(PopScope)).canPop,
      isFalse,
    );
  });

  testWidgets('the guest action shows a ring while it starts', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const SignInState.loading(busy: SignInBusy.guest));
    await tester.pumpRouted(const SignInView());

    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text(l10n.continueAsGuest),
          matching: find.byType(HPressable),
        ),
        matching: find.byType(HRing),
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows a failure above the guest action', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const SignInState.failure(failure: NetworkFailure()));
    await tester.pumpRouted(const SignInView());

    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
  });

  for (final (state, route) in [
    (const SignInState.success(needsProfile: true), 'sign-up'),
    (const SignInState.success(needsProfile: false), 'notifications'),
    (const SignInState.guest(), 'home'),
  ]) {
    testWidgets('$state goes to $route', (tester) async {
      whenListen(
        viewModel,
        Stream.value(state),
        initialState: const SignInState.loading(busy: SignInBusy.google),
      );
      await tester.pumpRouted(const SignInView());
      await tester.pumpAndSettle();

      expect(routeShown(route), findsOneWidget);
    });
  }

  testWidgets('opened with an account signed in, goes to Início', (
    tester,
  ) async {
    whenListen(
      viewModel,
      Stream.value(const SignInState.alreadySignedIn()),
      initialState: const SignInState.initial(),
    );
    final router = await tester.pumpRouted(const SignInView(showApple: false));
    await tester.pumpAndSettle();

    expect(router.uri.path, '/home');
  });

  testWidgets('Google not on this device says so, with the code', (
    tester,
  ) async {
    when(() => viewModel.state).thenReturn(
      const SignInState.failure(
        failure: ConflictFailure(code: ConflictCodes.providerUnavailable),
      ),
    );
    await tester.pumpRouted(const SignInView(showApple: false));

    expect(find.text(l10n.signInGoogleUnavailable), findsOneWidget);
  });
}
