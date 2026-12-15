import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/auth_layout.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/entry_check_host.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/form_message.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/legal_text.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// "Continuar com e-mail" (CLI-03): the e-mail and "Receber código", which
/// leads to the code screen (CLI-04). The other ways in stay on the entry
/// screen under it. The code is asked for after the entry check (spec 010,
/// FR-030), hosted here.
class EmailSignInView extends StatelessWidget {
  const EmailSignInView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<SignInViewModel>(),
    child: const EntryCheckHost(child: EmailSignInContent()),
  );
}

class EmailSignInContent extends StatefulWidget {
  const EmailSignInContent({super.key});

  @override
  State<EmailSignInContent> createState() => _EmailSignInContentState();
}

class _EmailSignInContentState extends State<EmailSignInContent> {
  final TextEditingController _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _listen(BuildContext context, SignInState state) {
    if (state case SignInCodeSent(:final email)) {
      context.read<SignInViewModel>().reset();
      unawaited(CodeRoute(email: email).push<void>(context));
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
        final sending = state is SignInLoading;
        // While the code is on its way, neither the back button nor the
        // gesture leaves, and the e-mail stays as typed (rule 13).
        return PopScope(
          canPop: !sending,
          child: AuthLayout(
            onBack: sending
                ? null
                : () => context.canPop()
                      ? context.pop()
                      : const SignInRoute().go(context),
            children: [
              AuthHeading(
                title: l10n.emailTitle,
                subtitle: Text(l10n.emailSubtitle),
              ),
              const SizedBox(height: HoreliaSpacing.s24 + HoreliaSpacing.s4),
              HTextField(
                label: l10n.emailLabel,
                controller: _email,
                hintText: l10n.emailHint,
                leadingIcon: HoreliaIcons.email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.send,
                autofillHints: const [AutofillHints.email],
                enabled: !sending,
                errorText: switch (state) {
                  SignInInvalidEmail(reason: ValidationReason.required) =>
                    l10n.emailErrorRequired,
                  SignInInvalidEmail() => l10n.emailErrorInvalid,
                  _ => null,
                },
                onChanged: (_) {
                  if (state is SignInInvalidEmail ||
                      state is SignInFailure ||
                      state is SignInCodeNotSent) {
                    viewModel.reset();
                  }
                },
                onSubmitted: sending ? null : viewModel.requestCode,
              ),
              const SizedBox(height: HoreliaSpacing.s16),
              HButton.primary(
                label:
                    state is SignInLoading && state.busy == SignInBusy.checking
                    ? l10n.entryCheckChecking
                    : l10n.signInSendCode,
                loading: sending,
                onPressed: sending
                    ? null
                    : () => viewModel.requestCode(_email.text),
              ),
              if (state case SignInFailure(:final failure)) ...[
                const SizedBox(height: HoreliaSpacing.s12),
                FormMessage.failure(l10n, failure),
              ],
              if (state is SignInCodeNotSent) ...[
                const SizedBox(height: HoreliaSpacing.s12),
                FormMessage(message: l10n.signInCodeNotSent),
              ],
              const SizedBox(height: HoreliaSpacing.s12),
              const Spacer(),
              LegalText(
                lead: l10n.legalContinue,
                style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
              ),
              const SizedBox(height: HoreliaSpacing.s12),
            ],
          ),
        );
      },
    );
  }
}
