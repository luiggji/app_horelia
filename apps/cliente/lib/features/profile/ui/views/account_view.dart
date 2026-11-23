import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/failure_messages.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/app/widgets/rows_skeleton.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/phone_input_formatter.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/account_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/account_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/views/profile_topic_view.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Meus dados (CLI-61): the name and the mobile number can be changed; the
/// e-mail and the ways of signing in are shown.
class AccountView extends StatelessWidget {
  const AccountView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<AccountViewModel>();
      unawaited(viewModel.load());
      return viewModel;
    },
    child: const AccountContent(),
  );
}

class AccountContent extends StatefulWidget {
  const AccountContent({super.key});

  @override
  State<AccountContent> createState() => _AccountContentState();
}

class _AccountContentState extends State<AccountContent> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _email = TextEditingController();
  bool _filled = false;

  @override
  void initState() {
    super.initState();
    _fill(context.read<AccountViewModel>().state);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  /// Puts the saved name and number in the fields, once: after that the
  /// fields belong to what she types.
  void _fill(AccountState state) {
    if (_filled || state is! AccountForm) return;
    _filled = true;
    _name.text = state.account.name.value;
    _phone.text = state.account.phone.formatted;
    _email.text = state.account.email;
  }

  void _close() =>
      context.canPop() ? context.pop() : const ProfileRoute().go(context);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<AccountViewModel, AccountState>(
      listener: (context, state) {
        _fill(state);
        if (state is AccountSaved) {
          HToast.show(context, message: l10n.accountSaved);
          _close();
        }
      },
      builder: (context, state) {
        final viewModel = context.read<AccountViewModel>();
        final form = switch (state) {
          AccountForm() => state,
          // The form stays as it was while the screen closes.
          AccountSaved(:final account) => AccountForm(account),
          _ => null,
        };
        return Scaffold(
          appBar: HTopBar.inner(title: l10n.profileMyData, onBack: _close),
          body: switch (state) {
            AccountInitial() || AccountLoading() => RowsSkeleton(
              label: l10n.loading,
              groups: const [3, 2],
            ),
            AccountFailure(:final failure) => () {
              final message = failureMessage(l10n, failure);
              return Center(
                child: SingleChildScrollView(
                  child: HStateView(
                    icon: message.icon,
                    title: message.title,
                    message: message.message,
                    actionLabel: l10n.tryAgain,
                    onAction: viewModel.load,
                  ),
                ),
              );
            }(),
            AccountForm() || AccountSaved() => _form(context, l10n, form!),
          },
          bottomNavigationBar: form == null
              ? null
              : HActionBar(
                  children: [
                    Expanded(
                      child: HButton.primary(
                        label: form.saving ? l10n.saving : l10n.save,
                        loading: form.saving,
                        onPressed: state is AccountSaved
                            ? null
                            : () => unawaited(
                                viewModel.submit(
                                  name: _name.text,
                                  phone: _phone.text,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _form(BuildContext context, AppLocalizations l10n, AccountForm form) {
    final account = form.account;
    final photo = account.photoRef;
    final editable = !form.saving;
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s4,
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s24,
      ),
      children: [
        Row(
          spacing: HoreliaSpacing.s16,
          children: [
            if (photo != null)
              HAvatar(image: imageFromRef(photo), size: 72)
            else
              const HIconBadge(icon: HoreliaIcons.profile, size: 72),
            Flexible(
              child: HLink(
                icon: HoreliaIcons.photo,
                label: l10n.accountChangePhoto,
                onPressed: () => unawaited(
                  const ProfileTopicRoute(topic: ProfileTopic.changePhoto)
                      .push<void>(context),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: HoreliaSpacing.s20),
        if (form.saveFailure != null) ...[
          HAlert(
            tone: HAlertTone.error,
            lead: l10n.accountSaveFailedLead,
            message: l10n.accountSaveFailedMessage,
            announce: true,
          ),
          const SizedBox(height: HoreliaSpacing.s16),
        ],
        HTextField(
          label: l10n.nameLabel,
          controller: _name,
          enabled: editable,
          errorText: _nameError(l10n, form.nameError),
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
        ),
        const SizedBox(height: HoreliaSpacing.s16),
        HTextField(
          label: l10n.phoneLabel,
          controller: _phone,
          enabled: editable,
          prefixText: '+55',
          hintText: l10n.phoneHint,
          helperText: l10n.accountPhoneHelp,
          errorText: _phoneError(l10n, form.phoneError),
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.telephoneNumberNational],
          inputFormatters: const [PhoneInputFormatter()],
        ),
        const SizedBox(height: HoreliaSpacing.s16),
        HTextField(
          label: l10n.emailLabel,
          controller: _email,
          enabled: false,
          helperText: l10n.accountEmailHelp,
        ),
        const SizedBox(height: HoreliaSpacing.s20),
        HGroupLabel(label: l10n.accountSignInMethods),
        const SizedBox(height: HoreliaSpacing.s8),
        HListGroup(
          children: [
            for (final method in SignInMethod.values)
              if (account.signInMethods.contains(method))
                HSettingsRow(
                  leading: switch (method) {
                    SignInMethod.google => const HSocialMark(
                      provider: HSocialProvider.google,
                    ),
                    SignInMethod.apple => const HSocialMark(
                      provider: HSocialProvider.apple,
                    ),
                    SignInMethod.emailCode => Icon(
                      HoreliaIcons.email,
                      size: HoreliaSizes.iconMd,
                      color: HoreliaColors.of(context).plum,
                    ),
                  },
                  title: l10n.signInMethodName(method.name),
                  trailing: HTag(
                    label: l10n.accountLinked,
                    tone: HTagTone.success,
                  ),
                ),
          ],
        ),
      ],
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
