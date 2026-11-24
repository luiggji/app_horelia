import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/code_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/code_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_up_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_up_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/views/code_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/email_sign_in_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_in_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_up_view.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_state.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_view_model.dart';
import 'package:horelia_cliente/features/permissions/ui/views/permission_view.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_state.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_view_model.dart';
import 'package:horelia_cliente/features/splash/ui/views/splash_view.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/page_golden.dart';

class _Splash extends MockCubit<SplashState> implements SplashViewModel;

class _SignIn extends MockCubit<SignInState> implements SignInViewModel;

class _Code extends MockCubit<CodeState> implements CodeViewModel;

class _SignUp extends MockCubit<SignUpState> implements SignUpViewModel;

class _Permission extends MockCubit<PermissionState>
    implements PermissionViewModel;

/// [cubit] showing [state], for a page golden.
C _showing<C extends MockCubit<Object?>>(C cubit, Object? state) {
  when(() => cubit.state).thenReturn(state);
  when(() => cubit.isClosed).thenReturn(false);
  return cubit;
}

/// Provides [cubit] as the ViewModel type [C] the page reads.
Widget _provide<C extends Cubit<Object?>>(Object cubit, Widget child) =>
    BlocProvider<C>.value(value: cubit as C, child: child);

Finder get _editable => find.byType(EditableText);

/// The splash images are already loaded: the page golden precaches them.
Future<void> _ready(BuildContext context) async {}

