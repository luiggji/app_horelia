import 'dart:async';
import 'dart:math' as math;

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Text scale of the "fonte ampliada" page goldens.
const double largeText = 2;

/// A page golden: [page] on a 390 × 844 screen with the status bar (47) and
/// home indicator (34) insets of the V2 frames, the app's theme and texts,
/// no animations, and its images loaded before the frame. [before] can type
/// or tap before the picture is taken. Writes `<fileName>.png` (normal text)
/// and `<fileName>_large.png` (2×).
///
/// [insets] takes the picture on another phone: [androidInsets],
/// [androidGestureInsets] or [androidButtonsInsets], for what is fixed at
/// the bottom of the screen.
///
/// [devices] also takes it on a small and a large Android phone (360 × 800
/// and 412 × 915), with normal text and with 1.3× text: `<fileName>_360x800`,
/// `_360x800_13`, `_412x915` and `_412x915_13`. Run every page golden on
/// them with `--dart-define=PAGE_GOLDEN_DEVICES=true`.
///
/// No text on the page may be cut ("…" or a line that does not fit), on any
/// of the sizes, except those [allowCut] names: content of unbounded length,
/// such as the text of a review, which opens whole elsewhere.
///
/// The platform golden (Linux) is compared side by side with
/// `node tools/design/render_v2.cjs <screen>` (spec 002, research R5).
void pageGolden(
  String fileName, {
  required Widget Function() page,
  String? description,
  Future<void> Function(WidgetTester tester)? before,
  EdgeInsets insets = _insets,
  bool devices = false,
  bool Function(String text)? allowCut,
}) {
  for (final (suffix, size, scale, padding) in [
    ('', _phone, 1.0, insets),
    ('_large', _phone, largeText, insets),
    if (devices || _allDevices) ...[
      ('_360x800', _smallAndroid, 1.0, insets),
      ('_360x800_13', _smallAndroid, deviceLargeText, insets),
      ('_412x915', _largeAndroid, 1.0, insets),
      ('_412x915_13', _largeAndroid, deviceLargeText, insets),
    ],
    // Edge to edge over each Android navigation: none, gestures and the
    // three buttons. The page is taken scrolled to its end.
    if (_allDevices)
      for (final bottom in [0.0, 24.0, 48.0])
        (
          '_end_nav${bottom.toInt()}',
          _smallAndroid,
          1.0,
          EdgeInsets.only(top: 24, bottom: bottom),
        ),
  ]) {
    final atEnd = suffix.startsWith('_end');
    unawaited(
      goldenTest(
        description == null ? '$fileName$suffix' : '$description$suffix',
        fileName: '$fileName$suffix',
        pumpBeforeTest: (tester) async {
          await _precacheAndPump(tester);
          if (before != null) {
            await before(tester);
            await tester.pump();
          }
        },
        whilePerforming: (tester) async {
          if (atEnd) {
            await _expectEndClearOfSystemBar(
              tester,
              '$fileName$suffix',
              size.height - padding.bottom,
            );
            return null;
          }
          await _expectTouchTargets(tester);
          // Twice the text is a stress test: the bar is 1.3× (isLarge).
          if (scale <= deviceLargeText) {
            _expectNoCutText(tester, '$fileName$suffix', allowCut);
          }
          return null;
        },
        builder: () => SizedBox(
          width: size.width,
          height: size.height,
          child: MediaQuery(
            data: MediaQueryData(
              size: size,
              padding: padding,
              viewPadding: padding,
              disableAnimations: true,
              textScaler: TextScaler.linear(scale),
            ),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: HoreliaTheme.light(),
              locale: const Locale('pt', 'BR'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: page(),
            ),
          ),
        ),
      ),
    );
  }
}

/// The phone of the V2 frames.
const Size _phone = Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight);

/// A small Android phone.
const Size _smallAndroid = Size(360, 800);

/// A large Android phone.
const Size _largeAndroid = Size(412, 915);

/// Text scale of the Android sizes with a larger font: the limit of
/// `HoreliaTextScale.isLarge`.
const double deviceLargeText = 1.3;

/// Every page golden also on the Android sizes.
const bool _allDevices = bool.fromEnvironment('PAGE_GOLDEN_DEVICES');

/// No text was cut: none ended in "…", lost lines past its maximum or ran
/// past its box on a single line.
void _expectNoCutText(
  WidgetTester tester,
  String name,
  bool Function(String text)? allowCut,
) {
  final inBars = _inBars();
  final cut = <String>[
    for (final paragraph
        in tester.allRenderObjects.whereType<RenderParagraph>())
      if (paragraph.hasSize &&
          !inBars.contains(paragraph) &&
          _isShown(paragraph) &&
          (paragraph.didExceedMaxLines ||
              !paragraph.softWrap &&
                  paragraph.getMaxIntrinsicWidth(double.infinity) >
                      paragraph.size.width + 0.5))
        paragraph.text.toPlainText(),
  ].where((text) => !(allowCut?.call(text) ?? false)).toList();
  if (_reportCutText) {
    for (final text in cut) {
      // The report of an audit run.
      // ignore: avoid_print
      print('CUT $name: $text');
    }
    return;
  }
  expect(cut, isEmpty, reason: 'Text cut on the page');
}

