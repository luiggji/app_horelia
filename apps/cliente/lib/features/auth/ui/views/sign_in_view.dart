import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/auth_layout.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/form_message.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/legal_text.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Entrar (CLI-03): Google, Apple (only on the iPhone, ADR-0011) or the code
/// by e-mail.
class SignInView extends StatelessWidget {
  const SignInView({this.showApple, super.key});

  /// Shows "Continuar com Apple". Defaults to the iPhone only.
  final bool? showApple;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<SignInViewModel>();
      unawaited(viewModel.load());
      return viewModel;
    },
    child: SignInContent(
      showApple: showApple ?? defaultTargetPlatform == TargetPlatform.iOS,
    ),
  );
}

class SignInContent extends StatefulWidget {
  const SignInContent({required this.showApple, super.key});

  final bool showApple;

  @override
  State<SignInContent> createState() => _SignInContentState();
}

class _SignInContentState extends State<SignInContent> {
  final TextEditingController _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _listen(BuildContext context, SignInState state) {
    final viewModel = context.read<SignInViewModel>();
    switch (state) {
      case SignInCodeSent(:final email):
        viewModel.reset();
        unawaited(CodeRoute(email: email).push<void>(context));
      case SignInSuccess(needsProfile: true):
        const SignUpRoute().pushReplacement(context);
      case SignInSuccess(needsProfile: false):
        const HomeRoute().go(context);
      default:
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocConsumer<SignInViewModel, SignInState>(
      listener: _listen,
      builder: (context, state) {
        final viewModel = context.read<SignInViewModel>();
        final busy = state is SignInLoading ? state.busy : null;
        final idle = busy == null;
        String? badge(SignInMethod method) =>
            state.lastMethod == method ? l10n.signInLastUsed : null;
        return AuthLayout(
          onBack: () => context.canPop()
              ? context.pop()
              : const WelcomeRoute().go(context),
          children: [
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: HBrandSymbol(),
            ),
            const SizedBox(height: HoreliaSpacing.s16),
            AuthHeading(
              title: l10n.signInTitle,
              subtitle: Text(l10n.signInSubtitle),
            ),
            const SizedBox(height: HoreliaSpacing.s24 + HoreliaSpacing.s4),
            HSocialButton(
              provider: HSocialProvider.google,
              label: l10n.signInGoogle,
              badge: badge(SignInMethod.google),
              loading: busy == SignInBusy.google,
              onPressed: idle ? viewModel.signInWithGoogle : null,
            ),
            if (widget.showApple) ...[
              const SizedBox(height: HoreliaSpacing.s12),
              HSocialButton(
                provider: HSocialProvider.apple,
                label: l10n.signInApple,
                badge: badge(SignInMethod.apple),
                loading: busy == SignInBusy.apple,
                onPressed: idle ? viewModel.signInWithApple : null,
              ),
            ],
            const SizedBox(height: HoreliaSpacing.s24),
            HTextDivider(text: l10n.signInOrEmail),
            const SizedBox(height: HoreliaSpacing.s20),
            HTextField(
              label: l10n.emailLabel,
              controller: _email,
              hintText: l10n.emailHint,
              leadingIcon: HoreliaIcons.email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.send,
              autofillHints: const [AutofillHints.email],
              enabled: idle,
              errorText: switch (state) {
                SignInInvalidEmail(reason: ValidationReason.required) =>
                  l10n.emailErrorRequired,
                SignInInvalidEmail() => l10n.emailErrorInvalid,
                _ => null,
              },
              onChanged: (_) {
                if (state is SignInInvalidEmail || state is SignInFailure) {
                  viewModel.reset();
                }
              },
              onSubmitted: idle ? viewModel.requestCode : null,
            ),
            const SizedBox(height: HoreliaSpacing.s16),
            HButton.primary(
              label: l10n.signInSendCode,
              loading: busy == SignInBusy.email,
              onPressed: idle ? () => viewModel.requestCode(_email.text) : null,
            ),
            const SizedBox(height: HoreliaSpacing.s10),
            if (state case SignInFailure(:final failure))
              FormMessage.failure(l10n, failure)
            else
              Text(
                l10n.signInNoPassword,
                textAlign: TextAlign.center,
                style: HoreliaTextStyles.body.copyWith(color: colors.muted),
              ),
            const SizedBox(height: HoreliaSpacing.s12),
            const Spacer(),
            Text.rich(
              legalSpan(context, lead: l10n.legalContinue),
              textAlign: TextAlign.center,
              style: HoreliaTextStyles.caption.copyWith(
                color: colors.muted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: HoreliaSpacing.s12),
          ],
        );
      },
    );
  }
}
