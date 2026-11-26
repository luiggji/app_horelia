import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/session/account_view_model.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The wide boards of Horélia Negócios (a laptop screen).
const Size wideBoard = Size(1440, 900);

/// The phone boards.
const Size phoneBoard = Size(
  HoreliaSizes.screenWidth,
  HoreliaSizes.screenHeight,
);

/// Text scale of the "fonte ampliada" phone goldens.
const double largeText = 2;

/// A page golden of a real screen of Horélia Negócios, with the app's theme
/// and texts, no animations and its images loaded.
///
/// [wide] takes it on [wideBoard] at normal text (`<fileName>.png`);
/// otherwise on [phoneBoard] at normal and twice the text (`<fileName>.png`
/// and `<fileName>_large.png`). The dependencies come from the `setUp` of
/// the group (the demonstration, with a fixed clock). [before] taps or types
/// before the picture.
///
/// Each picture also checks that no text is cut ("…" or lines past the
/// limit) and that every target can be touched (48 × 48, ADR-0018) and is
/// named for screen readers.
void negociosPageGolden(
  String fileName, {
  required Widget Function() page,
  bool wide = false,
  Future<void> Function(WidgetTester tester)? before,
}) {
  final variants = wide
      ? [('', wideBoard, 1.0)]
      : [('', phoneBoard, 1.0), ('_large', phoneBoard, largeText)];
  for (final (suffix, size, scale) in variants) {
    unawaited(
      goldenTest(
        '$fileName$suffix',
        fileName: '$fileName$suffix',
        pumpBeforeTest: (tester) async {
          tester.view
            ..physicalSize = size
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await _settle(tester);
          if (before != null) {
            await before(tester);
            await _settle(tester);
          }
        },
        whilePerforming: (tester) async {
          await _expectTouchTargets(tester);
          _expectNoCutText(tester, '$fileName$suffix');
          return null;
        },
        builder: () => SizedBox(
          width: size.width,
          height: size.height,
          child: MediaQuery(
            data: MediaQueryData(
              size: size,
              disableAnimations: true,
              textScaler: TextScaler.linear(scale),
            ),
            child: BlocProvider<AccountViewModel>(
              create: (_) => getIt<AccountViewModel>(),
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
      ),
    );
  }
}

/// Lets the demonstration answer, loads the images and lets the screen
/// settle, without waiting for endless animations.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// No text was cut: none lost lines past its maximum or ran past its box on
/// a single line (owner's rule, `design-system.md` 5f).
void _expectNoCutText(WidgetTester tester, String name) {
  final cut = <String>[
    for (final paragraph
        in tester.allRenderObjects.whereType<RenderParagraph>())
      if (paragraph.hasSize &&
          paragraph.attached &&
          (paragraph.didExceedMaxLines ||
              !paragraph.softWrap &&
                  paragraph.getMaxIntrinsicWidth(double.infinity) >
                      paragraph.size.width + 0.5))
        paragraph.text.toPlainText(),
  ];
  expect(cut, isEmpty, reason: 'Text cut on $name');
}

/// Every target can be touched (48 × 48, ADR-0018) and is named.
Future<void> _expectTouchTargets(WidgetTester tester) async {
  final semantics = tester.ensureSemantics();
  try {
    await tester.pump();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  } finally {
    semantics.dispose();
  }
}
