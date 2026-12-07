import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/app.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/agenda_fixtures.dart';
import '../../../../helpers/test_app.dart';

class _MockRepository extends Mock implements SalonAgendaRepository;

class _MockEstablishments extends Mock implements EstablishmentsRepository;

/// The gate over [establishments], replacing the one of the app.
void registerAccessGateOnly(EstablishmentsRepository establishments) =>
    getIt.registerSingleton<AccessGate>(AccessGate(establishments));

/// T136, finding 4, on screen: the agenda of a person taken off the salon
/// leaves for the salon picker, on the clock (the access watch of spec 010)
/// or when the tab comes back.
void main() {
  setUpAll(() {
    registerFallbackValue(const SalonDate(2026, 11, 27));
    registerFallbackValue(AgendaView.day);
  });

  late int calls;

  /// The agenda opens; every fetch after [openFetches] is refused.
  Future<void> withAccessTakenAway({int openFetches = 1}) async {
    await setUpApp();
    await getIt<SessionListenable>().start();
    calls = 0;
    final repository = _MockRepository();
    when(
      () => repository.agenda(
        establishmentId: any(named: 'establishmentId'),
        from: any(named: 'from'),
        view: any(named: 'view'),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer(
      (_) async => calls++ < openFetches
          ? Success(agendaOf())
          : const Failure(PermissionFailure()),
    );
    when(
      () => repository.watchChanges(
        any(),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer((_) => const Stream.empty());
    getIt
      ..unregister<SalonAgendaRepository>()
      ..registerSingleton<SalonAgendaRepository>(repository);
  }

  late GoRouter router;

  Future<String> openAgenda(WidgetTester tester) async {
    useScreen(tester, wideScreen);
    router = createRouter(
      session: getIt<SessionListenable>(),
      initialLocation: '/e/${DemoIds.belaFlor}/agenda',
    );
    addTearDown(router.dispose);
    await tester.pumpRouter(router);
    await tester.settle();
    return router.routerDelegate.currentConfiguration.uri.toString();
  }

  String location(WidgetTester tester) =>
      router.routerDelegate.currentConfiguration.uri.path;

  // Spec 010 (T067): the check every five minutes moved from the agenda to
  // the top of the app (AccessWatch), which reads get_my_access.
  testWidgets('five minutes later the agenda is gone, with the notice, and '
      'she is at the salon picker', (tester) async {
    await withAccessTakenAway();
    final establishments = getIt<EstablishmentsRepository>();
    final access = _MockEstablishments();
    var accessReads = 0;
    when(access.list).thenAnswer((_) => establishments.list());
    when(() => access.getAccess(any())).thenAnswer(
      (invocation) async => accessReads++ == 0
          ? await establishments.getAccess(
              invocation.positionalArguments.single as String,
            )
          : const Failure(NotFoundFailure()),
    );
    getIt
      ..unregister<EstablishmentsRepository>()
      ..registerSingleton<EstablishmentsRepository>(access)
      ..unregister<AccessGate>();
    registerAccessGateOnly(access);
    useScreen(tester, wideScreen);
    router = createRouter(
      session: getIt<SessionListenable>(),
      initialLocation: '/e/${DemoIds.belaFlor}/agenda',
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      HoreliaNegociosApp(flavor: AppFlavor.dev, router: router),
    );
    await tester.settle();
    expect(location(tester), '/e/${DemoIds.belaFlor}/agenda');
    expect(find.text('Maria Souza'), findsWidgets);
    await getIt<AccessGate>().refresh(DemoIds.belaFlor);

    await tester.pump(const Duration(minutes: 5));
    await tester.settle();

    expect(find.text(l10n.agendaAccessLost), findsOneWidget);
    expect(find.text('Maria Souza'), findsNothing);
    expect(location(tester), EstablishmentsRoute.path);
    await tester.pump(const Duration(seconds: 5));
    // The app goes, and its watch with it.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a hidden tab waits; coming back finds the access gone', (
    tester,
  ) async {
    await withAccessTakenAway();
    await openAgenda(tester);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump(const Duration(minutes: 15));
    expect(calls, 1);
    expect(find.text('Maria Souza'), findsWidgets);

    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.settle();

    expect(calls, 2);
    expect(find.text('Maria Souza'), findsNothing);
    expect(location(tester), EstablishmentsRoute.path);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('access refused when opening keeps the "Sem acesso" screen', (
    tester,
  ) async {
    await withAccessTakenAway(openFetches: 0);
    final start = await openAgenda(tester);
    expect(start, '/e/${DemoIds.belaFlor}/agenda');
    expect(find.text(l10n.agendaNoPermissionTitle), findsOneWidget);
    expect(find.text(l10n.agendaAccessLost), findsNothing);
  });
}
