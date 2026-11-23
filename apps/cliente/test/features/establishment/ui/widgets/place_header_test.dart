import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/place_header.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The bar the cover of a place shrinks into: the name wraps, never shrinks
/// (design-system 5f), and the bar grows to hold it.
void main() {
  double bar(String name, {double width = 390, double scale = 1}) =>
      PlaceHeaderDelegate.barHeightFor(
        name: name,
        width: width,
        textScaler: TextScaler.linear(scale),
      );

  test('a name that fits keeps the bar of 56', () {
    expect(bar('Espaço Dália'), HoreliaSizes.topBar);
    expect(bar(''), HoreliaSizes.topBar);
    expect(bar('Espaço Dália', width: 100), HoreliaSizes.topBar);
  });

  test('a name that wraps makes the bar taller with larger text', () {
    // Two lines fit the 56 with normal text.
    expect(bar('Studio Bela Flor', width: 300), HoreliaSizes.topBar);
    final large = bar('Studio Bela Flor', width: 300, scale: 1.3);
    expect(large, greaterThan(HoreliaSizes.topBar));
    expect(bar('Studio Bela Flor', width: 300, scale: 2), greaterThan(large));
  });

  test('a word longer than the line shrinks instead of breaking', () {
    final height = bar('Extraordinariamente', width: 260, scale: 2);
    // One line of the shrunk word, inside the bar.
    expect(height, HoreliaSizes.topBar);
  });
}
