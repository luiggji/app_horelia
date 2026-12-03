import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/ui/place_formatters.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The top of the profile of a place (CLI-20, DS-02, DS-05): the cover with
/// the logo, the name and the phrase of the salon, which shrinks into a bar
/// with the logo and the name as the screen scrolls.
///
/// The color of the salon shows only on the ring of the logo. The buttons
/// are always Horélia: light circles over the photo, plain icons on the bar.
class PlaceHeaderDelegate extends SliverPersistentHeaderDelegate {
  PlaceHeaderDelegate({
    required this.place,
    required this.expandedHeight,
    required this.collapsedHeight,
    required this.onBack,
    required this.onShare,
    required this.onToggleFavorite,
  });

  final Place place;

  /// The height of the cover, with the status bar.
  final double expandedHeight;

  /// The height of the bar, with the status bar.
  final double collapsedHeight;
  final VoidCallback onBack;
  final VoidCallback onShare;
  final VoidCallback onToggleFavorite;

  /// The height of the cover of the V2 screens, for a status bar of 47.
  static const double coverHeight = 294;

  /// The cover grows with the text, so a long name in large text fits.
  static double expandedHeightFor(TextScaler textScaler) =>
      coverHeight + (textScaler.scale(28) - 28) * 3;

  /// The name on the bar: Montserrat 16 in seminegrito.
  static final TextStyle _barNameStyle = HoreliaTextStyles.bodyLg.copyWith(
    fontWeight: FontWeight.w600,
  );

  /// What the bar keeps beside the name: the back button on the left, two
  /// buttons on the right and the logo.
  static const double _barNameInset =
      2 * HoreliaSpacing.s8 +
      3 * HoreliaSizes.touchTarget +
      HSalonLogo.defaultSize +
      HoreliaSpacing.s10;

  /// The height of the bar, without the status bar: 56, more when [name]
  /// wraps on a phone [width] wide (it wraps, never shrinks: DS 5f).
  ///
  /// [inherited] is the text style the name inherits where it is drawn
  /// (the `bodyMedium` of the theme, under the page's `Material`): its
  /// letter spacing makes the lines longer, so it is measured with it.
  static double barHeightFor({
    required String name,
    required double width,
    required TextScaler textScaler,
    TextStyle? inherited,
  }) {
    final room = width - _barNameInset;
    if (name.isEmpty || room <= 0 || !room.isFinite) {
      return HoreliaSizes.topBar;
    }
    final height = _wrappedHeight(
      name,
      _inheriting(inherited, _barNameStyle),
      room,
      textScaler,
    );
    return math.max(HoreliaSizes.topBar, height + 2 * HoreliaSpacing.s4);
  }

  /// [style] over what the text inherits, as a `Text` merges it.
  static TextStyle _inheriting(TextStyle? inherited, TextStyle style) =>
      inherited?.merge(style) ?? style;

  /// The height of [text] as `HWrapText` lays it out [room] wide: whole, on
  /// as many lines as it needs; only a word longer than the line shrinks.
  static double _wrappedHeight(
    String text,
    TextStyle style,
    double room,
    TextScaler textScaler,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();
    final word = painter.minIntrinsicWidth;
    final scale = word > room ? room / word : 1.0;
    painter.layout(maxWidth: room / scale);
    final height = painter.height * scale;
    painter.dispose();
    return height;
  }

  /// The name over the cover: the title style, in white.
  static final TextStyle coverNameStyle = HoreliaTextStyles.titleLg;

  /// The phrase under it.
  static final TextStyle coverPhraseStyle = HoreliaTextStyles.body.copyWith(
    fontWeight: FontWeight.w500,
  );

  /// The size of the logo over the cover.
  static const double coverLogoSize = 64;

  /// What the cover keeps under the identity: the edge of the sheet and its
  /// margin.
  static const double _coverBottom =
      _CoverState.sheetOverlap + HoreliaSpacing.s16;

