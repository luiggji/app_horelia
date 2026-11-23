import 'package:flutter/painting.dart';

/// The spans of a sentence from the ARB with a part in evidence: what sits
/// between two asterisks takes [strong] ("Os seus *2 horários marcados* são
/// cancelados"). Keeping the sentence whole in the ARB lets a translation
/// move the marked part.
List<InlineSpan> markedSpans(String text, {required TextStyle strong}) {
  final parts = text.split('*');
  return [
    for (final (index, part) in parts.indexed)
      if (part.isNotEmpty)
        TextSpan(text: part, style: index.isOdd ? strong : null),
  ];
}
