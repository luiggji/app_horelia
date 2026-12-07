import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/app/access/install_prompt.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/widgets/panel_banners.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The suggestion to install the panel (NGW-38, FR-039): "Instalar" in
/// Chrome and Edge, the steps of Safari on the iPhone, each with "Agora
/// não". It shows only when no banner of the panel does. Installed, it
/// marks the `install` item of [establishmentId] when [owner].
class InstallSuggestion extends StatelessWidget {
  const InstallSuggestion({
    required this.establishmentId,
    this.owner = false,
    super.key,
  });

  final String establishmentId;
  final bool owner;

  @override
  Widget build(BuildContext context) {
    if (!getIt.isRegistered<InstallPrompt>()) return const SizedBox.shrink();
    final prompt = getIt<InstallPrompt>();
    return BlocConsumer<InstallPrompt, InstallState>(
      bloc: prompt,
      listenWhen: (before, now) => !before.installed && now.installed,
      listener: (_, _) {
        if (owner) unawaited(prompt.markFor(establishmentId));
      },
      builder: (context, state) {
        if (state.installed && owner) {
          unawaited(prompt.markFor(establishmentId));
        }
        final l10n = AppLocalizations.of(context);
        return switch (state.offer) {
          InstallOffer.none => const SizedBox.shrink(),
          InstallOffer.prompt => PanelBanner(
            icon: HoreliaIcons.add,
            tone: PanelBannerTone.info,
            lead: l10n.installTitle,
            message: l10n.installMessage,
            actionLabel: l10n.installAction,
            primaryAction: true,
            onAction: () => unawaited(prompt.install()),
            dismissLabel: l10n.installNotNow,
            onDismiss: prompt.answer,
          ),
          InstallOffer.appleSteps => PanelBanner(
            icon: HoreliaIcons.share,
            tone: PanelBannerTone.info,
            lead: l10n.installAppleTitle,
            message: l10n.installAppleMessage,
            actionLabel: l10n.installAppleSee,
            onAction: () => unawaited(showAppleSteps(context, prompt)),
            dismissLabel: l10n.installNotNow,
            onDismiss: prompt.answer,
          ),
        };
      },
    );
  }
}

/// The steps of Safari in a sheet; with [prompt], "Entendi" and "Agora
/// não" both close the suggestion for good on this device.
Future<void> showAppleSteps(
  BuildContext context, [
  InstallPrompt? prompt,
]) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    Widget step(int number, String title, String hint) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s12,
      children: [
        CircleAvatar(
          radius: HoreliaSpacing.s16,
          backgroundColor: colors.babyPink,
          child: Text(
            '$number',
            style: HoreliaTextStyles.label.copyWith(color: colors.plum),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: HoreliaTextStyles.label.copyWith(color: colors.ink),
              ),
              Text(
                hint,
                style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
              ),
            ],
          ),
        ),
      ],
    );
    void close() {
      prompt?.answer();
      Navigator.of(context).pop();
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          HoreliaSpacing.s20,
          0,
          HoreliaSpacing.s20,
          HoreliaSpacing.bottomAction(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: HoreliaSpacing.s16,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.installAppleTitle,
                style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
              ),
            ),
            Text(
              l10n.installAppleIntro,
              style: HoreliaTextStyles.body.copyWith(color: colors.ink),
            ),
            step(1, l10n.installStep1Title, l10n.installStep1Hint),
            step(2, l10n.installStep2Title, l10n.installStep2Hint),
            step(3, l10n.installStep3Title, l10n.installStep3Hint),
            HButton.primary(label: l10n.installUnderstood, onPressed: close),
            if (prompt != null)
              HButton.text(label: l10n.installNotNow, onPressed: close),
          ],
        ),
      ),
    );
  },
);
