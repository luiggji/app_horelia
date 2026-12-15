import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/widgets/contact_horelia.dart';
import 'package:horelia_negocios/features/access/ui/view_models/human_check_view_model.dart';
import 'package:horelia_negocios/features/access/ui/view_models/sign_in_state.dart';
import 'package:horelia_negocios/features/access/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_negocios/features/access/ui/widgets/entry_layout.dart';
import 'package:horelia_negocios/features/access/ui/widgets/human_check_box.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// NGW-01, the e-mail step. [from] is where she was going (rule 16).
///
/// Spec 010 (T070): the entry check (Turnstile, off without its key), "Este
/// é o computador do salão", the notice when she comes from an invitation
/// and "só para convidados no beta" with the contact of Horélia.
class SignInView extends StatelessWidget {
  const SignInView({this.from, super.key});

  final String? from;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<SignInViewModel>()),
      BlocProvider(
        create: (_) => getIt.isRegistered<HumanCheckViewModel>()
            ? getIt<HumanCheckViewModel>()
            : HumanCheckViewModel(enabled: false),
      ),
    ],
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
  bool _sharedDevice = false;

  bool get _fromInvitation {
    final from = widget.from;
    return from != null &&
        (from.startsWith('/invite/') || from.startsWith('/join'));
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    final check = context.read<HumanCheckViewModel>().state;
    if (check.step != HumanCheckStep.off &&
        check.step != HumanCheckStep.ready) {
      return;
    }
    unawaited(
      context.read<SignInViewModel>().submit(
        _email.text,
        captchaToken: check.token,
        sharedDevice: _sharedDevice,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final siteKey = getIt.isRegistered<NegociosConfig>()
        ? getIt<NegociosConfig>().turnstileSiteKey
        : null;
    return BlocConsumer<SignInViewModel, SignInState>(
      listener: (context, state) async {
        // A token goes with one request only.
        if (state is SignInSent || state is SignInFailure) {
          context.read<HumanCheckViewModel>().used();
        }
        if (state is SignInSent) {
          await CodeRoute(
            from: widget.from,
            $extra: state.email,
          ).push<void>(context);
          if (context.mounted) context.read<SignInViewModel>().edit();
        }
      },
      builder: (context, state) {
        final check = context.watch<HumanCheckViewModel>().state;
        final sending = state is SignInSending;
        final error = switch (state) {
          SignInInvalidEmail() => l10n.signInEmailInvalid,
          SignInFailure(:final failure) when _isCheckRefusal(failure) =>
            '${l10n.humanCheckFailedLead} ${l10n.humanCheckFailedMessage}',
          SignInFailure(:final failure) => failureLine(l10n, failure),
          _ => null,
        };
        final checked =
            check.step == HumanCheckStep.off ||
            check.step == HumanCheckStep.ready;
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
                if (state case SignInInitial(deviceNotReady: true)) ...[
                  HAlert(
                    tone: HAlertTone.warning,
                    message: l10n.signInSharedDeviceFailed,
                    announce: true,
                  ),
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
                if (_fromInvitation) ...[
                  const SizedBox(height: HoreliaSpacing.s16),
                  HAlert(
                    icon: HoreliaIcons.email,
                    message: l10n.signInFromInvite,
                  ),
                ],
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
                    onSubmitted: (_) => _submit(context),
                  ),
                ),
                const SizedBox(height: HoreliaSpacing.s16),
                SharedDeviceToggle(
                  value: _sharedDevice,
                  onChanged: sending
                      ? null
                      : (value) => setState(() => _sharedDevice = value),
                ),
                const SizedBox(height: HoreliaSpacing.s16),
                if (siteKey != null && check.step != HumanCheckStep.off) ...[
                  HumanCheckStatus(step: check.step),
                  HumanCheckFrame(
                    siteKey: siteKey,
                    round: check.round,
                    visible: check.step == HumanCheckStep.challenge,
                    onToken: context.read<HumanCheckViewModel>().passed,
                    onChallenge: context
                        .read<HumanCheckViewModel>()
                        .needsChallenge,
                    onError: context.read<HumanCheckViewModel>().failed,
                    onExpired: context.read<HumanCheckViewModel>().again,
                  ),
                  const SizedBox(height: HoreliaSpacing.s12),
                ],
                if (check.step == HumanCheckStep.failed)
                  HButton.primary(
                    label: l10n.bannerRetry,
                    leadingIcon: HoreliaIcons.refresh,
                    onPressed: context.read<HumanCheckViewModel>().again,
                  )
                else if (check.step == HumanCheckStep.challenge)
                  Text(
                    l10n.humanCheckChallenge,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  )
                else
                  HButton.primary(
                    label: l10n.signInSubmit,
                    loading: sending,
                    onPressed: sending || !checked
                        ? null
                        : () => _submit(context),
                  ),
                const SizedBox(height: HoreliaSpacing.s16),
                Text(
                  l10n.signInNoAccess,
                  style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                ),
                const SizedBox(height: HoreliaSpacing.s8),
                Text(
                  l10n.signInBeta,
                  style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                ),
                const SizedBox(height: HoreliaSpacing.s8),
                const ContactHorelia(),
              ],
            ),
          ),
        );
      },
    );
  }

  /// The Auth refused the token of the check (the CAPTCHA of ADR-0039).
  static bool _isCheckRefusal(AppFailure failure) => switch (failure) {
    ServerFailure(:final code?) ||
    ConflictFailure(:final code?) => code.contains('captcha'),
    _ => false,
  };
}

