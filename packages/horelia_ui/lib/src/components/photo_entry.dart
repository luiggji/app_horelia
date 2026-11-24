import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:horelia_ui/src/theme/horelia_system_ui.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The entry screen of CLI-03 (board `V2-CLI-03-Entrar-final-F3`): a photo
/// across the top with a sentence and a line over a soft plum shade, and a
/// light sheet below with the ways in.
///
/// The sheet takes the height of its content and the photo the rest of the
/// screen, going on behind the round corners of the sheet. The plum shades
/// sit only where text sits: a light one under the status bar, whose icons
/// turn light on this screen ([HoreliaSystemUi.onPhoto]), and a deeper one
/// behind the sentence. When the content does not fit (a short phone, a
/// large font), the whole screen scrolls; no text is cut.
class HPhotoEntry extends StatelessWidget {
  /// Creates the screen.
  const HPhotoEntry({
    required this.photo,
    required this.photoLabel,
    required this.title,
    required this.subtitle,
    required this.sheet,
    this.photoFocus = defaultPhotoFocus,
    this.leading,
    super.key,
  });

  /// The part of the photo kept in view when the screen crops it: near its
  /// top, where the face is, so a short phone loses the bottom first.
  static const Alignment defaultPhotoFocus = Alignment(0, -0.6);

  /// How far the photo goes on under the sheet, behind its round corners.
  static const double photoUnderSheet = 41;

  /// The photo, as wide as the screen.
  final ImageProvider photo;

  /// What a screen reader says for the photo.
  final String photoLabel;

  /// The sentence over the photo, in Playfair: "Seu tempo também é beleza.".
  /// A line break in it is kept.
  final String title;

  /// The line under the sentence.
  final String subtitle;

  /// The content of the sheet, from the top: the name, the heading, the
  /// buttons and the terms. It is laid out in a column, 24 from the sides.
  final List<Widget> sheet;

  /// The part of the photo kept in view when it is cropped.
  final Alignment photoFocus;

  /// An optional control at the top left, over the photo, such as the back
  /// button when the screen opens over another one.
  final Widget? leading;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: HoreliaSystemUi.onPhoto,
    child: ColoredBox(
      color: HoreliaColors.of(context).ink,
      child: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Hero(
                    photo: photo,
                    photoLabel: photoLabel,
                    photoFocus: photoFocus,
                    title: title,
                    subtitle: subtitle,
                    leading: leading,
                  ),
                ),
                _Sheet(children: sheet),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// The photo with the sentence at its bottom.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.photo,
    required this.photoLabel,
    required this.photoFocus,
    required this.title,
    required this.subtitle,
    required this.leading,
  });

  final ImageProvider photo;
  final String photoLabel;
  final Alignment photoFocus;
  final String title;
  final String subtitle;
  final Widget? leading;

  /// The shade under the status bar: 120 tall on the board.
  static const double _topShade = 120;

  /// Room above the sentence, under the status bar, on a short phone.
  static const double _roomAbove = 72;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          bottom: -HPhotoEntry.photoUnderSheet,
          child: Image(
            image: photo,
            fit: BoxFit.cover,
            alignment: photoFocus,
            semanticLabel: photoLabel,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: _topShade,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, 0.3, 0.6, 1],
                  colors: [
                    colors.ink.withValues(alpha: 0.18),
                    colors.ink.withValues(alpha: 0.167),
                    colors.ink.withValues(alpha: 0.085),
                    colors.ink.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Laid out in the flow, so its height counts when the screen is
        // short and scrolls.
        Padding(
          padding: EdgeInsets.only(top: top + _roomAbove),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomPaint(
                painter: _SentenceShade(colors.ink),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    HoreliaSpacing.readingMargin,
                    0,
                    HoreliaSpacing.readingMargin,
                    HoreliaSpacing.s20,
                  ),
                  child: Column(
                    spacing: HoreliaSpacing.s8,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style: HoreliaTextStyles.displayMd.copyWith(
                            color: colors.white,
                          ),
                        ),
                      ),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: HoreliaTextStyles.bodyLg.copyWith(
                          color: colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (leading case final leading?)
          Positioned(
            top: top + HoreliaSpacing.s4,
            left: HoreliaSpacing.s8,
            child: leading,
          ),
      ],
    );
  }
}

/// The plum shade behind the sentence: it starts 34 above the sentence and
/// goes on 28 under the top of the sheet, behind its round corners, as on
/// the board (from 0 to 52% in the first fifth, then up to 68%).
class _SentenceShade extends CustomPainter {
  const _SentenceShade(this.ink);

  final Color ink;

  static const double _above = 34;
  static const double _underSheet = 28;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTRB(
      0,
      -_above,
      size.width,
      size.height + _underSheet,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.06, 0.12, 0.2, 0.6, 1],
          colors: [
            ink.withValues(alpha: 0),
            ink.withValues(alpha: 0.1),
            ink.withValues(alpha: 0.32),
            ink.withValues(alpha: 0.5),
            ink.withValues(alpha: 0.6),
            ink.withValues(alpha: 0.68),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_SentenceShade oldDelegate) => oldDelegate.ink != ink;
}

/// The light sheet with the ways in. It keeps the bottom gap of the phone
/// under its last line ([HoreliaSpacing.bottomAction]).
class _Sheet extends StatelessWidget {
  const _Sheet({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: HoreliaColors.of(context).surface,
      borderRadius: HoreliaRadii.sheetRadius,
      boxShadow: HoreliaShadows.sheet,
    ),
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        HoreliaSpacing.readingMargin,
        HoreliaSpacing.s24,
        HoreliaSpacing.readingMargin,
        HoreliaSpacing.bottomAction(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}
