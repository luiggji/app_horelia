import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/identity/data/services/catalog_photo_uploader.dart';
import 'package:horelia_negocios/features/identity/domain/entities/salon_identity.dart';
import 'package:horelia_negocios/features/identity/domain/repositories/salon_identity_repository.dart';
import 'package:horelia_negocios/features/identity/ui/views/identity_page.dart';
import 'package:horelia_negocios/features/identity/ui/widgets/identity_preview.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';
import '../../identity_fixtures.dart';

class _MockRepository extends Mock implements SalonIdentityRepository;

const _identity = '/e/${DemoIds.belaFlor}/identity';

Future<GoRouter> open(
  WidgetTester tester, {
  String location = _identity,
  Size size = wideScreen,
  double textScale = 1,
}) async {
  useScreen(tester, size);
  await getIt<SessionListenable>().start();
  final router = createRouter(
    session: getIt<SessionListenable>(),
    initialLocation: location,
  );
  addTearDown(router.dispose);
  await tester.pumpRouter(router, textScale: textScale);
  await tester.settle();
  return router;
}

Finder _input(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is HTextField && widget.label == label,
  ),
  matching: find.byType(TextField),
);

Future<void> _type(WidgetTester tester, String label, String text) async {
  await tester.enterText(_input(label), text);
  await tester.pump();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pump();
  await tester.tap(finder);
  await tester.settle();
}

/// The picker of the tests: a JPEG chosen at once.
Future<void> fakePicker() async {
  await getIt.unregister<CatalogPhotoUploader>();
  getIt.registerSingleton<CatalogPhotoUploader>(
    CatalogPhotoUploader(
      choose: () async => pickedPhoto,
      reduce: (source, {required maxSide, required quality}) async =>
          (bytes: source, width: maxSide, height: maxSide),
      storage: _NoStorage(),
    ),
  );
}

class _NoStorage implements CatalogMediaStorage {
  @override
  Future<void> remove(List<String> paths) async {}

  @override
  Future<void> upload(String path, _) async {}
}

