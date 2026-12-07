import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_slots.dart';
import 'package:horelia_negocios/features/identity/domain/repositories/catalog_photos_repository.dart';
import 'package:horelia_negocios/features/identity/ui/views/photos_page.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';
import '../../identity_fixtures.dart';
import 'identity_page_test.dart' show fakePicker, open, tapVisible;

class _MockPhotos extends Mock implements CatalogPhotosRepository;

const _photos = '/e/${DemoIds.belaFlor}/photos';

Finder _input(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is HTextField && widget.label == label,
  ),
  matching: find.byType(TextField),
);

Future<void> _menu(
  WidgetTester tester,
  String description,
  String action,
) async {
  await tapVisible(tester, find.byTooltip(l10n.photosMenu(description)));
  await tester.tap(find.text(action).last);
  await tester.settle();
}

void main() {
  setUp(() => setUpApp(salonSettings: true));

  testWidgets('the gallery with the photo taken down marked, and a spot', (
    tester,
  ) async {
    await open(tester, location: _photos);
    expect(find.byType(SalonShell), findsOneWidget);
    expect(
      find.text(l10n.photosChipLabel(l10n.photosGallery, '3/12')),
      findsOneWidget,
    );
    expect(find.text('Bancada de manicure com luz natural'), findsOneWidget);
    expect(find.text(l10n.photosTakenDownTag), findsOneWidget);
    expect(
      find.textContaining(
        l10n.photoTakenDown(
          'aparece o rosto de uma cliente que não autorizou a foto',
        ),
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.photosSpots(9)), findsOneWidget);
    expect(find.text(l10n.photosOrderHint), findsOneWidget);
  });

  testWidgets('a new photo of the gallery waits for the declaration', (
    tester,
  ) async {
    await fakePicker();
    await open(tester, location: _photos);
    await tapVisible(tester, find.text(l10n.photosAdd));
    expect(find.text(l10n.photoNewGallery), findsOneWidget);
    await tester.tap(find.text(l10n.photoChoose));
    await tester.settle();
    await tester.enterText(_input(l10n.photoDescription), 'Sala de estética');
    await tester.pump();
    final publish = find.widgetWithText(HButton, l10n.photoPublish);
    expect(tester.widget<HButton>(publish).onPressed, isNull);
    await tapVisible(tester, find.bySemanticsLabel(l10n.photoAuthorization));
    await tester.tap(find.text(l10n.photoPublish));
    await tester.settle();
    expect(find.text(l10n.photosPublishedToast), findsOneWidget);
    expect(find.text('Sala de estética'), findsOneWidget);
    expect(find.text(l10n.photosSpots(8)), findsOneWidget);
  });

  testWidgets('closing the sheet sends nothing', (tester) async {
    await open(tester, location: _photos);
    await tapVisible(tester, find.text(l10n.photosAdd));
    await tester.tap(find.bySemanticsLabel(l10n.photoClose));
    await tester.settle();
    expect(find.text(l10n.photoNewGallery), findsNothing);
    expect(find.text(l10n.photosSpots(9)), findsOneWidget);
  });

  testWidgets('moving, describing and deleting a photo', (tester) async {
    await open(tester, location: _photos);
    await _menu(
      tester,
      'Bancada de manicure com luz natural',
      l10n.photosMoveBack,
    );
    expect(find.text(l10n.photosMovedToast), findsOneWidget);
    await _menu(tester, 'Salão com espelhos iluminados', l10n.photosEdit);
    await tester.enterText(_input(l10n.photoDescription), 'Espelhos');
    await tester.tap(find.text(l10n.photoSave));
    await tester.settle();
    expect(find.text(l10n.photosSavedToast), findsOneWidget);
    expect(find.text('Espelhos'), findsOneWidget);
    await _menu(tester, 'Espelhos', l10n.photosDelete);
    expect(find.text(l10n.photosDeleteTitle), findsOneWidget);
    await tester.tap(find.text(l10n.photosKeep));
    await tester.settle();
    expect(find.text('Espelhos'), findsOneWidget);
    await _menu(tester, 'Espelhos', l10n.photosDelete);
    await tester.tap(find.text(l10n.photosDeleteConfirm));
    await tester.settle();
    expect(find.text(l10n.photosDeletedToast), findsOneWidget);
    expect(find.text('Espelhos'), findsNothing);
  });

  testWidgets('the photo taken down opens with its reason, not deleted', (
    tester,
  ) async {
    await open(tester, location: _photos);
    await tapVisible(
      tester,
      find.bySemanticsLabel(RegExp('^Salão visto da entrada')),
    );
    expect(
      find.textContaining(l10n.photosTakenDownClient, findRichText: true),
      findsWidgets,
    );
    expect(find.text(l10n.photosDelete), findsNothing);
    await tester.tap(find.bySemanticsLabel(l10n.photoClose));
    await tester.settle();
  });

  testWidgets('the services: "Trocar" and "Adicionar"', (tester) async {
    await open(tester, location: _photos);
    await tester.tap(find.textContaining('${l10n.photosServices} · '));
    await tester.settle();
    expect(find.text('Escova modelada'), findsOneWidget);
    expect(find.text(l10n.photosServiceOne), findsOneWidget);
    expect(find.text(l10n.photosServiceNoPhoto), findsNWidgets(3));
    await tapVisible(
      tester,
      find.bySemanticsLabel('${l10n.photosAddShort} · Corte feminino'),
    );
    expect(find.text(l10n.photoNewService('Corte feminino')), findsOneWidget);
  });

  testWidgets('the portfolio by the address: her photos, another reads hers', (
    tester,
  ) async {
    await open(
      tester,
      location: '$_photos?kind=portfolio&staff=${DemoIds.anaPaula}',
    );
    expect(find.text('Coloração · Morena iluminada'), findsOneWidget);
    expect(find.text(l10n.photosStaffPhoto('Ana Paula')), findsOneWidget);
    await tester.tap(find.textContaining('Bianca'));
    await tester.settle();
    expect(find.text(l10n.photosPortfolioEmptyTitle('Bianca')), findsOneWidget);
  });

  testWidgets('a new photo of the portfolio picks a service she does', (
    tester,
  ) async {
    await fakePicker();
    await open(
      tester,
      location: '$_photos?kind=portfolio&staff=${DemoIds.anaPaula}',
    );
    await tapVisible(tester, find.text(l10n.photosAdd));
    await tester.tap(find.text(l10n.photoChoose));
    await tester.settle();
    expect(find.text(l10n.photoServiceHint('Ana Paula')), findsOneWidget);
    await tester.enterText(_input(l10n.photoTitle), 'Long bob');
    await tapVisible(tester, find.bySemanticsLabel(l10n.photoService));
    await tester.tap(find.text('Corte feminino').last);
    await tester.settle();
    await tapVisible(tester, find.bySemanticsLabel(l10n.photoAuthorization));
    await tester.tap(find.text(l10n.photoPublish));
    await tester.settle();
    expect(find.text('Corte feminino · Long bob'), findsOneWidget);
  });

  testWidgets('a refusal keeps the photo chosen for "Tentar de novo"', (
    tester,
  ) async {
    await fakePicker();
    await open(
      tester,
      location: '$_photos?kind=portfolio&staff=${DemoIds.anaPaula}',
    );
    await tapVisible(tester, find.text(l10n.photosAdd));
    await tester.tap(find.text(l10n.photoChoose));
    await tester.settle();
    await tapVisible(tester, find.bySemanticsLabel(l10n.photoAuthorization));
    await tester.tap(find.text(l10n.photoPublish));
    await tester.settle();
    expect(
      find.textContaining(
        l10n.photoRefusalPortfolioService,
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.photoRetry), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.photoPreviewSemantic), findsOneWidget);
  });

  testWidgets('a professional changes only her own photo and portfolio', (
    tester,
  ) async {
    // Even by the address of the gallery, only her portfolio (T077).
    await open(tester, location: '/e/${DemoIds.dalia}/photos?kind=gallery');
    expect(find.text(l10n.photosOnlyHers), findsOneWidget);
    expect(find.text(l10n.photosGalleryEmptyTitle), findsNothing);
    expect(find.textContaining('${l10n.photosGallery} · '), findsNothing);
    expect(find.textContaining('${l10n.photosServices} · '), findsNothing);
    expect(find.text(l10n.photosStaffPhoto('Ana Paula')), findsOneWidget);
    expect(find.text(l10n.photosAddShort), findsOneWidget);
  });

  testWidgets('a professional of another salon by the address', (tester) async {
    await open(
      tester,
      location: '$_photos?kind=portfolio&staff=${DemoIds.juliana}',
    );
    expect(find.text(l10n.notFoundTitle), findsOneWidget);
  });

  testWidgets('loading, offline with its message, then nobody on the team', (
    tester,
  ) async {
    final repository = _MockPhotos();
    await getIt.unregister<CatalogPhotosRepository>();
    getIt.registerSingleton<CatalogPhotosRepository>(repository);
    final answer = Completer<Result<SalonPhotos>>();
    when(() => repository.load(any())).thenAnswer((_) => answer.future);
    await open(tester, location: _photos);
    expect(find.byType(PhotosSkeleton), findsOneWidget);
    answer.complete(const Failure(NetworkFailure()));
    await tester.settle();
    expect(find.text(l10n.photosOffline), findsOneWidget);
    when(() => repository.load(any())).thenAnswer(
      (_) async =>
          Success(salonPhotos().copyWith(team: const [], services: const [])),
    );
    await tester.tap(find.text(l10n.previewRetry));
    await tester.settle();
    await tester.tap(find.textContaining('${l10n.photosServices} · '));
    await tester.settle();
    expect(find.text(l10n.photosServicesEmpty), findsOneWidget);
    await tester.tap(find.textContaining('${l10n.photosPortfolio} · '));
    await tester.settle();
    expect(find.text(l10n.photosNoTeam), findsOneWidget);
  });

  testWidgets('a failure of an action is told', (tester) async {
    final repository = _MockPhotos();
    await getIt.unregister<CatalogPhotosRepository>();
    getIt.registerSingleton<CatalogPhotosRepository>(repository);
    when(() => repository.load(any()))
        .thenAnswer((_) async => Success(salonPhotos()));
    when(() => repository.delete(any())).thenAnswer(
      (_) async => const Failure(ConflictFailure(code: 'taken_down')),
    );
    await open(tester, location: _photos);
    await _menu(tester, 'Foto g1', l10n.photosDelete);
    await tester.tap(find.text(l10n.photosDeleteConfirm));
    await tester.settle();
    expect(find.text(l10n.photoRefusalTakenDown), findsOneWidget);
  });

  testWidgets('phone, 640 px and font 2.0 keep everything readable', (
    tester,
  ) async {
    await open(tester, location: _photos, size: phoneScreen);
    expect(tester.takeException(), isNull);
    await open(
      tester,
      location: _photos,
      size: const Size(640, 900),
      textScale: 2,
    );
    expect(find.text(l10n.identityTitle), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
