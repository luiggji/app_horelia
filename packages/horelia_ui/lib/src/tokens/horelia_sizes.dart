/// Fixed measures of `docs/design/design-system.md`: heights, strokes, icon
/// sizes and the reference screen.
abstract final class HoreliaSizes {
  /// Minimum touch area, even when the drawing is smaller: 48, the Android
  /// standard, which also passes Apple's 44 (ADR-0018).
  static const double touchTarget = 48;

  /// Main, outline and text buttons, and text fields.
  static const double control = 52;

  /// Compact button.
  static const double controlCompact = 44;

  /// Filter chip.
  static const double chipFilter = 40;

  /// Time slot chip.
  static const double chipTime = 44;

  /// Tag.
  static const double tag = 24;

  /// Top bar.
  static const double topBar = 56;

  /// Bottom navigation bar, without the system gesture area.
  static const double bottomBar = 64;

  /// List row with one line.
  static const double listRow = 52;

  /// List row with a second line.
  static const double listRowTwoLines = 56;

  /// Calendar day.
  static const double calendarDay = 44;

  /// Divider and resting border.
  static const double strokeHairline = 1;

  /// Outline button, chosen item and focused field.
  static const double strokeEmphasis = 1.5;

  /// Ring around photos and logos, and the active tab.
  static const double strokeRing = 2;

  /// The strokes of the progress of a booking ("Passo 1 de 3").
  static const double strokeProgress = 3;

  /// Icons in the top bar and the bottom bar.
  static const double iconLg = 24;

  /// Icons in rows and fields.
  static const double iconMd = 20;

  /// Icons next to text.
  static const double iconSm = 16;

  /// The system gesture area under the screens of the V2 designs: what they
  /// keep under an action fixed at the bottom.
  static const double gestureArea = 34;

  /// Width of the reference screen of the V2 designs.
  static const double screenWidth = 390;

  /// Height of the reference screen of the V2 designs.
  static const double screenHeight = 844;
}
