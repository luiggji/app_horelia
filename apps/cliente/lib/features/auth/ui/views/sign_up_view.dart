import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_up_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_up_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/auth_layout.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/form_message.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/legal_text.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/phone_input_formatter.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Vamos nos conhecer (CLI-05): full name, mobile with WhatsApp, the age and
/// terms confirmation and the optional marketing consent.
class SignUpView extends StatelessWidget {
  const SignUpView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<SignUpViewModel>(),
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
  bool _adult = false;
  bool _marketing = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _submit(SignUpViewModel viewModel) => unawaited(
    viewModel.submit(
      name: _name.text,
      phone: _phone.text,
      adult: _adult,
      marketing: _marketing,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<SignUpViewModel, SignUpState>(
      listener: (context, state) {
        if (state is SignUpSuccess) {
          const PermissionRoute(kind: PermissionKind.location).go(context);
        }
      },
      builder: (context, state) {
        final viewModel = context.read<SignUpViewModel>();
        final form = state is SignUpInitial ? state : null;
        final loading = state is SignUpLoading;
        return AuthLayout(
          onBack: () => context.canPop()
              ? context.pop()
              : const SignInRoute().go(context),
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
            _CheckRow(
              value: _adult,
              semanticLabel: l10n.signUpAdultLabel,
              label: legalSpan(context, lead: l10n.signUpAdult),
              onChanged: loading
                  ? null
                  : (value) => setState(() => _adult = value),
            ),
            if (form?.adultMissing ?? false)
              Padding(
                padding: const EdgeInsets.only(top: HoreliaSpacing.s4),
                child: FormMessage(message: l10n.signUpAdultRequired),
              ),
            const SizedBox(height: HoreliaSpacing.s16),
            _CheckRow(
              value: _marketing,
              semanticLabel: l10n.signUpMarketing,
              label: TextSpan(text: l10n.signUpMarketing),
              onChanged: loading
                  ? null
                  : (value) => setState(() => _marketing = value),
            ),
            const SizedBox(height: HoreliaSpacing.s24),
            HNotice(icon: HoreliaIcons.locked, message: l10n.signUpPrivacy),
            if (state case SignUpFailure(:final failure)) ...[
              const SizedBox(height: HoreliaSpacing.s16),
              FormMessage.failure(l10n, failure),
            ],
            const Spacer(),
          ],
        );
      },
    );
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

/// A checkbox with its text; tapping the text also toggles it. The 24 box
/// lines up with the first line of the text.
class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.value,
    required this.semanticLabel,
    required this.label,
    required this.onChanged,
  });

  final bool value;
  final String semanticLabel;
  final InlineSpan label;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    // The box is 24 wide inside its 48 touch area: the area reaches 12 past
    // the box on each side, so the box lines up with the text's first line.
    const overhang = (HoreliaSizes.touchTarget - HCheckbox.boxSize) / 2;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: HCheckbox.boxSize + HoreliaSpacing.s12,
          ),
          child: ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onChanged == null ? null : () => onChanged!(!value),
              child: Text.rich(
                label,
                style: HoreliaTextStyles.body.copyWith(
                  color: colors.ink,
                  height: 22 / 14,
                ),
              ),
            ),
          ),
        ),
        PositionedDirectional(
          start: -overhang,
          top: -overhang,
          child: HCheckbox(
            value: value,
            semanticLabel: semanticLabel,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