/// The pages of flow A (CLI-01 to CLI-06), compared side by side with
/// `node tools/design/render_v2.cjs V2-CLI-0` (spec 002, T028 and T049).
void main() {
  group('flow A pages', () {
    // Open and still, as with reduced motion: the picture the flower opens
    // into, the brand in the middle and the loading bar below.
    pageGolden(
      'cli_01_splash',
      page: () {
        final splash = _showing(_Splash(), const SplashState.loading());
        when(splash.start).thenAnswer((_) async {});
        return _provide<SplashViewModel>(
          splash,
          const SplashContent(prepare: _ready),
        );
      },
    );

    pageGolden(
      'cli_01_splash_offline',
      page: () {
        final splash = _showing(
          _Splash(),
          const SplashState.failure(NetworkFailure()),
        );
        when(splash.start).thenAnswer((_) async {});
        return _provide<SplashViewModel>(
          splash,
          const SplashContent(prepare: _ready),
        );
      },
    );

    // The entry screen of board F3, on the iPhone (with Apple), compared
    // with `node tools/design/render_v2.cjs V2-CLI-03-Entrar-final-F3`.
    pageGolden(
      'cli_03_sign_in',
      page: () => _provide<SignInViewModel>(
        _showing(_SignIn(), const SignInState.initial()),
        const SignInContent(showApple: true),
      ),
    );

    // Back after signing out: the last way in is marked.
    pageGolden(
      'cli_03_sign_in_last_used',
      page: () => _provide<SignInViewModel>(
        _showing(
          _SignIn(),
          const SignInState.initial(lastMethod: SignInMethod.google),
        ),
        const SignInContent(showApple: false),
      ),
    );

    pageGolden(
      'cli_03_sign_in_email',
      page: () => _provide<SignInViewModel>(
        _showing(_SignIn(), const SignInState.initial()),
        const EmailSignInContent(),
      ),
      before: (tester) => tester.enterText(_editable, 'marina@email.com'),
    );

    pageGolden(
      'cli_04_code',
      page: () => _provide<CodeViewModel>(
        _showing(_Code(), const CodeState.initial(secondsToResend: 45)),
        const CodeContent(email: 'marina@email.com'),
      ),
      before: (tester) => tester.enterText(_editable, '482'),
    );

    pageGolden(
      'cli_04_code_error',
      page: () {
        final code = _showing(
          _Code(),
          const CodeState.wrongCode(secondsToResend: 0),
        );
        when(() => code.verify(any())).thenAnswer((_) async {});
        return _provide<CodeViewModel>(
          code,
          const CodeContent(email: 'marina@email.com'),
        );
      },
      before: (tester) async {
        await tester.enterText(_editable, '482915');
        FocusManager.instance.primaryFocus?.unfocus();
      },
    );

    pageGolden(
      'cli_05_sign_up',
      page: () => _provide<SignUpViewModel>(
        _showing(_SignUp(), const SignUpState.initial(nameValid: true)),
        const SignUpContent(),
      ),
      before: (tester) async {
        await tester.enterText(_editable.first, 'Marina Souza');
        await tester.showKeyboard(_editable.at(1));
      },
    );

    for (final kind in PermissionKind.values) {
      pageGolden(
        'cli_06_permission_${kind.name}',
        page: () => _provide<PermissionViewModel>(
          _showing(_Permission(), const PermissionState.initial()),
          PermissionContent(kind: kind),
        ),
      );
    }
  });

  // The same screens on Android phones, for what is fixed at the bottom: it
  // must not touch the edge of the screen nor the gesture bar.
  group('flow A pages on Android', () {
    pageGolden(
      'cli_05_sign_up_android',
      insets: androidInsets,
      page: () => _provide<SignUpViewModel>(
        _showing(_SignUp(), const SignUpState.initial(nameValid: true)),
        const SignUpContent(),
      ),
      before: (tester) => tester.enterText(_editable.first, 'Marina Souza'),
    );

    pageGolden(
      'cli_03_sign_in_android_gesture',
      insets: androidGestureInsets,
      page: () => _provide<SignInViewModel>(
        _showing(_SignIn(), const SignInState.initial()),
        const SignInContent(showApple: false),
      ),
    );

    pageGolden(
      'cli_06_permission_location_android',
      insets: androidInsets,
      page: () => _provide<PermissionViewModel>(
        _showing(_Permission(), const PermissionState.initial()),
        const PermissionContent(kind: PermissionKind.location),
      ),
    );
  });

  group('the actions at the bottom keep clear of the edge', () {
    // Bottom inset of the phone -> room under the last action: the inset
    // itself, 16 at least (HoreliaSpacing.bottomAction).
    const rooms = [
      (0.0, 16.0),
      (16.0, 16.0),
      (24.0, 24.0),
      (34.0, 34.0),
      (48.0, 48.0),
    ];

    Future<void> pumpPage(
      WidgetTester tester,
      Widget page,
      double inset,
    ) async {
      const size = Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight);
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final insets = EdgeInsets.only(top: 24, bottom: inset);
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: size,
            padding: insets,
            viewPadding: insets,
            disableAnimations: true,
          ),
          child: MaterialApp(
            theme: HoreliaTheme.light(),
            locale: const Locale('pt', 'BR'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: page,
          ),
        ),
      );
      await tester.pump();
    }

    double roomUnder(WidgetTester tester, Finder action) =>
        HoreliaSizes.screenHeight - tester.getRect(action).bottom;

    final l10n = lookupAppLocalizations(const Locale('pt'));

    for (final (inset, room) in rooms) {
      testWidgets('sign-up, bottom inset $inset', (tester) async {
        await pumpPage(
          tester,
          _provide<SignUpViewModel>(
            _showing(_SignUp(), const SignUpState.initial()),
            const SignUpContent(),
          ),
          inset,
        );

        expect(
          roomUnder(tester, find.widgetWithText(HButton, l10n.signUpSubmit)),
          room,
        );
      });

      testWidgets('entry, bottom inset $inset', (tester) async {
        await pumpPage(
          tester,
          _provide<SignInViewModel>(
            _showing(_SignIn(), const SignInState.initial()),
            const SignInContent(showApple: false),
          ),
          inset,
        );

        expect(
          roomUnder(
            tester,
            find.textContaining(l10n.legalContinue, findRichText: true),
          ),
          room,
        );
      });

      testWidgets('permission, bottom inset $inset', (tester) async {
        await pumpPage(
          tester,
          _provide<PermissionViewModel>(
            _showing(_Permission(), const PermissionState.initial()),
            const PermissionContent(kind: PermissionKind.location),
          ),
          inset,
        );

        expect(
          roomUnder(tester, find.widgetWithText(HButton, l10n.notNow)),
          room,
        );
      });
    }
  });
}
