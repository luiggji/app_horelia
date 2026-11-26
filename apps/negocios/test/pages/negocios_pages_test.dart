import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/access/ui/views/code_view.dart';
import 'package:horelia_negocios/features/access/ui/views/establishments_view.dart';
import 'package:horelia_negocios/features/access/ui/views/sign_in_view.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/agenda/ui/views/agenda_view.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/page_golden.dart';
import '../helpers/test_app.dart';

class _MockEstablishments extends Mock implements EstablishmentsRepository;

class _MockAgenda extends Mock implements SalonAgendaRepository;

/// The page goldens of NGW-01 to NGW-04: the real screens with the
/// demonstration, on Friday 27 November 2026 at 14:20 in São Paulo (the
/// "now" of the boards). Wide boards at 1440 × 900; phone boards at
/// 390 × 844, with normal and twice the text.
void main() {
  setUpAll(() {
    registerFallbackValue(const SalonDate(2026, 11, 27));
    registerFallbackValue(AgendaView.day);
  });

  const agenda = AgendaPage(establishmentId: DemoIds.belaFlor);

  group('NGW-01', () {
    setUp(setUpApp);

    negociosPageGolden(
      'ngw_01_sign_in',
      wide: true,
      page: () => const SignInView(),
      before: (tester) async {
        await tester.enterText(
          find.byType(TextField),
          'marina@studiobelaflor.com.br',
        );
      },
    );
    negociosPageGolden(
      'ngw_01_code',
      page: () => CodeView(
        email: EmailAddress.parse('marina@studiobelaflor.com.br').valueOrNull!,
      ),
    );
  });

  group('NGW-02', () {
    setUp(setUpApp);

    negociosPageGolden(
      'ngw_02_establishments',
      wide: true,
      page: () => const EstablishmentsView(autoOpen: false),
    );
    negociosPageGolden(
      'ngw_02_establishments_phone',
      page: () => const EstablishmentsView(autoOpen: false),
    );
  });

  group('NGW-02 empty', () {
    setUp(() async {
      await setUpApp();
      final repository = _MockEstablishments();
      when(repository.list)
          .thenAnswer((_) async => const Success(MyEstablishments()));
      getIt
        ..unregister<EstablishmentsRepository>()
        ..registerSingleton<EstablishmentsRepository>(repository);
    });

    negociosPageGolden('ngw_02_empty', page: () => const EstablishmentsView());
  });

  group('NGW-03', () {
    setUp(setUpApp);

    negociosPageGolden('ngw_03_day', wide: true, page: () => agenda);
    negociosPageGolden(
      'ngw_03_week',
      wide: true,
      page: () => const AgendaPage(
        establishmentId: DemoIds.belaFlor,
        view: AgendaView.week,
      ),
    );
    negociosPageGolden('ngw_03_phone', page: () => agenda);
  });

  Future<void> agendaAnswer(
    Future<Result<SalonAgenda>> Function(int call) answer,
  ) async {
    final repository = _MockAgenda();
    var calls = 0;
    when(
      () => repository.agenda(
        establishmentId: any(named: 'establishmentId'),
        from: any(named: 'from'),
        view: any(named: 'view'),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer((_) => answer(calls++));
    when(
      () => repository.watchChanges(
        any(),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer((_) => const Stream.empty());
    await getIt.unregister<SalonAgendaRepository>();
    getIt.registerSingleton<SalonAgendaRepository>(repository);
  }

  for (final (name, answer)
      in <(String, Future<Result<SalonAgenda>> Function(int))>[
        ('loading', (_) => Completer<Result<SalonAgenda>>().future),
        ('no_permission', (_) async => const Failure(PermissionFailure())),
        ('offline', (_) async => const Failure(NetworkFailure())),
        ('error', (_) async => const Failure(ServerFailure(code: '500'))),
      ]) {
    group('NGW-03 $name', () {
      setUp(() async {
        await setUpApp();
        await agendaAnswer(answer);
      });
      negociosPageGolden('ngw_03_state_$name', wide: true, page: () => agenda);
    });
  }

  group('NGW-03 empty', () {
    setUp(() async {
      await setUpApp(now: DateTime.utc(2026, 11, 30, 17, 20));
    });
    // Monday: the salon is closed and nothing is booked.
    negociosPageGolden('ngw_03_state_empty', wide: true, page: () => agenda);
  });

  group('NGW-03 offline with the agenda open', () {
    late _Flaky flaky;
    setUp(() async {
      await setUpApp();
      flaky = _Flaky(getIt<SalonAgendaRepository>());
      getIt
        ..unregister<SalonAgendaRepository>()
        ..registerSingleton<SalonAgendaRepository>(flaky);
    });
    negociosPageGolden(
      'ngw_03_state_offline_open',
      wide: true,
      page: () => agenda,
      before: (tester) async {
        // The connection drops; coming back to the tab fetches again.
        flaky.offline = true;
        tester.binding
          ..handleAppLifecycleStateChanged(AppLifecycleState.paused)
          ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pump(const Duration(milliseconds: 400));
      },
    );
  });

  group('NGW-04', () {
    setUp(setUpApp);

    negociosPageGolden(
      'ngw_04_detail',
      wide: true,
      page: () => agenda,
      before: (tester) => tester.tap(find.text('Paula Ramos').first),
    );
    negociosPageGolden(
      'ngw_04_detail_phone',
      page: () => agenda,
      before: (tester) async {
        await tester.ensureVisible(find.text('Paula Ramos').first);
        await _wait(tester);
        await tester.tap(find.text('Paula Ramos').first);
      },
    );
    negociosPageGolden(
      'ngw_04_no_show',
      wide: true,
      page: () => agenda,
      before: (tester) async {
        await tester.tap(find.text('Paula Ramos').first);
        await _wait(tester);
        await tester.tap(find.text(l10n.detailNoShow));
      },
    );
    negociosPageGolden(
      'ngw_04_block',
      wide: true,
      page: () => const AgendaPage(
        establishmentId: DemoIds.belaFlor,
        staffMemberId: DemoIds.anaPaula,
      ),
      before: (tester) async {
        await tester.tap(find.widgetWithText(HButton, l10n.blockTimeButton));
        await _wait(tester);
        // 14:30 to 15:30 is over Maria Souza: the refusal with the list.
        await tester.tap(find.widgetWithText(HButton, l10n.blockSubmit));
      },
    );
  });

  group('NGW-04 cancel', () {
    // 10:20, before Beatriz Costa at 17:00.
    setUp(() => setUpApp(now: DateTime.utc(2026, 11, 27, 13, 20)));
    negociosPageGolden(
      'ngw_04_cancel',
      wide: true,
      page: () => const AgendaPage(
        establishmentId: DemoIds.belaFlor,
        openAppointmentId: 'a0000000-0000-4000-8000-000000000010',
      ),
      before: (tester) async {
        await tester.tap(find.text(l10n.detailCancel));
        await _wait(tester);
        await tester.enterText(
          find.byType(TextField),
          'A Ana Paula precisou sair mais cedo hoje.',
        );
      },
    );
  });
}

/// The demonstration until [offline]; then no connection for the agenda.
class _Flaky implements SalonAgendaRepository {
  _Flaky(this._inner);

  final SalonAgendaRepository _inner;
  bool offline = false;

  @override
  Future<Result<SalonAgenda>> agenda({
    required String establishmentId,
    required SalonDate from,
    required AgendaView view,
    String? staffMemberId,
  }) => offline
      ? Future.value(const Failure(NetworkFailure()))
      : _inner.agenda(
          establishmentId: establishmentId,
          from: from,
          view: view,
          staffMemberId: staffMemberId,
        );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Stream<void> watchChanges(String establishmentId, {String? staffMemberId}) =>
      _inner.watchChanges(establishmentId, staffMemberId: staffMemberId);
}

Future<void> _wait(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