/// Whether [object] can be seen: a hint under typed text or a bar that
/// fades in on scroll is laid out but hidden.
bool _isShown(RenderObject object) {
  for (RenderObject? node = object; node != null; node = node.parent) {
    if (node is RenderOpacity && node.opacity == 0 ||
        node is RenderAnimatedOpacity && node.opacity.value == 0 ||
        node is RenderOffstage && node.offstage) {
      return false;
    }
  }
  return true;
}

/// Scrolls every list to its end: no text of the page may end below
/// [limit], under the system navigation bar (the bars are checked on their
/// own).
Future<void> _expectEndClearOfSystemBar(
  WidgetTester tester,
  String name,
  double limit,
) async {
  // A lazy list knows its full length only as it lays out its end.
  for (var round = 0; round < 6; round++) {
    var moved = false;
    for (final state in tester.stateList<ScrollableState>(
      find.byType(Scrollable),
    )) {
      final position = state.position;
      if (state.axisDirection == AxisDirection.down &&
          position.hasPixels &&
          position.pixels < position.maxScrollExtent) {
        position.jumpTo(position.maxScrollExtent);
        moved = true;
      }
    }
    await tester.pump();
    if (!moved) break;
  }
  final inBars = _inBars();
  final under = <String>[
    for (final paragraph
        in tester.allRenderObjects.whereType<RenderParagraph>())
      if (paragraph.hasSize &&
          paragraph.attached &&
          paragraph.text.toPlainText().trim().isNotEmpty &&
          !inBars.contains(paragraph) &&
          _isShown(paragraph) &&
          _visibleBottom(paragraph) > limit + 0.5)
        paragraph.text.toPlainText(),
  ];
  if (_reportCutText) {
    for (final text in under) {
      // The report of an audit run.
      // ignore: avoid_print
      print('UNDER $name: $text');
    }
    return;
  }
  expect(under, isEmpty, reason: 'Text under the system bar');
}

/// Where [box] stops being seen: its bottom, or the bottom of the lists
/// that clip it; nothing when a list hides it whole.
double _visibleBottom(RenderBox box) {
  var top = box.localToGlobal(Offset.zero).dy;
  var bottom = box.localToGlobal(box.size.bottomLeft(Offset.zero)).dy;
  for (var node = box.parent; node != null; node = node.parent) {
    if (node is RenderViewportBase) {
      final edge = node.localToGlobal(node.size.bottomLeft(Offset.zero)).dy;
      bottom = math.min(bottom, edge);
      top = math.min(top, edge);
    }
  }
  return bottom > top ? bottom : double.negativeInfinity;
}

/// The names of the tabs, which give way to the icons alone when they do
/// not fit (checked in `horelia_ui`).
Set<RenderObject?> _inBars() => {
  for (final bar in [HBottomNavBar])
    ...find
        .descendant(of: find.byType(bar), matching: find.byType(RichText))
        .evaluate()
        .map((element) => element.renderObject),
};

/// Lists the cut text instead of failing, to audit every page at once.
const bool _reportCutText = bool.fromEnvironment('PAGE_GOLDEN_CUT_REPORT');

/// The status bar and home indicator of the phone in the V2 frames.
const EdgeInsets _insets = EdgeInsets.only(top: 47, bottom: 34);

/// An Android phone where the app ends above the system navigation bar:
/// only the status bar takes room.
const EdgeInsets androidInsets = EdgeInsets.only(top: 24);

/// An Android phone with gesture navigation, where the app goes on under the
/// thin gesture bar.
const EdgeInsets androidGestureInsets = EdgeInsets.only(top: 24, bottom: 24);

/// An Android phone with the three buttons below, the app drawn edge to edge
/// behind them (as on a Xiaomi with the button navigation).
const EdgeInsets androidButtonsInsets = EdgeInsets.only(top: 24, bottom: 48);

/// Every target on the page, as it is in the picture, can be touched: at
/// least 48 × 48 on Android (ADR-0018), 44 × 44 on the iPhone, and named for
/// screen readers. The guidelines skip links and targets cut by the edge of
/// the screen or of a list that scrolls.
Future<void> _expectTouchTargets(WidgetTester tester) async {
  final semantics = tester.ensureSemantics();
  try {
    await tester.pump();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  } finally {
    semantics.dispose();
  }
}

Future<void> _precacheAndPump(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pump();
  // A screen that loads shows its skeleton only after a moment (DS-01).
  await tester.pump(HoreliaMotion.loadingDelay);
}
