import 'package:flutter/widgets.dart';

/// The corner radii of `docs/design/design-system.md`.
abstract final class HoreliaRadii {
  /// Half of the height: buttons, chips, tags and the search field. Any value
  /// at least half of the height gives a full pill.
  static const double pill = 999;

  /// 12: small photos of services and of the portfolio.
  static const double thumb = 12;

  /// 14: fields, the code boxes and the date block.
  static const double field = 14;

  /// 16: cards, notices and groups of rows.
  static const double card = 16;

  /// 20: appointment ticket, professional card and calendar.
  static const double cardLg = 20;

  /// 28: top corners of the bottom sheet.
  static const double sheet = 28;

  /// [pill] as a border radius.
  static const BorderRadius pillRadius = BorderRadius.all(
    Radius.circular(pill),
  );

  /// [thumb] as a border radius.
  static const BorderRadius thumbRadius = BorderRadius.all(
    Radius.circular(thumb),
  );

  /// [field] as a border radius.
  static const BorderRadius fieldRadius = BorderRadius.all(
    Radius.circular(field),
  );

  /// [card] as a border radius.
  static const BorderRadius cardRadius = BorderRadius.all(
    Radius.circular(card),
  );

  /// [cardLg] as a border radius.
  static const BorderRadius cardLgRadius = BorderRadius.all(
    Radius.circular(cardLg),
  );

  /// [sheet] on the top corners only.
  static const BorderRadius sheetRadius = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
}
