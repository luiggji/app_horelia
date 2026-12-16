import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/web/browser.dart';
import 'package:horelia_negocios/app/widgets/contact_horelia.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/security/domain/entities/second_step.dart';
import 'package:horelia_negocios/features/security/ui/view_models/enroll_view_model.dart';
import 'package:horelia_negocios/features/security/ui/view_models/second_step_state.dart';
import 'package:horelia_negocios/features/security/ui/view_models/verify_view_model.dart';
import 'package:horelia_negocios/features/security/ui/widgets/qr_image.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Back to [from] once the second step is done, the gate read again so it
/// lets her through; without a place, the choice of the salon.
Future<void> leaveSecondStep(BuildContext context, String? from) async {
  final back = safeReturn(from);
  final salon = back == null ? null : salonIdOf(Uri.parse(back));
  if (salon != null && getIt.isRegistered<AccessGate>()) {
    await getIt<AccessGate>().refresh(salon);
  }
  if (!context.mounted) return;
  context.go(back ?? EstablishmentsRoute.path);
}

/// The centered frame of the steps of the entry (NGW-31).
class _StepFrame extends StatelessWidget {
  const _StepFrame({
    required this.child,
    this.width = 640,
    this.locked = false,
  });

  final Widget child;
  final double width;
  final bool locked;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !locked,
    child: Scaffold(
      backgroundColor: HoreliaColors.of(context).offWhite,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(HoreliaSpacing.s20),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: width),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _overline(BuildContext context, String text) => Text(
  text.toUpperCase(),
  style: HoreliaTextStyles.overline.copyWith(
    color: HoreliaColors.of(context).muted,
  ),
);

Widget _title(BuildContext context, String text) => Semantics(
  header: true,
  child: Text(
    text,
    style: HoreliaTextStyles.titleLg.copyWith(
      color: HoreliaColors.of(context).plum,
    ),
  ),
);

Widget _lead(BuildContext context, String text) => Text(
  text,
  style: HoreliaTextStyles.bodyLg.copyWith(
    color: HoreliaColors.of(context).ink,
  ),
);

/// NGW-31, creating the second step. [optional]: the professional turning
/// it on by choice (FR-024).
class SecondStepEnrollPage extends StatelessWidget {
  const SecondStepEnrollPage({this.from, this.optional = false, super.key});

  final String? from;
  final bool optional;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<EnrollViewModel>();
      unawaited(viewModel.start());
      return viewModel;
    },
    child: _Enroll(from: from, optional: optional),
  );
}

class _Enroll extends StatefulWidget {
  const _Enroll({required this.from, required this.optional});

  final String? from;
  final bool optional;

  @override
  State<_Enroll> createState() => _EnrollState();
}

class _EnrollState extends State<_Enroll> {
  final TextEditingController _code = TextEditingController();
  bool _kept = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<EnrollViewModel, EnrollState>(
      listener: (context, state) {
        if (state case EnrollScanning(wrongCode: true)) _code.clear();
        if (state is EnrollCodes) {
          HToast.show(context, message: l10n.secondStepEnrolled);
        }
      },
      builder: (context, state) {
        final viewModel = context.read<EnrollViewModel>();
        return _StepFrame(
          width: state is EnrollCodes ? 640 : 760,
          locked: state is EnrollConfirming,
          child: switch (state) {
            EnrollLoading() => Semantics(
              label: l10n.loading,
              liveRegion: true,
              excludeSemantics: true,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: HoreliaSpacing.s12,
                children: [
                  HSkeleton(width: 200, height: 12),
                  HSkeleton(width: 320, height: 28),
                  HSkeleton(height: 220, borderRadius: HoreliaRadii.cardRadius),
                ],
              ),
            ),
            EnrollFailure(:final failure) => _FailureCard(
              failure: failure,
              onRetry: () => unawaited(viewModel.start()),
            ),
            EnrollScanning() || EnrollConfirming() => _Scan(
              state: state,
              code: _code,
              optional: widget.optional,
              onEdit: viewModel.edit,
              onConfirm: () => unawaited(viewModel.confirm(_code.text)),
            ),
            EnrollCodes(:final codes) => _Codes(
              codes: codes,
              kept: _kept,
              onKept: (value) => setState(() => _kept = value),
              onDone: _kept
                  ? () => unawaited(leaveSecondStep(context, widget.from))
                  : null,
            ),
            EnrollCodesFailed(:final failure) => _FailureCard(
              failure: failure,
              onRetry: () => unawaited(viewModel.retryCodes()),
            ),
          },
        );
      },
    );
  }
}

