import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Puts the demo panel button over the app (dev and stg builds only; spec 002,
/// FR-006). The button can be dragged out of the way and opens a sheet with
/// the scenarios, the session and "recomeçar".
class DemoPanelHost extends StatefulWidget {
  const DemoPanelHost({
    required this.controller,
    required this.navigatorKey,
    required this.onSessionChanged,
    required this.onRestart,
    required this.child,
    super.key,
  });

  final DemoController controller;

  /// The root navigator, to open the sheet above every screen.
  final GlobalKey<NavigatorState> navigatorKey;

  /// Called after the session changes in the panel.
  final VoidCallback onSessionChanged;

  /// Called after "recomeçar", with the demonstration already reset.
  final VoidCallback onRestart;

  final Widget child;

  @override
  State<DemoPanelHost> createState() => _DemoPanelHostState();
}

class _DemoPanelHostState extends State<DemoPanelHost> {
  // Distance of the button from the bottom-right corner, above the tab bar.
  Offset _fromCorner = const Offset(
    HoreliaSpacing.s12,
    HoreliaSizes.bottomBar + HoreliaSpacing.s32,
  );

  void _drag(DragUpdateDetails details, Size screen) {
    setState(() {
      // Keeps the whole button on screen.
      const size = HoreliaSizes.touchTarget;
      _fromCorner = Offset(
        (_fromCorner.dx - details.delta.dx).clamp(
          0,
          math.max(0, screen.width - size),
        ),
        (_fromCorner.dy - details.delta.dy).clamp(
          0,
          math.max(0, screen.height - size),
        ),
      );
    });
  }

  Future<void> _open() async {
    final context = widget.navigatorKey.currentContext;
    if (context == null) return;
    final l10n = AppLocalizations.of(context);
    await HBottomSheet.show<void>(
      context,
      title: l10n.demoPanelTitle,
      message: l10n.demoPanelMessage,
      children: [
        DemoPanelContent(
          controller: widget.controller,
          onSessionChanged: () {
            Navigator.of(context).pop();
            widget.onSessionChanged();
          },
          onRestart: () {
            Navigator.of(context).pop();
            widget.controller.reset();
            widget.onRestart();
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    return Stack(
      children: [
        widget.child,
        Positioned(
          right: _fromCorner.dx,
          bottom: _fromCorner.dy,
          child: GestureDetector(
            onPanUpdate: (details) => _drag(details, screen),
            child: _DemoButton(onPressed: _open),
          ),
        ),
      ],
    );
  }
}

class _DemoButton extends StatelessWidget {
  const _DemoButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      semanticLabel: AppLocalizations.of(context).demoPanelButton,
      builder: (context, states) => SizedBox.square(
        dimension: HoreliaSizes.touchTarget,
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.plum.withValues(alpha: 0.88),
              shape: BoxShape.circle,
              boxShadow: HoreliaShadows.raised,
            ),
            child: Padding(
              padding: const EdgeInsets.all(HoreliaSpacing.s8),
              child: Icon(
                HoreliaIcons.filters,
                size: HoreliaSizes.iconMd,
                color: colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The content of the demo sheet: scenario, session and "recomeçar".
class DemoPanelContent extends StatelessWidget {
  const DemoPanelContent({
    required this.controller,
    required this.onSessionChanged,
    required this.onRestart,
    super.key,
  });

  final DemoController controller;
  final VoidCallback onSessionChanged;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final heading = HoreliaTextStyles.label.copyWith(color: colors.plum);

    String scenarioLabel(DemoScenario scenario) => switch (scenario) {
      DemoScenario.normal => l10n.demoScenarioNormal,
      DemoScenario.loading => l10n.demoScenarioLoading,
      DemoScenario.empty => l10n.demoScenarioEmpty,
      DemoScenario.offline => l10n.demoScenarioOffline,
      DemoScenario.error => l10n.demoScenarioError,
      DemoScenario.slotUnavailable => l10n.demoScenarioSlotUnavailable,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: HoreliaSpacing.s12,
      children: [
        Text(l10n.demoScenarioTitle, style: heading),
        ValueListenableBuilder(
          valueListenable: controller.scenario,
          builder: (context, current, _) => Wrap(
            spacing: HoreliaSpacing.s8,
            runSpacing: HoreliaSpacing.s8,
            children: [
              for (final scenario in DemoScenario.values)
                HChip(
                  label: scenarioLabel(scenario),
                  selected: scenario == current,
                  onPressed: () => controller.scenario.value = scenario,
                ),
            ],
          ),
        ),
        Text(l10n.demoSessionTitle, style: heading),
        ValueListenableBuilder(
          valueListenable: controller.session,
          builder: (context, current, _) => Wrap(
            spacing: HoreliaSpacing.s8,
            runSpacing: HoreliaSpacing.s8,
            children: [
              for (final (session, label) in [
                (DemoSession.guest, l10n.demoSessionGuest),
                (DemoSession.signedIn, l10n.demoSessionSignedIn),
              ])
                HChip(
                  label: label,
                  selected: session == current,
                  onPressed: () {
                    controller.session.value = session;
                    onSessionChanged();
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s4),
        HButton.outline(label: l10n.demoRestart, onPressed: onRestart),
        // What it does: the first opening of the app, all over again.
        Text(
          l10n.demoRestartHint,
          textAlign: TextAlign.center,
          style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
        ),
      ],
    );
  }
}
