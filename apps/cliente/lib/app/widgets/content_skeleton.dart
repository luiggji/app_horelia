import 'package:flutter/material.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// A screen or a sheet while it loads (DS-01): [blocks] in the shape of what
/// is coming, from top to bottom, shown only when the answer takes a moment
/// ([HDelayedLoading]). Screen readers hear [label] once.
class ContentSkeleton extends StatelessWidget {
  const ContentSkeleton({
    required this.label,
    required this.blocks,
    this.padding = const EdgeInsets.fromLTRB(
      HoreliaSpacing.listMargin,
      HoreliaSpacing.s8,
      HoreliaSpacing.listMargin,
      HoreliaSpacing.s24,
    ),
    super.key,
  });

  /// What is going on, such as "Carregando".
  final String label;

  /// The skeleton blocks and the room between them.
  final List<Widget> blocks;

  /// Around the blocks.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => HDelayedLoading(
    child: Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: blocks,
          ),
        ),
      ),
    ),
  );
}

/// A skeleton block [widthFactor] of the width, on the start side or in the
/// center: a title, a name, a line of text.
class SkeletonLine extends StatelessWidget {
  const SkeletonLine({
    required this.widthFactor,
    this.height = HoreliaSkeletonSizes.line,
    this.centered = false,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
    super.key,
  });

  final double widthFactor;
  final double height;
  final bool centered;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    alignment: centered ? Alignment.center : AlignmentDirectional.centerStart,
    widthFactor: widthFactor,
    child: HSkeleton(height: height, borderRadius: borderRadius),
  );
}
