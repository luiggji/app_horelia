import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/place_summary_card.dart';

import '../../../../helpers/pump_app.dart';

/// The card of a place in Início, Descobrir and on the map (spec 007,
/// T083): "4,9 (128)" only when the place has a rating (FR-026).
void main() {
  const rated = PlaceSummary(
    id: 'p1',
    slug: 'studio-flor',
    name: 'Studio Flor',
    nicheNames: ['Cabelo', 'Unhas'],
    latitude: -23.29,
    longitude: -50.07,
    coverRef: '',
    reviewCount: 128,
    rating: 4.9,
    distanceMeters: 450,
  );
  final unrated = rated.copyWith(rating: null, reviewCount: 0);
  final now = DateTime.utc(2026, 12, 2, 13);

  Future<void> pump(
    WidgetTester tester,
    PlaceSummary place, {
    bool compact = false,
  }) => tester.pumpApp(
    Scaffold(
      body: Center(
        child: PlaceSummaryCard(
          place: place,
          nowUtc: now,
          onOpen: () {},
          onToggleFavorite: () {},
          compact: compact,
        ),
      ),
    ),
  );

  for (final compact in [false, true]) {
    final name = compact ? 'on the map' : 'on a list';

    testWidgets('$name, a rated place shows its rating and count', (
      tester,
    ) async {
      await pump(tester, rated, compact: compact);

      expect(find.textContaining('4,9'), findsOneWidget);
      expect(find.textContaining('(128)'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Nota 4,9 de 5, 128 avaliações')),
        findsOneWidget,
      );
    });

    testWidgets('$name, a place with no rating shows none', (tester) async {
      await pump(tester, unrated, compact: compact);

      expect(find.textContaining('(0)'), findsNothing);
      expect(find.bySemanticsLabel(RegExp('Nota')), findsNothing);
      expect(find.textContaining('450 m'), findsOneWidget);
    });
  }
}
