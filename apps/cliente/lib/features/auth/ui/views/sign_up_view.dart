import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/router/entry_flow.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_up_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_up_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/auth_layout.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/form_message.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/phone_input_formatter.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Vamos nos conhecer (CLI-05): full name and mobile with WhatsApp, and the
/// notice about what is done with them.
///
/// There is no check box: the app has no age rule (the owner's decision),
/// and the terms are accepted on the sign-in screen, which says so.
class SignUpView extends StatelessWidget {
  const SignUpView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<SignUpViewModel>();
      unawaited(viewModel.load());
      return viewModel;
    },
    child: const SignUpContent(),
  );
}

class SignUpContent extends StatefulWidget {
  const SignUpContent({super.key});

  @override
  State<SignUpContent> createState() => _SignUpContentState();
}

class _SignUpContentState extends State<SignUpContent> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _submit(SignUpViewModel viewModel) =>
      unawaited(viewModel.submit(name: _name.text, phone: _phone.text));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<SignUpViewModel, SignUpState>(
      listener: (context, state) {
        if (state case SignUpInitial(:final draft?)) _fill(draft);
        if (state is SignUpNoSession || state is SignUpLeft) {
          const SignInRoute().go(context);
          return;
        }
        if (state is SignUpAlreadyComplete) {
          goAfterEntry(context);
          return;
        }
        if (state is SignUpSuccess) {
          if (entryHasCaller(context)) {
            // A new account made over another screen (a heart, the review
            // of a booking) goes straight back to it, with no permission
            // screens: notifications are asked once she books.
            goAfterEntry(context);
          } else {
            goToEntryStep(
              context,
              const PermissionRoute(kind: PermissionKind.location).location,
            );
          }
        }
      },
      builder: (context, state) {
        final viewModel = context.read<SignUpViewModel>();
        final form = state is SignUpInitial ? state : null;
        final loading = state is SignUpLoading || state is SignUpLeaving;
        // Back, by the button or the gesture, ends the session of an account
        // with the sign-up open (FR-019); while saving, it waits (rule 13).
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !loading) unawaited(viewModel.leave());
          },
          child: AuthLayout(
            onBack: loading ? null : () => unawaited(viewModel.leave()),
            bottom: HButton.primary(
              label: l10n.signUpSubmit,
              loading: loading,
              onPressed: loading ? null : () => _submit(viewModel),
            ),
            children: [
              AuthHeading(
                title: l10n.signUpTitle,
                subtitle: Text(l10n.signUpSubtitle),
              ),
              const SizedBox(height: HoreliaSpacing.s24),
              HTextField(
                label: l10n.nameLabel,
                controller: _name,
                enabled: !loading,
                valid: form?.nameValid ?? false,
                errorText: _nameError(l10n, form?.nameError),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                onChanged: viewModel.nameChanged,
              ),
              const SizedBox(height: HoreliaSpacing.s16),
              HTextField(
                label: l10n.phoneLabel,
                controller: _phone,
                enabled: !loading,
                prefixText: '+55',
                hintText: l10n.phoneHint,
                helperText: l10n.phoneHelp,
                errorText: _phoneError(l10n, form?.phoneError),
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                inputFormatters: const [PhoneInputFormatter()],
              ),
              const SizedBox(height: HoreliaSpacing.s24),
              HNotice(icon: HoreliaIcons.locked, message: l10n.signUpPrivacy),
              if (state case SignUpFailure(:final failure)) ...[
                const SizedBox(height: HoreliaSpacing.s16),
                FormMessage.failure(l10n, failure),
              ],
              const Spacer(),
            ],
          ),
        );
      },
    );
  }

  bool _filled = false;

  /// Fills the form once with what the account has, without undoing what
  /// she typed.
  void _fill(ClientProfileDraft draft) {
    if (_filled) return;
    _filled = true;
    if (_name.text.isEmpty) _name.text = draft.name;
    if (_phone.text.isEmpty) _phone.text = draft.phone;
  }

  String? _nameError(AppLocalizations l10n, ValidationReason? reason) =>
      switch (reason) {
        null => null,
        ValidationReason.required => l10n.nameErrorRequired,
        ValidationReason.fullNameRequired => l10n.nameErrorFull,
        ValidationReason.tooLong => l10n.nameErrorTooLong,
        _ => l10n.nameErrorInvalid,
      };

  String? _phoneError(AppLocalizations l10n, ValidationReason? reason) =>
      switch (reason) {
        null => null,
        ValidationReason.required => l10n.phoneErrorRequired,
        _ => l10n.phoneErrorInvalid,
      };
}