  /// What the cover keeps over the identity, under the status bar: the bar
  /// with its buttons, and room for the photo counter.
  static const double _coverTop =
      HoreliaSizes.topBar + HoreliaSizes.touchTarget;

  /// The height the cover needs, with the status bar ([statusBar]) on a
  /// phone [width] wide, for the name and the phrase to show whole (no
  /// ellipsis: design-system 5f): at least [expandedHeightFor].
  static double coverHeightFor({
    required String name,
    required String? tagline,
    required double width,
    required double statusBar,
    required TextScaler textScaler,
    TextStyle? inherited,
  }) {
    final base = expandedHeightFor(textScaler);
    final room =
        width - 2 * HoreliaSpacing.s20 - coverLogoSize - HoreliaSpacing.s14;
    if (name.isEmpty || room <= 0 || !room.isFinite) return base;
    var text = _wrappedHeight(
      name,
      _inheriting(inherited, coverNameStyle),
      room,
      textScaler,
    );
    if (tagline != null) {
      text +=
          HoreliaSpacing.s2 +
          _wrappedHeight(
            tagline,
            _inheriting(inherited, coverPhraseStyle),
            room,
            textScaler,
          );
    }
    final identity = math.max(coverLogoSize, text);
    return math.max(base, statusBar + _coverTop + identity + _coverBottom);
  }

  @override
  double get maxExtent => expandedHeight;

  @override
  double get minExtent => collapsedHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final range = expandedHeight - collapsedHeight;
    final collapse = range <= 0 ? 1.0 : (shrinkOffset / range).clamp(0.0, 1.0);
    return _PlaceHeader(
      place: place,
      collapse: collapse,
      expandedHeight: expandedHeight,
      collapsedHeight: collapsedHeight,
      onBack: onBack,
      onShare: onShare,
      onToggleFavorite: onToggleFavorite,
    );
  }

  @override
  bool shouldRebuild(PlaceHeaderDelegate oldDelegate) =>
      oldDelegate.place != place ||
      oldDelegate.expandedHeight != expandedHeight ||
      oldDelegate.collapsedHeight != collapsedHeight;
}

class _PlaceHeader extends StatelessWidget {
  const _PlaceHeader({
    required this.place,
    required this.collapse,
    required this.expandedHeight,
    required this.collapsedHeight,
    required this.onBack,
    required this.onShare,
    required this.onToggleFavorite,
  });

  final Place place;

  /// From 0 (the whole cover) to 1 (only the bar).
  final double collapse;
  final double expandedHeight;
  final double collapsedHeight;
  final VoidCallback onBack;
  final VoidCallback onShare;
  final VoidCallback onToggleFavorite;

