import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The frame of the sign-in, code and sign-up screens (CLI-03 to CLI-05):
/// the glow in the top corner, the back button, and the content with 24 on
/// the sides. [children] may hold a `Spacer` to push something to the bottom;
/// with large text the whole column scrolls. [bottom] stays fixed below it,
/// as the "Concluir" button of CLI-05.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    required this.onBack,
    required this.children,
    this.bottom,
    super.key,
  });

  final VoidCallback onBack;
  final List<Widget> children;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final bottomInset = math.max(
      MediaQuery.paddingOf(context).bottom,
      HoreliaSpacing.s16,
    );
    return Scaffold(
      body: HGlowBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: HoreliaSizes.topBar,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: HoreliaSpacing.s10,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: HIconButton(
                      icon: HoreliaIcons.back,
                      label: AppLocalizations.of(context).back,
                      onPressed: onBack,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          HoreliaSpacing.readingMargin,
                          HoreliaSpacing.s8,
                          HoreliaSpacing.readingMargin,
                          bottom == null ? bottomInset : HoreliaSpacing.s16,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: children,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (bottom case final bottom?)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    HoreliaSpacing.readingMargin,
                    HoreliaSpacing.s12,
                    HoreliaSpacing.readingMargin,
                    bottomInset,
                  ),
                  child: bottom,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The title and the line below it, at the top of each step.
class AuthHeading extends StatelessWidget {
  const AuthHeading({required this.title, required this.subtitle, super.key});

  final String title;

  /// Plain text, or a [Text.rich] when part of it is bold.
  final Widget subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: HoreliaSpacing.s8,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
          ),
        ),
        DefaultTextStyle.merge(
          style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
          child: subtitle,
        ),
      ],
    );
  }
}
