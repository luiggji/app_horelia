import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/features/access/ui/view_models/sign_in_state.dart';
import 'package:horelia_negocios/features/access/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_negocios/features/access/ui/widgets/entry_layout.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// NGW-01, the e-mail step. [from] is where she was going (rule 16).
class SignInView extends StatelessWidget {
  const SignInView({this.from, super.key});

  final String? from;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<SignInViewModel>(),
    child: _SignInBody(from: from),
  );
}

class _SignInBody extends StatefulWidget {
  const _SignInBody({required this.from});

  final String? from;

  @override
  State<_SignInBody> createState() => _SignInBodyState();
}

class _SignInBodyState extends State<_SignInBody> {
  final TextEditingController _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocConsumer<SignInViewModel, SignInState>(
      listener: (context, state) async {
        if (state is SignInSent) {
          await CodeRoute(
            from: widget.from,
            $extra: state.email,
          ).push<void>(context);
          if (context.mounted) context.read<SignInViewModel>().edit();
        }
      },
      builder: (context, state) {
        final sending = state is SignInSending;
        final error = switch (state) {
          SignInInvalidEmail() => l10n.signInEmailInvalid,
          SignInFailure(:final failure) => failureLine(l10n, failure),
          _ => null,
        };
        void submit() => context.read<SignInViewModel>().submit(_email.text);
        return PopScope(
          canPop: !sending,
          child: EntryLayout(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state case SignInInitial(sessionEnded: true)) ...[
                  HAlert(message: l10n.sessionEndedNotice, announce: true),
                  const SizedBox(height: HoreliaSpacing.s24),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    l10n.signInTitle,
                    style: HoreliaTextStyles.titleLg.copyWith(
                      color: colors.plum,
                    ),
                  ),
                ),
                const SizedBox(height: HoreliaSpacing.s8),
                Text(
                  l10n.signInMessage,
                  style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
                ),
                const SizedBox(height: HoreliaSpacing.s24),
                AutofillGroup(
                  child: HTextField(
                    label: l10n.signInEmailLabel,
                    controller: _email,
                    hintText: l10n.signInEmailHint,
                    leadingIcon: HoreliaIcons.email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.send,
                    autofillHints: const [AutofillHints.email],
                    inputFormatters: [
                      FilteringTextInputFormatter.deny(RegExp(r'\s')),
                    ],
                    enabled: !sending,
                    autofocus: true,
                    errorText: error,
                    onChanged: (_) => context.read<SignInViewModel>().edit(),
                    onSubmitted: (_) => submit(),
                  ),
                ),
                const SizedBox(height: HoreliaSpacing.s24),
                HButton.primary(
                  label: l10n.signInSubmit,
                  loading: sending,
                  onPressed: sending ? null : submit,
                ),
                const SizedBox(height: HoreliaSpacing.s16),
                Text(
                  l10n.signInNoAccess,
                  style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
