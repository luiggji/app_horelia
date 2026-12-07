import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/features/access/ui/view_models/code_state.dart';
import 'package:horelia_negocios/features/access/ui/view_models/code_view_model.dart';
import 'package:horelia_negocios/features/access/ui/widgets/entry_layout.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// NGW-01, the code (as CLI-04). Accepted, the session changes and the
/// router takes her to where she was going, with no sign-in screen left
/// behind (rule 16).
class CodeView extends StatelessWidget {
  const CodeView({required this.email, this.from, super.key});

  final EmailAddress email;
  final String? from;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<CodeViewModel>(param1: email)..start(),
    child: _CodeBody(email: email, from: from),
  );
}

class _CodeBody extends StatefulWidget {
  const _CodeBody({required this.email, required this.from});

  final EmailAddress email;
  final String? from;

  @override
  State<_CodeBody> createState() => _CodeBodyState();
}

class _CodeBodyState extends State<_CodeBody> {
  final TextEditingController _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  /// Whether the entry check (Turnstile, ADR-0039) is on.
  static bool get _entryCheckOn =>
      getIt.isRegistered<NegociosConfig>() &&
      getIt<NegociosConfig>().turnstileSiteKey != null;

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      SignInRoute(from: widget.from).go(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocConsumer<CodeViewModel, CodeState>(
      listener: (context, state) {
        if (state is CodeWrong) _code.clear();
      },
      builder: (context, state) {
        final checking = state is CodeLoading || state is CodeSuccess;
        final message = switch (state) {
          CodeWrong() => l10n.codeWrong,
          CodeFailure(:final failure) => failureLine(l10n, failure),
          _ => null,
        };
        final seconds = state.secondsToResend;
        return PopScope(
          canPop: !checking,
          child: EntryLayout(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: HIconButton(
                    icon: HoreliaIcons.back,
                    label: l10n.back,
                    onPressed: checking ? null : () => _back(context),
                  ),
                ),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.codeTitle,
                    style: HoreliaTextStyles.titleLg.copyWith(
                      color: colors.plum,
                    ),
                  ),
                ),
                const SizedBox(height: HoreliaSpacing.s8),
                Text(
                  l10n.codeMessage(widget.email.value),
                  style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
                ),
                const SizedBox(height: HoreliaSpacing.s24),
                HCodeField(
                  semanticLabel: l10n.codeFieldLabel,
                  controller: _code,
                  autofocus: true,
                  enabled: !checking,
                  hasError: state is CodeWrong,
                  onChanged: (_) => context.read<CodeViewModel>().edit(),
                  onCompleted: (code) =>
                      context.read<CodeViewModel>().verify(code),
                ),
                const SizedBox(height: HoreliaSpacing.s16),
                if (checking)
                  Semantics(
                    liveRegion: true,
                    label: l10n.codeChecking,
                    child: const Center(child: HRing()),
                  )
                else if (message != null)
                  HAlert(
                    message: message,
                    tone: HAlertTone.error,
                    announce: true,
                  ),
                const SizedBox(height: HoreliaSpacing.s16),
                Wrap(
                  spacing: HoreliaSpacing.s8,
                  children: [
                    HButton.text(
                      label: seconds > 0
                          ? l10n.codeResendIn(seconds)
                          : l10n.codeResend,
                      onPressed: seconds > 0 || checking
                          ? null
                          // Spec 010: with the entry check on, a new code
                          // needs a new check, on the e-mail step.
                          : _entryCheckOn
                          ? () => _back(context)
                          : () => context.read<CodeViewModel>().resend(),
                    ),
                    HButton.text(
                      label: l10n.codeChangeEmail,
                      onPressed: checking ? null : () => _back(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
