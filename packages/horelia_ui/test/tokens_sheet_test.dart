import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:horelia_ui/horelia_ui.dart';

import 'helpers/tokens_sheet.dart';

void main() {
  unawaited(
    goldenTest(
      'the tokens sheet matches DS-00',
      fileName: 'tokens_sheet',
      constraints: const BoxConstraints.tightFor(width: TokensSheet.width),
      builder: () =>
          Theme(data: HoreliaTheme.light(), child: const TokensSheet()),
    ),
  );
}
