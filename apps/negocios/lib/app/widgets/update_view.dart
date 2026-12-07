import 'package:flutter/material.dart';
import 'package:horelia_negocios/app/access/panel_watch.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// "Atualizando antes de continuar" (NGW-38): this build no longer works
/// (`client_outdated`, FR-040). The drafts of the forms are kept and the
/// page reloads on [from], where she was going.
class UpdateView extends StatefulWidget {
  const UpdateView({required this.from, super.key});

  /// Where she was going; the reload opens it.
  final String from;

  @override
  State<UpdateView> createState() => _UpdateViewState();
}

class _UpdateViewState extends State<UpdateView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  void _update() {
    if (!mounted || !getIt.isRegistered<VersionWatch>()) return;
    getIt<VersionWatch>().update(widget.from);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Scaffold(
      backgroundColor: colors.offWhite,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(HoreliaSpacing.s24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: HCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      spacing: HoreliaSpacing.s12,
                      children: [
                        Icon(HoreliaIcons.refresh, color: colors.plum),
                        Expanded(
                          child: Semantics(
                            header: true,
                            liveRegion: true,
                            child: Text(
                              l10n.panelUpdatingTitle,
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
                      l10n.panelUpdatingMessage,
                      style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                    ),
                    const SizedBox(height: HoreliaSpacing.s16),
                    HButton.outline(
                      label: l10n.panelUpdateNow,
                      leadingIcon: HoreliaIcons.refresh,
                      onPressed: _update,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