void main() {
  setUp(() => setUpApp(salonSettings: true));

  testWidgets('the identity beside how the client sees it', (tester) async {
    await open(tester);
    expect(find.byType(SalonShell), findsOneWidget);
    expect(find.text(l10n.identityTitle), findsWidgets);
    expect(find.text(l10n.identityBrand), findsOneWidget);
    expect(find.text(l10n.identityProfile), findsOneWidget);
    expect(find.byType(IdentityPreview), findsOneWidget);
    expect(find.text('#5E7A64'), findsOneWidget);
    expect(find.text('Studio Bela Flor'), findsWidgets);
    expect(find.text('Beleza que floresce no seu tempo'), findsWidgets);
    expect(find.text(l10n.identityCounter(32, 80)), findsOneWidget);
    expect(find.text(l10n.identitySendLogo), findsOneWidget);
    expect(find.text(l10n.identityChangeCover), findsOneWidget);
    expect(
      find.bySemanticsLabel(l10n.identityColorSwatch('#3F6E80')),
      findsOne,
    );
    expect(find.text(l10n.identityUnsaved), findsNothing);
  });

  testWidgets('a light color: the tone suggested, with both codes, and '
      '"Usar"', (tester) async {
    await open(tester);
    await _type(tester, l10n.identityColorCode, '#F2B8C6');
    await tester.settle();
    expect(find.text(l10n.identityColorSuggested('#916E77')), findsOneWidget);
    expect(find.text(l10n.identityColorNoReading), findsOneWidget);
    expect(find.text(l10n.identityColorPasses), findsOneWidget);
    expect(find.text('#F2B8C6'), findsWidgets);
    await tapVisible(tester, find.text(l10n.identityColorUse('#916E77')));
    expect(find.text(l10n.identityColorSuggested('#916E77')), findsNothing);
    expect(
      tester.widget<TextField>(_input(l10n.identityColorCode)).controller?.text,
      '#916E77',
    );
  });

  testWidgets('saving without the tone suggested is told', (tester) async {
    await open(tester);
    await _type(tester, l10n.identityColorCode, 'F2B8C6');
    await tester.settle();
    await tester.tap(find.text(l10n.identitySave));
    await tester.settle();
    expect(find.text(l10n.identityColorRefused), findsOneWidget);
  });

  testWidgets('a code out of the format says so', (tester) async {
    await open(tester);
    await _type(tester, l10n.identityColorCode, '#GG0000');
    expect(find.text(l10n.identityColorFormat), findsOneWidget);
  });

  testWidgets('a swatch, the phrase, the comforts: saved and in the '
      'preview', (tester) async {
    await open(tester);
    await tapVisible(
      tester,
      find.bySemanticsLabel(l10n.identityColorSwatch('#3F6E80')),
    );
    await _type(tester, l10n.identityTagline, 'Cuidado sem pressa');
    expect(find.text('Cuidado sem pressa'), findsWidgets);
    await tapVisible(tester, find.text(l10n.amenityParking).first);
    await tapVisible(tester, find.text(l10n.paymentCash).first);
    expect(find.text(l10n.identityUnsaved), findsOneWidget);
    await tester.tap(find.text(l10n.identitySave));
    await tester.settle();
    expect(find.text(l10n.identitySavedToast), findsOneWidget);
    final saved = (await getIt<SalonIdentityRepository>().load(
      DemoIds.belaFlor,
    )).valueOrNull!.saved;
    expect(saved.accentColor, '#3F6E80');
    expect(saved.tagline, 'Cuidado sem pressa');
    expect(saved.amenities, contains(Amenity.parking));
    expect(saved.paymentMethods, contains(PaymentMethod.cash));
  });

  testWidgets('the counter tells 81 characters before saving', (tester) async {
    await open(tester);
    await _type(tester, l10n.identityTagline, 'a' * 81);
    expect(find.text(l10n.identityCounter(81, 80)), findsOneWidget);
    await tester.tap(find.text(l10n.identitySave));
    await tester.settle();
    expect(find.text(l10n.identityTooLong(80)), findsOneWidget);
  });

  testWidgets('a refusal points at its field and keeps what she typed', (
    tester,
  ) async {
    await open(tester);
    await _type(tester, l10n.identityInstagram, 'studio bela');
    await tester.tap(find.text(l10n.identitySave));
    await tester.settle();
    expect(find.text(l10n.identityInstagramRefused), findsOneWidget);
    expect(
      tester.widget<TextField>(_input(l10n.identityInstagram)).controller?.text,
      'studio bela',
    );
    // "Descartar mudanças" writes everything back.
    await tester.tap(find.text(l10n.identityDiscard));
    await tester.settle();
    expect(
      tester.widget<TextField>(_input(l10n.identityInstagram)).controller?.text,
      'studiobelaflor',
    );
  });

  testWidgets('the logo goes with the declaration, then shows', (tester) async {
    await fakePicker();
    await open(tester);
    await tapVisible(tester, find.text(l10n.identitySendLogo));
    expect(find.text(l10n.photoNewLogo), findsOneWidget);
    await tester.tap(find.text(l10n.photoChoose));
    await tester.settle();
    expect(find.text(l10n.photoAuthorizationNeeded), findsOneWidget);
    await tapVisible(tester, find.bySemanticsLabel(l10n.photoAuthorization));
    await tester.tap(find.text(l10n.photoPublish));
    await tester.settle();
    expect(find.text(l10n.photoNewLogo), findsNothing);
    expect(find.text(l10n.photosPublishedToast), findsOneWidget);
    expect(find.text(l10n.identityChangeLogo), findsOneWidget);
  });

  testWidgets('only to consult: nothing to change, no buttons', (tester) async {
    await open(tester, location: '/e/${DemoIds.dalia}/identity');
    expect(find.byType(ReadOnlyBadge), findsWidgets);
    expect(find.text(l10n.identityReadOnlyHint), findsOneWidget);
    expect(find.text(l10n.identitySave), findsNothing);
    expect(find.text(l10n.identitySendLogo), findsNothing);
    expect(
      tester.widget<TextField>(_input(l10n.identityTagline)).enabled,
      isFalse,
    );
    // Without logo nor cover: the initials on a soft pink.
    expect(find.text(l10n.identityNoCover), findsOneWidget);
  });

  testWidgets('a salon not hers: "não encontrada"', (tester) async {
    await open(
      tester,
      location: '/e/7b1e0c62-4f0a-4c39-9a51-0000000000ff/identity',
    );
    expect(find.text(l10n.notFoundTitle), findsOneWidget);
  });

  testWidgets('loading, then offline with "Tentar de novo"', (tester) async {
    final repository = _MockRepository();
    await getIt.unregister<SalonIdentityRepository>();
    getIt.registerSingleton<SalonIdentityRepository>(repository);
    final answer = Completer<Result<SalonIdentity>>();
    when(() => repository.load(any())).thenAnswer((_) => answer.future);
    await open(tester);
    expect(find.byType(IdentitySkeleton), findsOneWidget);
    answer.complete(const Failure(NetworkFailure()));
    await tester.settle();
    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    when(() => repository.load(any()))
        .thenAnswer((_) async => const Failure(ServerFailure()));
    await tester.tap(find.text(l10n.previewRetry));
    await tester.settle();
    expect(find.text(l10n.errorGenericTitle), findsOneWidget);
  });

  testWidgets('the switch goes to the photos', (tester) async {
    final router = await open(tester);
    await tester.tap(find.text(l10n.identityTabPhotos));
    await tester.settle();
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '/e/${DemoIds.belaFlor}/photos',
    );
  });

  testWidgets('phone, 640 px and font 2.0 keep everything readable', (
    tester,
  ) async {
    await open(tester, size: phoneScreen);
    expect(find.byType(IdentityPreview), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('640 px and font 2.0', (tester) async {
    await open(tester, size: const Size(640, 900), textScale: 2);
    expect(find.text(l10n.identityTitle), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  test('colors from their code', () {
    expect(salonColor('#5E7A64'), const Color(0xFF5E7A64));
    expect(salonColor('5E7A64'), isNull);
    expect(salonColor(null), isNull);
    expect(logoImage(null), isNull);
    expect(logoImage(photo('l', takenDown: 'x')), isNull);
  });
}
