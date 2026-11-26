import 'package:flutter/material.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/widgets/negocios_top_bar.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// The frame of NGW-01: the salon photo with the phrase on the left of a
/// wide screen, the form on the right, the legal links at the bottom. On a
/// phone, only the form.
class EntryLayout extends StatelessWidget {
  const EntryLayout({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final wide = HAgendaScale.isWide(context);
    final form = SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: HoreliaSpacing.s24,
                  vertical: HoreliaSpacing.s32,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: NegociosBrand(),
                      ),
                      const SizedBox(height: HoreliaSpacing.s32),
                      child,
                    ],
                  ),
                ),
              ),
            ),
          ),
          const _LegalLinks(),
          SizedBox(height: HoreliaSpacing.bottomAction(context)),
        ],
      ),
    );
    return Scaffold(
      backgroundColor: colors.offWhite,
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Expanded(flex: 15, child: _EntryPhoto()),
                Expanded(flex: 17, child: form),
              ],
            )
          : form,
    );
  }
}

class _EntryPhoto extends StatelessWidget {
  const _EntryPhoto();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/entry/entrada.jpg',
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                colors.plum.withValues(alpha: 0),
                colors.plum.withValues(alpha: 0.72),
              ],
              stops: const [0.5, 1],
            ),
          ),
        ),
        Positioned(
          left: 48,
          right: 48,
          bottom: 48,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: HoreliaSpacing.s12,
            children: [
              Text(
                l10n.signInPhotoTitle,
                style: HoreliaTextStyles.displayMd.copyWith(
                  color: colors.white,
                ),
              ),
              Text(
                l10n.signInPhotoMessage,
                style: HoreliaTextStyles.bodyLg.copyWith(color: colors.white),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegalLinks extends StatefulWidget {
  const _LegalLinks();

  @override
  State<_LegalLinks> createState() => _LegalLinksState();
}

class _LegalLinksState extends State<_LegalLinks> {
  bool _soon = false;

  Future<void> _open(Uri? url) async {
    if (url == null) {
      setState(() => _soon = true);
      return;
    }
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final config = getIt.isRegistered<NegociosConfig>()
        ? getIt<NegociosConfig>()
        : const NegociosConfig();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_soon)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s24),
            child: Text(
              l10n.linkSoon,
              textAlign: TextAlign.center,
              style: HoreliaTextStyles.caption.copyWith(
                color: HoreliaColors.of(context).muted,
              ),
            ),
          ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: HoreliaSpacing.s8,
          children: [
            HButton.text(
              label: l10n.privacyLink,
              onPressed: () => _open(config.privacyUrl),
            ),
            HButton.text(
              label: l10n.termsLink,
              onPressed: () => _open(config.termsUrl),
            ),
          ],
        ),
      ],
    );
  }
}