  // The bar comes in over the last part of the way.
  static const double _barFrom = 0.6;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final bar = ((collapse - _barFrom) / (1 - _barFrom)).clamp(0.0, 1.0);
    final onBar = bar > 0.5;
    final accent = Color(place.identity.accentColor);
    final favoriteLabel = place.isFavorite
        ? l10n.favoriteRemove(place.name)
        : l10n.favoriteAdd(place.name);
    final top = MediaQuery.paddingOf(context).top;
    return ColoredBox(
      color: colors.offWhite,
      child: ClipRect(
        child: Stack(
          children: [
            // Anchored to the bottom: the cover leaves by the top as the
            // header shrinks.
            if (bar < 1)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: expandedHeight,
                child: IgnorePointer(
                  ignoring: onBar,
                  child: Opacity(
                    opacity: 1 - bar,
                    child: _Cover(place: place, accent: accent),
                  ),
                ),
              ),
            if (bar > 0)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: collapsedHeight,
                child: Opacity(
                  opacity: bar,
                  child: Container(
                    color: colors.offWhite,
                    padding: EdgeInsets.only(
                      top: top,
                      left: HoreliaSpacing.s8 + HoreliaSizes.touchTarget,
                      right: HoreliaSpacing.s8 + 2 * HoreliaSizes.touchTarget,
                    ),
                    child: Row(
                      spacing: HoreliaSpacing.s10,
                      children: [
                        HSalonLogo(
                          initials: place.identity.initials,
                          accent: accent,
                          image: place.identity.logoRef == null
                              ? null
                              : imageFromRef(place.identity.logoRef!),
                        ),
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: HWrapText(
                              place.name,
                              style: PlaceHeaderDelegate._barNameStyle.copyWith(
                                color: colors.plum,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Positioned(
              left: HoreliaSpacing.s8,
              right: HoreliaSpacing.s8,
              // At the top of the cover, sliding to the middle of the bar,
              // which grows when the name wraps.
              top:
                  top +
                  (HoreliaSizes.topBar - HoreliaSizes.touchTarget) / 2 +
                  (collapsedHeight - top - HoreliaSizes.topBar) / 2 * bar,
              child: Row(
                children: [
                  if (onBar)
                    HIconButton(
                      icon: HoreliaIcons.back,
                      label: l10n.back,
                      onPressed: onBack,
                    )
                  else
                    HPhotoButton(
                      icon: HoreliaIcons.back,
                      label: l10n.back,
                      onPressed: onBack,
                    ),
                  const Spacer(),
                  if (onBar) ...[
                    HIconButton(
                      icon: HoreliaIcons.share,
                      label: l10n.placeShare,
                      onPressed: onShare,
                    ),
                    HFavoriteButton(
                      isFavorite: place.isFavorite,
                      onPhoto: false,
                      label: favoriteLabel,
                      onPressed: onToggleFavorite,
                    ),
                  ] else ...[
                    HPhotoButton(
                      icon: HoreliaIcons.share,
                      label: l10n.placeShare,
                      onPressed: onShare,
                    ),
                    HPhotoButton(
                      icon: place.isFavorite
                          ? HoreliaIcons.favoriteOn
                          : HoreliaIcons.favorite,
                      color: place.isFavorite ? colors.raspberry : null,
                      toggled: place.isFavorite,
                      label: favoriteLabel,
                      onPressed: onToggleFavorite,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The cover of the place: its photos to swipe, the logo with the ring in
/// its color, its name and its phrase, and the rounded start of the sheet
/// below.
class _Cover extends StatefulWidget {
  const _Cover({required this.place, required this.accent});

  final Place place;
  final Color accent;

  @override
  State<_Cover> createState() => _CoverState();
}

class _CoverState extends State<_Cover> {
  int _photo = 0;

  // The sheet below starts over the last 24 of the photo.
  static const double sheetOverlap = 24;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final place = widget.place;
    final photos = place.photos;
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: colors.ink),
        PageView.builder(
          itemCount: photos.length,
          onPageChanged: (index) => setState(() => _photo = index),
          itemBuilder: (context, index) => Image(
            image: imageFromRef(photos[index].ref),
            fit: BoxFit.cover,
            semanticLabel: photos[index].description,
          ),
        ),
        // Darker at the top for the buttons and at the bottom for the name.
        const HPhotoScrim(height: 120),
        const HPhotoScrim(height: 190, edge: HPhotoScrimEdge.bottom),
        if (photos.length > 1)
          PositionedDirectional(
            end: HoreliaSpacing.s20,
            top: top + HoreliaSizes.topBar + 1,
            child: HPhotoCounter(
              icon: HoreliaIcons.image,
              label: l10n.placePhotoCounter(_photo + 1, photos.length),
              semanticLabel: l10n.placePhotoLabel(_photo + 1, photos.length),
            ),
          ),
        Positioned(
          left: HoreliaSpacing.s20,
          right: HoreliaSpacing.s20,
          bottom: sheetOverlap + HoreliaSpacing.s16,
          child: IgnorePointer(
            child: Row(
              spacing: HoreliaSpacing.s14,
              children: [
                HSalonLogo(
                  initials: place.identity.initials,
                  accent: widget.accent,
                  image: place.identity.logoRef == null
                      ? null
                      : imageFromRef(place.identity.logoRef!),
                  size: PlaceHeaderDelegate.coverLogoSize,
                  onCover: true,
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Whole, never with an ellipsis (design-system 5f):
                      // the cover grows with them (coverHeightFor).
                      Semantics(
                        header: true,
                        child: HWrapText(
                          place.name,
                          style: PlaceHeaderDelegate.coverNameStyle.copyWith(
                            color: colors.white,
                          ),
                        ),
                      ),
                      if (place.identity.tagline case final tagline?) ...[
                        const SizedBox(height: HoreliaSpacing.s2),
                        HWrapText(
                          tagline,
                          style: PlaceHeaderDelegate.coverPhraseStyle.copyWith(
                            color: colors.white,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const HSheetEdge(overlap: sheetOverlap),
      ],
    );
  }
}

/// What the profile says right under the cover (CLI-20): the types of
/// service, the rating with the distance, and whether the place is open,
/// with the way to get there.
class PlaceInfo extends StatelessWidget {
  const PlaceInfo({
    required this.place,
    required this.nowUtc,
    required this.onDirections,
    super.key,
  });

  final Place place;
  final DateTime nowUtc;

  /// "Como chegar"; null hides it (FR-047).
  final VoidCallback? onDirections;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final distance = formatDistanceOrNull(l10n, place.distanceMeters);
    final distanceAway = distance == null
        ? null
        : l10n.placeDistanceAway(distance);
    final rating = place.rating == null ? null : formatRating(place.rating!);
    final status = place.openStatus(nowUtc);
    final change = formatStatusChange(l10n, status, nowUtc);
    final statusColor = status.isOpen ? colors.success : colors.ink;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            place.nicheNames.join(' · '),
            style: HoreliaTextStyles.body.copyWith(color: colors.muted),
          ),
          const SizedBox(height: HoreliaSpacing.s6),
          // Without a rating and without her location there is nothing to
          // tell on this line (Q10a).
          if (rating != null || distance != null)
            HRatingLine(
              rating: rating,
              detail: rating == null
                  ? distance
                  : joinDetails([
                      l10n.placeReviewCount(place.reviewCount),
                      distance,
                    ]),
              semanticLabel: rating == null
                  ? distanceAway
                  : [
                      l10n.placeRatingLabel(rating, place.reviewCount),
                      ?distanceAway,
                    ].join(', '),
            ),
          // The way there sits at the end of the line, or under the status
          // when the two do not fit side by side (large text).
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: HoreliaSpacing.s8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: HoreliaSpacing.s8,
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: status.isOpen ? colors.success : colors.taupe,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: status.isOpen
                                ? l10n.placeOpen
                                : l10n.placeClosed,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (change != null) TextSpan(text: ' · $change'),
                        ],
                      ),
                      style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                    ),
                  ),
                ],
              ),
              if (onDirections case final directions?)
                HButton.text(
                  label: l10n.appointmentDirections,
                  trailingIcon: HoreliaIcons.external,
                  onPressed: directions,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The tabs of the profile, which stay under the bar while the content
/// scrolls.
class PlaceTabsDelegate extends SliverPersistentHeaderDelegate {
  PlaceTabsDelegate({
    required this.height,
    required this.labels,
    required this.currentIndex,
    required this.onSelected,
    required this.semanticLabel,
  });

  final double height;
  final List<String> labels;
  final int currentIndex;
  final ValueChanged<int> onSelected;
  final String semanticLabel;

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => ColoredBox(
    color: HoreliaColors.of(context).offWhite,
    child: HTabs(
      labels: labels,
      currentIndex: currentIndex,
      onSelected: onSelected,
      semanticLabel: semanticLabel,
    ),
  );

  @override
  bool shouldRebuild(PlaceTabsDelegate oldDelegate) =>
      oldDelegate.height != height ||
      oldDelegate.currentIndex != currentIndex ||
      oldDelegate.labels.join() != labels.join();
}