/// "Este é o computador do salão" (FR-028, P2-A).
class SharedDeviceToggle extends StatelessWidget {
  const SharedDeviceToggle({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final change = onChanged;
    return MergeSemantics(
      child: InkWell(
        borderRadius: HoreliaRadii.fieldRadius,
        onTap: change == null ? null : () => change(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: HoreliaSizes.touchTarget,
          ),
          child: Row(
            spacing: HoreliaSpacing.s12,
            children: [
              HCheckbox(
                value: value,
                onChanged: change,
                semanticLabel: l10n.signInSharedDevice,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.signInSharedDevice,
                      style: HoreliaTextStyles.label.copyWith(
                        color: colors.ink,
                      ),
                    ),
                    Text(
                      l10n.signInSharedDeviceHint,
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The box "Conferindo que é uma pessoa", always with the look of Horélia,
/// never the service's (NGW-30-Entrar).
class HumanCheckStatus extends StatelessWidget {
  const HumanCheckStatus({required this.step, super.key});

  final HumanCheckStep step;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    if (step == HumanCheckStep.failed) {
      return HAlert(
        tone: HAlertTone.error,
        lead: l10n.humanCheckFailedLead,
        message: l10n.humanCheckFailedMessage,
        announce: true,
      );
    }
    final (lead, text) = switch (step) {
      HumanCheckStep.ready => (
        Icon(HoreliaIcons.success, color: colors.success),
        l10n.humanCheckDone,
      ),
      HumanCheckStep.challenge => (
        Icon(HoreliaIcons.privacy, color: colors.plum),
        l10n.humanCheckLabel,
      ),
      _ => (const HRing(size: HoreliaSizes.iconMd), l10n.humanCheckRunning),
    };
    return Semantics(
      liveRegion: true,
      label: text,
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: HoreliaSizes.touchTarget),
        padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: HoreliaRadii.fieldRadius,
          border: Border.all(color: colors.line),
        ),
        child: Row(
          spacing: HoreliaSpacing.s12,
          children: [
            lead,
            Expanded(
              child: Text(
                text,
                style: HoreliaTextStyles.body.copyWith(color: colors.ink),
              ),
            ),
            Icon(HoreliaIcons.privacy, color: colors.plum),
          ],
        ),
      ),
    );
  }
}
