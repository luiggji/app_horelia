import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/router/entry_flow.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_state.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/form_message.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/legal_text.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The photo of the entry screen, official brand content (board F3).
const AssetImage entryPhoto = AssetImage('assets/entry/entrada.jpg');

/// Entrar (CLI-03, board `V2-CLI-03-Entrar-final-F3`): the photo with "Seu
/// tempo também é beleza." and the sheet with Google (not on the web
/// preview), Apple (only on the iPhone, ADR-0011), the code by e-mail and
/// "Continuar como convidada".
///
/// It is the first screen after the splash on a first opening, and the one a
/// guest sees when something asks for an account; then it has a back button
/// over the photo in place of "Continuar como convidada" and ends back on
/// that screen (`entry_flow.dart`).
class SignInView extends StatelessWidget {
  const SignInView({this.showApple, this.showGoogle, super.key});

  /// Shows "Continuar com Apple". Defaults to the iPhone only.
  final bool? showApple;

  /// Shows "Continuar com Google". Defaults to the phones: the web preview
  /// has no Google window (spec 003, T080).
  final bool? showGoogle;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<SignInViewModel>();
      unawaited(viewModel.load());
      return viewModel;
    },
    child: SignInContent(
      showApple: showApple ?? defaultTargetPlatform == TargetPlatform.iOS,
      showGoogle: showGoogle ?? !kIsWeb,
    ),
  );
}

class SignInContent extends StatelessWidget {
  const SignInContent({
    required this.showApple,
    this.showGoogle = true,
    super.key,
  });

  final bool showApple;
  final bool showGoogle;

  void _listen(BuildContext context, SignInState state) {
    switch (state) {
      case SignInSuccess(needsProfile: true):
        const SignUpRoute().pushReplacement(context);
      case SignInSuccess(needsProfile: false):
        goAfterSignIn(context);
      case SignInGuest():
        goAfterEntry(context);
      case SignInAlreadySignedIn():
        const HomeRoute().go(context);
      default:
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final hasCaller = entryHasCaller(context);
    return BlocConsumer<SignInViewModel, SignInState>(
      listener: _listen,
      builder: (context, state) {
        final viewModel = context.read<SignInViewModel>();
        final busy = state is SignInLoading ? state.busy : null;
        final idle = busy == null;
        String? badge(SignInMethod method) =>
            state.lastMethod == method ? l10n.signInLastUsed : null;
        // While signing in, neither the back button nor the gesture leaves
        // (rule 13).
        return PopScope(
          canPop: idle,
          child: Scaffold(
            body: HPhotoEntry(
              photo: entryPhoto,
              photoLabel: l10n.entryPhoto,
              title: l10n.entryTitle,
              subtitle: l10n.entrySubtitle,
              leading: hasCaller
                  ? HPhotoButton(
                      icon: HoreliaIcons.back,
                      label: l10n.back,
                      onPressed: idle ? () => context.pop() : null,
                    )
                  : null,
              sheet: [
                Center(
                  child: Semantics(
                    label: l10n.appTitle,
                    image: true,
                    child: const HBrandWordmark(height: _wordmark),
                  ),
                ),
                const SizedBox(height: HoreliaSpacing.s8),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.entryHeading,
                    textAlign: TextAlign.center,
                    style: HoreliaTextStyles.body.copyWith(
                      color: colors.plum,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: HoreliaSpacing.s16),
                if (showGoogle) ...[
                  HSocialButton(
                    provider: HSocialProvider.google,
                    label: l10n.signInGoogle,
                    badge: badge(SignInMethod.google),
                    loading: busy == SignInBusy.google,
                    onPressed: idle ? viewModel.signInWithGoogle : null,
                  ),
                  const SizedBox(height: HoreliaSpacing.s12),
                ],
                if (showApple) ...[
                  HSocialButton(
                    provider: HSocialProvider.apple,
                    label: l10n.signInApple,
                    badge: badge(SignInMethod.apple),
                    loading: busy == SignInBusy.apple,
                    onPressed: idle ? viewModel.signInWithApple : null,
                  ),
                  const SizedBox(height: HoreliaSpacing.s12),
                ],
                HSocialButton(
                  provider: HSocialProvider.email,
                  label: l10n.signInEmail,
                  badge: badge(SignInMethod.emailCode),
                  onPressed: idle
                      ? () => unawaited(const EmailRoute().push<void>(context))
                      : null,
                ),
                if (state case SignInFailure(:final failure)) ...[
                  const SizedBox(height: HoreliaSpacing.s12),
                  FormMessage.failure(l10n, failure),
                ],
                // Opened over another screen, she is already a guest: the
                // back button takes her back, so the guest action goes.
                if (hasCaller)
                  const SizedBox(height: HoreliaSpacing.s24)
                else ...[
                  const SizedBox(height: HoreliaSpacing.s8),
                  Center(
                    child: _GuestAction(
                      label: l10n.continueAsGuest,
                      loading: busy == SignInBusy.guest,
                      onPressed: idle ? viewModel.continueAsGuest : null,
                    ),
                  ),
                  const SizedBox(height: HoreliaSpacing.s8),
                ],
                LegalText(
                  lead: l10n.legalContinue,
                  breakAfterLead: true,
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// The height of the name at the top of the sheet.
  static const double _wordmark = 28;
}

/// "Continuar como convidada": a calm plum text action with a small arrow,
/// 48 tall, as wide as its text.
class _GuestAction extends StatelessWidget {
  const _GuestAction({
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  final String label;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, states) {
        final color = onPressed == null && !loading
            ? colors.muted
            : states.contains(WidgetState.pressed)
            ? colors.ink
            : colors.plum;
        return ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: HoreliaSizes.touchTarget,
            minHeight: HoreliaSizes.touchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: HoreliaSpacing.s8,
              children: [
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: HoreliaTextStyles.body.copyWith(
                      color: color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (loading)
                  const HRing(size: HoreliaSizes.iconSm)
                else
                  Icon(
                    HoreliaIcons.forward,
                    size: HoreliaSizes.iconSm,
                    color: color,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