class _Scan extends StatelessWidget {
  const _Scan({
    required this.state,
    required this.code,
    required this.optional,
    required this.onEdit,
    required this.onConfirm,
  });

  final EnrollState state;
  final TextEditingController code;
  final bool optional;
  final VoidCallback onEdit;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final confirming = state is EnrollConfirming;
    final enrollment = switch (state) {
      EnrollScanning(:final enrollment) ||
      EnrollConfirming(:final enrollment) => enrollment,
      _ => null,
    }!;
    final scanning = state is EnrollScanning ? state as EnrollScanning : null;
    final locked = scanning?.lockedUntil;
    final failure = scanning?.failure;
    Widget step(int number, String title, String hint, [Widget? extra]) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s12,
      children: [
        ExcludeSemantics(
          child: CircleAvatar(
            radius: 14,
            backgroundColor: colors.babyPink,
            child: Text(
              '$number',
              style: HoreliaTextStyles.label.copyWith(color: colors.plum),
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: HoreliaSpacing.s4,
            children: [
              Text(
                title,
                style: HoreliaTextStyles.label.copyWith(color: colors.ink),
              ),
              Text(
                hint,
                style: HoreliaTextStyles.body.copyWith(color: colors.muted),
              ),
              ?extra,
            ],
          ),
        ),
      ],
    );
    final key = Row(
      spacing: HoreliaSpacing.s8,
      children: [
        Flexible(
          // Text she can select, not a field: "Copiar" is the control, and
          // a read-only field would be a target of 22 px (T114).
          child: Semantics(
            label: l10n.secondStepKeyLabel,
            container: true,
            child: SelectionArea(
              child: Text(
                _grouped(enrollment.secret),
                style: HoreliaTextStyles.label.copyWith(
                  color: colors.ink,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ),
        _CopyButton(text: enrollment.secret),
      ],
    );
    final steps = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s20,
      children: [
        step(1, l10n.secondStepStep1Title, l10n.secondStepStep1Hint),
        step(2, l10n.secondStepStep2Title, l10n.secondStepStep2Hint, key),
        step(
          3,
          l10n.secondStepStep3Title,
          l10n.secondStepStep3Hint,
          Padding(
            padding: const EdgeInsets.only(top: HoreliaSpacing.s8),
            child: HCodeField(
              semanticLabel: l10n.secondStepCodeLabel,
              controller: code,
              enabled: !confirming && locked == null,
              hasError: scanning?.wrongCode ?? false,
              onChanged: (_) => onEdit(),
              onCompleted: (_) => onConfirm(),
            ),
          ),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _overline(context, l10n.secondStepEnrollOverline),
        const SizedBox(height: HoreliaSpacing.s4),
        _title(context, l10n.secondStepEnrollTitle),
        const SizedBox(height: HoreliaSpacing.s8),
        _lead(context, optional ? l10n.secondStepWhyPro : l10n.secondStepWhy),
        const SizedBox(height: HoreliaSpacing.s20),
        HCard(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final qr = QrImage(
                data: enrollment.qrCode,
                label: l10n.secondStepQrLabel,
              );
              if (constraints.maxWidth < 520) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: HoreliaSpacing.s20,
                  children: [
                    Center(child: qr),
                    steps,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: HoreliaSpacing.s24,
                children: [
                  qr,
                  Expanded(child: steps),
                ],
              );
            },
          ),
        ),
        if (scanning?.wrongCode ?? false) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          HAlert(
            tone: HAlertTone.error,
            message: l10n.secondStepWrongCode,
            announce: true,
          ),
        ],
        if (locked != null) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          HAlert(
            tone: HAlertTone.warning,
            lead: l10n.secondStepLockedTitle,
            message: l10n.secondStepLockedMessage(_lockTime(locked)),
            announce: true,
          ),
        ],
        if (failure != null) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          HAlert(
            tone: HAlertTone.error,
            message: failure is NetworkFailure
                ? l10n.secondStepOfflineMessage
                : failureLine(l10n, failure),
            announce: true,
          ),
        ],
        const SizedBox(height: HoreliaSpacing.s20),
        Wrap(
          spacing: HoreliaSpacing.s16,
          runSpacing: HoreliaSpacing.s8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            HButton.primary(
              label: confirming
                  ? l10n.secondStepConfirming
                  : l10n.secondStepConfirm,
              loading: confirming,
              onPressed: confirming || locked != null ? null : onConfirm,
            ),
            if (!optional)
              Text(
                l10n.secondStepRequiredNote,
                style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
              ),
          ],
        ),
      ],
    );
  }

  /// The key in groups of four, easier to type.
  static String _grouped(String secret) {
    final groups = <String>[];
    for (var i = 0; i < secret.length; i += 4) {
      groups.add(
        secret.substring(i, i + 4 > secret.length ? secret.length : i + 4),
      );
    }
    return groups.join(' ');
  }
}

