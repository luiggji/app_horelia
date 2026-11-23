import 'package:flutter/widgets.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// When the device font counts as enlarged. From there, pieces drawn side by
/// side go one above the other so every word keeps room to be read: two
/// actions in a bar, a name and its notes, a summary and its button.
abstract final class HoreliaTextScale {
  /// The scale of the body text from which it counts as large: 1.3×.
  static const double large = 1.3;

  /// Whether the device font is at [large] or more, measured on the body
  /// text so a scaler that grows small sizes more still gives one answer.
  static bool isLarge(BuildContext context) {
    final size = HoreliaTextStyles.body.fontSize!;
    return MediaQuery.textScalerOf(context).scale(size) > size * large;
  }
}
