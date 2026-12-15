import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/router/entry_flow.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/code_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/code_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/auth_layout.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/entry_check_host.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/form_message.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/resend_code.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Digite o código (CLI-04 and CLI-04 erro): the six digits are checked as
/// soon as the last one is typed.
class CodeView extends StatelessWidget {
  const CodeView({required this.email, super.key});

  final EmailAddress email;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<CodeViewModel>(param1: email)..start(),
    // A new code also goes through the entry check (spec 010, FR-030).
    child: EntryCheckHost(child: CodeContent(email: email.value)),
  );
}

class CodeContent extends StatefulWidget {
  const CodeContent({required this.email, super.key});

  final String email;

  @override
  State<CodeContent> createState() => _CodeContentState();
}

class _CodeContentState extends State<CodeContent> {
  final TextEditingController _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _listen(BuildContext context, CodeState state) {
    switch (state) {
      case CodeSuccess(needsProfile: true):
        const SignUpRoute().pushReplacement(context);
      case CodeSuccess(needsProfile: false):
        goAfterSignIn(context);
      default:
    }
  }

  void _resend(CodeViewModel viewModel) {
    _code.clear();
    unawaited(viewModel.resend());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocConsumer<CodeViewModel, CodeState>(
      listener: _listen,
      builder: (context, state) {
        final viewModel = context.read<CodeViewModel>();
        final wrong = state is CodeWrong;
        final checking = state is CodeLoading;
        void back() =>
            context.canPop() ? context.pop() : const EmailRoute().go(context);
        // While the code is checked, neither the back button nor the
        // gesture leaves, and "Trocar e-mail" waits (rule 13).
        return PopScope(
          canPop: !checking,
          child: AuthLayout(
            onBack: checking ? null : back,
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: HIconBadge(icon: HoreliaIcons.email),
              ),
              const SizedBox(height: HoreliaSpacing.s16),
              AuthHeading(
                title: l10n.codeTitle,
                subtitle: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${l10n.codeSentTo} '),
                      TextSpan(
                        text: widget.email,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: HLink(
                  label: l10n.codeChangeEmail,
                  onPressed: checking ? null : back,
                ),
              ),
              const SizedBox(height: HoreliaSpacing.s12),
              HCodeField(
                semanticLabel: l10n.codeFieldLabel,
                controller: _code,
                autofocus: true,
                hasError: wrong,
                enabled: state is! CodeLoading,
                onChanged: (_) => viewModel.edit(),
                onCompleted: viewModel.verify,
              ),
              const SizedBox(height: HoreliaSpacing.s16),
              ...switch (state) {
                CodeWrong() => [
                  FormMessage(message: l10n.codeError),
                  const SizedBox(height: HoreliaSpacing.s8),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: HLink(
                      label: l10n.codeResend,
                      icon: HoreliaIcons.refresh,
                      onPressed: () => _resend(viewModel),
                    ),
                  ),
                ],
                CodeLoading() => [
                  Row(
                    spacing: HoreliaSpacing.s8,
                    children: [
                      const HRing(size: HoreliaSizes.iconSm),
                      Text(
                        l10n.codeChecking,
                        style: HoreliaTextStyles.body.copyWith(
                          color: colors.muted,
                        ),
                      ),
                    ],
                  ),
                ],
                _ => [
                  if (state case CodeFailure(:final failure)) ...[
                    FormMessage.failure(l10n, failure),
                    const SizedBox(height: HoreliaSpacing.s8),
                  ],
                  ResendCode(
                    seconds: state.secondsToResend,
                    onResend: () => _resend(viewModel),
                  ),
                  const SizedBox(height: HoreliaSpacing.s10),
                  Text(
                    l10n.codeSpamHint,
                    style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                  ),
                ],
              },
              const Spacer(),
            ],
          ),
        );
      },
    );
  }
}
