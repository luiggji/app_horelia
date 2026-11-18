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
import 'package:horelia_cliente/features/auth/ui/views/sign_in_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_up_view.dart';
import 'package:horelia_cliente/features/onboarding/ui/view_models/welcome_state.dart';
import 'package:horelia_cliente/features/onboarding/ui/view_models/welcome_view_model.dart';
import 'package:horelia_cliente/features/onboarding/ui/views/welcome_view.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_state.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_view_model.dart';
import 'package:horelia_cliente/features/permissions/ui/views/permission_view.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/page_golden.dart';

class _Welcome extends MockCubit<WelcomeState> implements WelcomeViewModel;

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

/// The pages of flow A (CLI-02 to CLI-06), compared side by side with
/// `node tools/design/render_v2.cjs V2-CLI-0` (spec 002, T028).
void main() {
  group('flow A pages', () {
    for (final page in [0, 1, 2]) {
      pageGolden(
        'cli_02_welcome_${page + 1}',
        page: () => _provide<WelcomeViewModel>(
          _showing(_Welcome(), const WelcomeState.initial()),
          WelcomeContent(initialPage: page),
        ),
      );
    }

    pageGolden(
      'cli_03_sign_in',
      page: () => _provide<SignInViewModel>(
        _showing(
          _SignIn(),
          const SignInState.initial(lastMethod: SignInMethod.google),
        ),
        const SignInContent(showApple: true),
      ),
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
        await tester.tap(find.byType(HCheckbox).first);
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
}
