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
import 'package:horelia_cliente/features/auth/ui/widgets/form_message.dart';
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
    child: CodeContent(email: email.value),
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
        goAfterEntry(context);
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
        return AuthLayout(
          onBack: () => context.canPop()
              ? context.pop()
              : const SignInRoute().go(context),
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
                onPressed: () => context.canPop()
                    ? context.pop()
                    : const SignInRoute().go(context),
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
                _Resend(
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
        );
      },
    );
  }
}

/// "Reenviar código em 0:45", then the link to send a new one.
class _Resend extends StatelessWidget {
  const _Resend({required this.seconds, required this.onResend});

  final int seconds;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    if (seconds <= 0) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: HLink(
          label: l10n.codeResend,
          icon: HoreliaIcons.refresh,
          onPressed: onResend,
        ),
      );
    }
    final time =
        '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    return Row(
      spacing: HoreliaSpacing.s8,
      children: [
        ExcludeSemantics(
          child: Icon(
            HoreliaIcons.time,
            size: HoreliaSizes.iconSm,
            color: colors.muted,
          ),
        ),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${l10n.codeResendIn} '),
                TextSpan(
                  text: time,
                  style: TextStyle(
                    color: colors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            style: HoreliaTextStyles.body.copyWith(
              color: colors.muted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
