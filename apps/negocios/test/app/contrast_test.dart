import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// T130: every pair of text and background the Negócios screens use passes
/// WCAG AA (4.5:1). Taupe and lilac are never text (CLAUDE.md, section 8).
void main() {
  const c = HoreliaColors.light;
  final pairs = <String, (Color, Color)>{
    'name on a booked piece (ink on white)': (c.ink, c.white),
    'name on an attended piece (plum on off-white)': (c.plum, c.offWhite),
    'detail and captions (muted on surface)': (c.muted, c.surface),
    'detail on an attended piece (muted on off-white)': (c.muted, c.offWhite),
    'cancelled name (muted on surface)': (c.muted, c.surface),
    'block (plum on line)': (c.plum, c.line),
    'block note (ink on line)': (c.ink, c.line),
    'neutral mark (plum on line)': (c.plum, c.line),
    'attention mark (warning on warning bg)': (c.warning, c.warningBg),
    'presence tag (success on success bg)': (c.success, c.successBg),
    'now pill (white on raspberry)': (c.white, c.raspberry),
    'brand tag (plum on baby pink)': (c.plum, c.babyPink),
    'error notice (error on error bg)': (c.error, c.errorBg),
    'links and "+N horários" (raspberry on surface)': (c.raspberry, c.surface),
    'week times (plum on surface)': (c.plum, c.surface),
    'live (success on surface)': (c.success, c.surface),
  };

  for (final MapEntry(key: name, value: (text, background)) in pairs.entries) {
    test('$name passes AA', () {
      expect(
        HoreliaColors.contrastRatio(text, background),
        greaterThanOrEqualTo(4.5),
      );
    });
  }
}
