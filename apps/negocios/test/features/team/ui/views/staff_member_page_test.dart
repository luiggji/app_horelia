import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';
import 'package:horelia_negocios/features/team/domain/repositories/salon_team_repository.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';
import '../../team_fixtures.dart';

class _MockRepository extends Mock implements SalonTeamRepository;

const _salon = '/e/${DemoIds.belaFlor}';
const _ana = '$_salon/team/${DemoIds.anaPaula}';

Future<GoRouter> _open(
  WidgetTester tester, {
  String location = _ana,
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

Future<_MockRepository> _mock() async {
  final repository = _MockRepository();
  await getIt.unregister<SalonTeamRepository>();
  getIt.registerSingleton<SalonTeamRepository>(repository);
  return repository;
}

Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is HTextField && widget.label == label,
);

Finder _input(String label) =>
    find.descendant(of: _field(label).first, matching: find.byType(TextField));

Finder _tab(String label) =>
    find.descendant(of: find.byType(HTabs), matching: find.text(label));

void main() {
  setUp(() => setUpApp(salonSettings: true));

  testWidgets('the public profile, how the client sees, the portfolio', (
    tester,
  ) async {
    await _open(tester);
    expect(find.text('Ana Paula'), findsWidgets);
    expect(find.text(l10n.teamStatusActive), findsOneWidget);
    expect(find.text(l10n.staffProfileSection), findsOneWidget);
    expect(find.text(l10n.staffHowClientSees), findsOneWidget);
    expect(find.text(l10n.staffPortfolioCount(14)), findsOneWidget);
    expect(find.text(l10n.staffSeeTimeOff), findsOneWidget);
    expect(find.text(l10n.teamDeactivate), findsOneWidget);
    for (final tab in [
      l10n.staffTabProfile,
      l10n.staffTabServices,
      l10n.staffTabSchedule,
      l10n.staffTabPortfolio,
    ]) {
      expect(_tab(tab), findsOneWidget);
    }
    expect(find.text(l10n.staffCounter(9, 40)), findsOneWidget);
  });

  testWidgets('the services by category, and the schedule', (tester) async {
    await _open(tester);
    await tester.tap(_tab(l10n.staffTabServices));
    await tester.settle();
    expect(find.text(l10n.staffServicesSection), findsOneWidget);
    expect(find.text('Cabelo'), findsOneWidget);
    expect(find.text('Escova modelada'), findsOneWidget);
    expect(find.text(l10n.staffBeforeSaveTitle), findsOneWidget);
    await tester.tap(_tab(l10n.staffTabSchedule));
    await tester.settle();
    expect(
      find.text(l10n.staffScheduleTimeZone(l10n.staffZoneBrasilia)),
      findsOneWidget,
    );
    expect(find.text(l10n.staffSameAsSalon), findsOneWidget);
    expect(find.text(l10n.staffSalonHoursTitle), findsOneWidget);
    expect(find.text(l10n.staffSalonClosed), findsWidgets);
    // Sunday off: turning it on starts at 09:00 to 18:00, but the salon
    // does not open then; saving says so and sends nothing.
    expect(find.text('18:00'), findsOneWidget);
    await tester.tap(find.text(l10n.staffDayOffOf('Domingo')));
    await tester.settle();
    expect(find.text(l10n.staffUnsaved), findsOneWidget);
    expect(find.text('18:00'), findsNWidgets(2));
    await tester.tap(find.text(l10n.staffSave));
    await tester.settle();
    expect(find.text(l10n.scheduleMustFitClosed('Domingo')), findsOneWidget);
    expect(find.text(l10n.staffSavedToast), findsNothing);
    // Sunday off again and Saturday off: it fits and saves.
    await tester.tap(find.text('Domingo').first);
    await tester.settle();
    expect(find.text(l10n.staffUnsaved), findsNothing);
    await tester.ensureVisible(find.text('Sábado').first);
    await tester.settle();
    await tester.tap(find.text('Sábado').first);
    await tester.settle();
    await tester.tap(find.text(l10n.staffSave));
    await tester.settle();
    expect(find.text(l10n.staffSavedToast), findsOneWidget);
  });

  testWidgets('the portfolio opens NGW-15', (tester) async {
    final router = await _open(tester);
    await tester.tap(_tab(l10n.staffTabPortfolio));
    await tester.settle();
    await tester.tap(find.text(l10n.staffPortfolioOpen));
    await tester.settle();
    expect(router.state.uri.path, '$_salon/photos');
    expect(router.state.uri.queryParameters, {
      'kind': 'portfolio',
      'staff': DemoIds.anaPaula,
    });
  });

  testWidgets('"Trocar foto" opens her photo in NGW-15', (tester) async {
    final router = await _open(tester);
    await tester.tap(find.text(l10n.staffPhotoChange));
    await tester.settle();
    expect(router.state.uri.path, '$_salon/photos');
    expect(router.state.uri.queryParameters, {
      'kind': 'portfolio',
      'staff': DemoIds.anaPaula,
    });
  });

  testWidgets('"Ver folgas" opens her time off', (tester) async {
    final router = await _open(tester);
    await tester.tap(find.text(l10n.staffSeeTimeOff));
    await tester.settle();
    expect(router.state.uri.path, '$_salon/time-off');
    expect(router.state.uri.queryParameters['staff'], DemoIds.anaPaula);
  });

  testWidgets('editing and saving; the guard asks before leaving', (
    tester,
  ) async {
    final router = await _open(tester);
    await tester.enterText(_input(l10n.staffBio), 'Cabelos com saúde.');
    await tester.settle();
    expect(find.text(l10n.staffUnsaved), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(l10n.staffBackSemantic));
    await tester.settle();
    expect(find.text(l10n.unsavedChangesTitle), findsOneWidget);
    await tester.tap(find.text(l10n.unsavedChangesStay));
    await tester.settle();
    expect(router.state.uri.path, _ana);
    await tester.tap(find.text(l10n.staffSave));
    await tester.settle();
    expect(find.text(l10n.staffSavedToast), findsOneWidget);
    expect(find.text(l10n.staffUnsaved), findsNothing);
    await tester.tap(find.bySemanticsLabel(l10n.staffBackSemantic));
    await tester.settle();
    expect(router.state.uri.path, '$_salon/team');
  });

  testWidgets('a refusal points at its field, what she typed stays', (
    tester,
  ) async {
    await _open(tester);
    await tester.enterText(_input(l10n.staffDisplayName), 'A');
    await tester.settle();
    await tester.tap(find.text(l10n.staffSave));
    await tester.settle();
    expect(find.text(l10n.teamRefusalDisplayName), findsWidgets);
    expect(
      find.descendant(
        of: _input(l10n.staffDisplayName),
        matching: find.text('A'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text(l10n.staffDiscard));
    await tester.settle();
    expect(find.text(l10n.staffUnsaved), findsNothing);
  });

  testWidgets('a presentation of 300 characters, counted', (tester) async {
    await _open(tester);
    await tester.enterText(_input(l10n.staffBio), 'a' * 300);
    await tester.settle();
    expect(find.textContaining(l10n.staffCounter(300, 300)), findsOneWidget);
  });

  testWidgets('deactivated by link: the notice, erase and reactivate', (
    tester,
  ) async {
    await _open(tester, location: '$_salon/team/${DemoIds.juliana}');
    expect(
      find.textContaining(
        l10n.staffInactiveLead('Juliana'),
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.staffHiddenWhileInactive), findsOneWidget);
    expect(find.text(l10n.teamReactivate), findsOneWidget);
    expect(find.text(l10n.staffSeeTimeOff), findsNothing);
    // Reactivating at the limit of the plan.
    await tester.tap(find.text(l10n.teamReactivate));
    await tester.settle();
    expect(find.text(l10n.staffLimitTitle), findsOneWidget);
    await tester.tap(find.text(l10n.previewUnderstood));
    await tester.settle();
    // Erasing: "não dá para desfazer", then gone.
    await tester.tap(find.text(l10n.staffErase));
    await tester.settle();
    expect(find.text(l10n.staffEraseTitle('Juliana')), findsOneWidget);
    expect(find.text(l10n.staffErasePortfolio(14)), findsOneWidget);
    await tester.tap(find.text(l10n.staffEraseBack));
    await tester.settle();
    expect(find.text(l10n.staffEraseTitle('Juliana')), findsNothing);
    await tester.tap(find.text(l10n.staffErase));
    await tester.settle();
    await tester.tap(find.text(l10n.staffEraseButton));
    await tester.settle();
    expect(find.text(l10n.staffErasedToast('Juliana')), findsOneWidget);
    expect(
      find.textContaining(l10n.staffDataErasedMessage, findRichText: true),
      findsOneWidget,
    );
    expect(find.text(l10n.staffErase), findsNothing);
  });

  testWidgets('deactivating passes by the sheet "O que muda"', (tester) async {
    await _open(tester);
    await tester.tap(find.text(l10n.teamDeactivate));
    await tester.settle();
    expect(find.text(l10n.teamDeactivatedToast('Ana Paula')), findsOneWidget);
    expect(find.text(l10n.teamStatusInactive), findsOneWidget);
  });

  testWidgets('of another salon or nonexistent, by link', (tester) async {
    final router = await _open(
      tester,
      location: '$_salon/team/5c2d9f10-1111-4b6e-8d00-0000000000ff',
    );
    expect(find.text(l10n.staffNotFoundTitle), findsOneWidget);
    await tester.tap(find.text(l10n.staffBackToTeam));
    await tester.settle();
    expect(router.state.uri.path, '$_salon/team');
  });

  testWidgets('offline, then the record on retry', (tester) async {
    final repository = await _mock();
    when(() => repository.loadMember(DemoIds.belaFlor, DemoIds.anaPaula))
        .thenAnswer((_) async => const Failure(NetworkFailure()));
    await _open(tester);
    expect(find.text(l10n.staffOfflineMessage), findsOneWidget);
    when(() => repository.loadMember(DemoIds.belaFlor, DemoIds.anaPaula))
        .thenAnswer(
          (_) async => Success(
            team(
              staff: [
                const StaffMember(
                  id: DemoIds.anaPaula,
                  displayName: 'Ana Paula',
                  canEditProfile: true,
                ),
              ],
            ),
          ),
        );
    await tester.tap(find.text(l10n.previewRetry));
    await tester.settle();
    expect(find.text(l10n.staffProfileSection), findsOneWidget);
  });

  testWidgets('loading shows the flower', (tester) async {
    final repository = await _mock();
    final completer = Completer<Result<SalonTeam>>();
    when(() => repository.loadMember(DemoIds.belaFlor, DemoIds.anaPaula))
        .thenAnswer((_) => completer.future);
    await _open(tester);
    expect(find.bySemanticsLabel(l10n.staffLoading), findsOneWidget);
    completer.complete(const Failure(ServerFailure()));
    await tester.settle();
    expect(find.text(l10n.errorGenericTitle), findsOneWidget);
  });

  testWidgets('the professional herself: her profile and her time off', (
    tester,
  ) async {
    await _open(
      tester,
      location: '/e/${DemoIds.dalia}/team/${DemoIds.bianca}',
      size: phoneScreen,
    );
    expect(find.text(l10n.staffMyProfile), findsOneWidget);
    expect(find.text(l10n.staffSetByOwner), findsOneWidget);
    expect(find.text(l10n.staffMyServices), findsOneWidget);
    expect(find.text(l10n.staffMyTimeOff), findsOneWidget);
    expect(_tab(l10n.staffTabServices), findsNothing);
    expect(find.text(l10n.teamDeactivate), findsNothing);
    expect(_field(l10n.staffDisplayName), findsNothing);
    expect(_field(l10n.staffBio), findsOneWidget);
  });

  testWidgets('a colleague seen by a professional: only to consult', (
    tester,
  ) async {
    await _open(
      tester,
      location: '/e/${DemoIds.dalia}/team/${DemoIds.anaPaula}',
    );
    expect(find.text(l10n.teamReadOnlyHint), findsOneWidget);
    expect(find.text(l10n.staffSave), findsNothing);
  });

  testWidgets('a new one: created and opened', (tester) async {
    await getIt<SalonTeamRepository>().setActive(DemoIds.carla, active: false);
    final router = await _open(tester, location: '$_salon/team/new');
    expect(find.text(l10n.staffNewTitle), findsOneWidget);
    expect(_tab(l10n.staffTabSchedule), findsNothing);
    await tester.enterText(_input(l10n.staffDisplayName), 'Paula');
    await tester.settle();
    await tester.tap(find.text(l10n.staffSave));
    await tester.settle();
    expect(find.text(l10n.unsavedChangesTitle), findsNothing);
    expect(find.text(l10n.staffCreatedToast('Paula')), findsOneWidget);
    expect(router.state.uri.path, startsWith('$_salon/team/demo-staff-'));
  });

  testWidgets('a new one for a professional goes back to the team', (
    tester,
  ) async {
    final router = await _open(
      tester,
      location: '/e/${DemoIds.dalia}/team/new',
    );
    expect(find.text(l10n.staffOnlyOwner), findsOneWidget);
    expect(router.state.uri.path, '/e/${DemoIds.dalia}/team');
  });

  testWidgets('on the phone, at text size 2.0', (tester) async {
    await _open(tester, size: phoneScreen, textScale: 2);
    expect(tester.takeException(), isNull);
    expect(find.text(l10n.staffProfileSection), findsOneWidget);
    await tester.tap(_tab(l10n.staffTabSchedule));
    await tester.settle();
    expect(tester.takeException(), isNull);
  });
}