/// The end of a lock, in the salon's zone (São Paulo in the beta).
String _lockTime(DateTime until) =>
    formatInstant(until, EstablishmentTimeZone.saoPaulo);

class _CopyButton extends StatefulWidget {
  const _CopyButton({required this.text});

  final String text;

  @override
  State<_CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<_CopyButton> {
  bool _copied = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return HButton.outline(
      label: _copied ? l10n.secondStepCopied : l10n.secondStepCopy,
      size: HButtonSize.compact,
      leadingIcon: _copied ? HoreliaIcons.selected : HoreliaIcons.document,
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: widget.text));
        if (mounted) setState(() => _copied = true);
      },
    );
  }
}

class _Codes extends StatelessWidget {
  const _Codes({
    required this.codes,
    required this.kept,
    required this.onKept,
    required this.onDone,
  });

  final RecoveryCodes codes;
  final bool kept;
  final ValueChanged<bool> onKept;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _overline(context, l10n.secondStepCodesOverline),
        const SizedBox(height: HoreliaSpacing.s4),
        _title(context, l10n.secondStepCodesTitle),
        const SizedBox(height: HoreliaSpacing.s8),
        _lead(context, l10n.secondStepCodesMessage),
        const SizedBox(height: HoreliaSpacing.s20),
        HCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: HoreliaSpacing.s16,
            children: [
              Semantics(
                label: l10n.secondStepCodesLabel,
                container: true,
                child: SelectionArea(
                  child: Wrap(
                    spacing: HoreliaSpacing.s24,
                    runSpacing: HoreliaSpacing.s8,
                    children: [
                      for (final code in codes.codes)
                        SizedBox(
                          width: 120,
                          child: Text(
                            code,
                            style: HoreliaTextStyles.label.copyWith(
                              color: colors.ink,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Wrap(
                spacing: HoreliaSpacing.s8,
                children: [
                  _CopyButton(text: codes.asText()),
                  HButton.outline(
                    label: l10n.secondStepDownload,
                    size: HButtonSize.compact,
                    leadingIcon: HoreliaIcons.document,
                    onPressed: () =>
                        (getIt.isRegistered<Browser>()
                                ? getIt<Browser>()
                                : currentBrowser())
                            .download(
                              'horelia-codigos.txt',
                              _codesFile(l10n, codes),
                            ),
                  ),
                ],
              ),
              HAlert(
                tone: HAlertTone.warning,
                message: l10n.secondStepCodesWarning,
              ),
              MergeSemantics(
                child: InkWell(
                  onTap: () => onKept(!kept),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: HoreliaSizes.touchTarget,
                    ),
                    child: Row(
                      spacing: HoreliaSpacing.s12,
                      children: [
                        HCheckbox(
                          value: kept,
                          onChanged: onKept,
                          semanticLabel: l10n.secondStepCodesSaved,
                        ),
                        Text(
                          l10n.secondStepCodesSaved,
                          style: HoreliaTextStyles.label.copyWith(
                            color: colors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s20),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: HButton.primary(
            label: l10n.secondStepCodesDone,
            onPressed: onDone,
          ),
        ),
      ],
    );
  }
}

/// The file of "Baixar": a line on what it is, then the codes.
String _codesFile(AppLocalizations l10n, RecoveryCodes codes) =>
    '${l10n.secondStepCodesFile}\n\n${codes.asText()}\n';

class _FailureCard extends StatelessWidget {
  const _FailureCard({required this.failure, required this.onRetry});

  final AppFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final offline = failure is NetworkFailure;
    return HStateView(
      icon: offline ? HoreliaIcons.offline : HoreliaIcons.error,
      title: offline
          ? l10n.secondStepOfflineTitle
          : failureMessage(l10n, failure).title,
      message: offline
          ? l10n.secondStepOfflineMessage
          : failureMessage(l10n, failure).message,
      actionLabel: l10n.bannerRetry,
      onAction: onRetry,
    );
  }
}

/// NGW-31, the second step on the entry: the code of the app, a recovery
/// code, or the way to Horélia when both are lost.
class SecondStepVerifyPage extends StatelessWidget {
  const SecondStepVerifyPage({this.from, super.key});

  final String? from;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<VerifyViewModel>(),
    child: _Verify(from: from),
  );
}

class _Verify extends StatefulWidget {
  const _Verify({required this.from});

  final String? from;

  @override
  State<_Verify> createState() => _VerifyState();
}

class _VerifyState extends State<_Verify> {
  final TextEditingController _code = TextEditingController();
  final TextEditingController _recovery = TextEditingController();
  bool _lost = false;

  @override
  void dispose() {
    _code.dispose();
    _recovery.dispose();
    super.dispose();
  }

  /// Her role in the salon she was going to, as the gate last read it.
  MembershipRole? get _role {
    final back = safeReturn(widget.from);
    final salon = back == null ? null : salonIdOf(Uri.parse(back));
    if (salon == null || !getIt.isRegistered<AccessGate>()) return null;
    return getIt<AccessGate>().current(salon)?.role;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocConsumer<VerifyViewModel, VerifyState>(
      listener: (context, state) {
        if (state case VerifyReady(wrongCode: true)) _code.clear();
        if (state is VerifyDone) {
          unawaited(leaveSecondStep(context, widget.from));
        }
      },
      builder: (context, state) {
        final viewModel = context.read<VerifyViewModel>();
        final checking = state is VerifyChecking;
        final mode = switch (state) {
          VerifyReady(:final mode) || VerifyChecking(:final mode) => mode,
          _ => VerifyMode.app,
        };
        final ready = state is VerifyReady ? state : null;
        final failure = ready?.failure;
        final body = switch (state) {
          VerifyLocked(:final until) => _Notice(
            icon: HoreliaIcons.locked,
            title: l10n.secondStepLockedTitle,
            message: l10n.secondStepLockedMessage(_lockTime(until)),
            // The lock holds every attempt, recovery codes included
            // (FR-025, answer of 07/12/2026).
            actions: [
              HButton.outline(
                label: l10n.bannerRetry,
                size: HButtonSize.compact,
                onPressed: viewModel.unlock,
              ),
              HButton.text(
                label: l10n.secondStepLostAll,
                size: HButtonSize.compact,
                onPressed: () {
                  viewModel.unlock();
                  setState(() => _lost = true);
                },
              ),
            ],
          ),
          VerifyRecovered() => _Notice(
            icon: HoreliaIcons.privacy,
            title: l10n.secondStepRecoveryUsedTitle,
            message: _role == MembershipRole.professional
                ? l10n.secondStepRecoveryUsedProMessage
                : l10n.secondStepRecoveryUsedMessage,
            actions: [
              HButton.primary(
                label: _role == MembershipRole.professional
                    ? l10n.secondStepGoToAgenda
                    : l10n.secondStepCreateAgain,
                size: HButtonSize.compact,
                // The reset ended this session too: she enters again.
                onPressed: () => unawaited(viewModel.signInAgain()),
              ),
            ],
          ),
          _ when _lost => _Notice(
            icon: HoreliaIcons.chat,
            title: l10n.secondStepLostTitle,
            message: l10n.secondStepLostMessage,
            actions: [
              const ContactHorelia(),
              HButton.text(
                label: l10n.secondStepUseApp,
                size: HButtonSize.compact,
                onPressed: () => setState(() => _lost = false),
              ),
            ],
          ),
          _ => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: colors.babyPink,
                child: Icon(HoreliaIcons.privacy, color: colors.plum),
              ),
              const SizedBox(height: HoreliaSpacing.s16),
              _title(
                context,
                mode == VerifyMode.app
                    ? l10n.secondStepVerifyTitle
                    : l10n.secondStepRecoveryTitle,
              ),
              const SizedBox(height: HoreliaSpacing.s8),
              _lead(
                context,
                mode == VerifyMode.app
                    ? l10n.secondStepVerifyMessage
                    : l10n.secondStepRecoveryLabel,
              ),
              const SizedBox(height: HoreliaSpacing.s20),
              if (mode == VerifyMode.app)
                HCodeField(
                  semanticLabel: l10n.secondStepCodeLabel,
                  controller: _code,
                  autofocus: true,
                  enabled: !checking,
                  hasError: ready?.wrongCode ?? false,
                  onChanged: (_) => viewModel.edit(),
                  onCompleted: (code) => unawaited(viewModel.verify(code)),
                )
              else
                HTextField(
                  label: l10n.secondStepRecoveryLabel,
                  controller: _recovery,
                  autofocus: true,
                  enabled: !checking,
                  textInputAction: TextInputAction.done,
                  errorText: ready?.wrongCode ?? false
                      ? l10n.secondStepRecoveryWrong
                      : null,
                  onChanged: (_) => viewModel.edit(),
                  onSubmitted: (code) => unawaited(viewModel.recover(code)),
                ),
              if (mode == VerifyMode.app && (ready?.wrongCode ?? false)) ...[
                const SizedBox(height: HoreliaSpacing.s8),
                HAlert(
                  tone: HAlertTone.error,
                  message: l10n.secondStepWrongCode,
                  announce: true,
                ),
              ],
              if (failure != null) ...[
                const SizedBox(height: HoreliaSpacing.s8),
                HAlert(
                  tone: HAlertTone.error,
                  message: failure is NetworkFailure
                      ? l10n.secondStepOfflineMessage
                      : failureLine(l10n, failure),
                  announce: true,
                ),
              ],
              const SizedBox(height: HoreliaSpacing.s16),
              HButton.primary(
                label: checking
                    ? l10n.secondStepConfirming
                    : mode == VerifyMode.app
                    ? l10n.secondStepConfirm
                    : l10n.secondStepRecoveryEnter,
                loading: checking,
                onPressed: checking
                    ? null
                    : () => unawaited(
                        mode == VerifyMode.app
                            ? viewModel.verify(_code.text)
                            : viewModel.recover(_recovery.text),
                      ),
              ),
              const SizedBox(height: HoreliaSpacing.s12),
              Text(
                l10n.secondStepVerifyAgain,
                style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
              ),
              const SizedBox(height: HoreliaSpacing.s8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: HButton.text(
                  label: mode == VerifyMode.app
                      ? l10n.secondStepUseRecovery
                      : l10n.secondStepUseApp,
                  size: HButtonSize.compact,
                  onPressed: checking
                      ? null
                      : () => viewModel.useMode(
                          mode == VerifyMode.app
                              ? VerifyMode.recovery
                              : VerifyMode.app,
                        ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: HButton.text(
                  label: l10n.secondStepLostAll,
                  size: HButtonSize.compact,
                  onPressed: checking
                      ? null
                      : () => setState(() => _lost = true),
                ),
              ),
            ],
          ),
        };
        return _StepFrame(width: 440, locked: checking, child: body);
      },
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.icon,
    required this.title,
    required this.message,
    required this.actions,
  });

  final IconData icon;
  final String title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            spacing: HoreliaSpacing.s12,
            children: [
              Icon(icon, color: colors.plum),
              Expanded(
                child: Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(
                    title,
                    style: HoreliaTextStyles.titleMd.copyWith(
                      color: colors.plum,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: HoreliaSpacing.s8),
          Text(
            message,
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
          const SizedBox(height: HoreliaSpacing.s16),
          Wrap(
            spacing: HoreliaSpacing.s8,
            runSpacing: HoreliaSpacing.s8,
            children: actions,
          ),
        ],
      ),
    );
  }
}
