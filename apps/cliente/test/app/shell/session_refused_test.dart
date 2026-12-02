import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/shell/session_notice_host.dart';
import 'package:horelia_cliente/app/shell/session_notice_view_model.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/supabase_appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointments_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointments_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/views/appointments_view.dart';
import 'package:horelia_cliente/features/booking/data/services/agenda_service.dart';
import 'package:horelia_cliente/features/notifications/data/repositories/supabase_notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/data/services/notifications_service.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notifications_view_model.dart';
import 'package:horelia_cliente/features/notifications/ui/views/notifications_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/fake_account_services.dart';
import '../../helpers/flow_b_fixtures.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/pump_routed.dart';

/// An account deleted elsewhere while the phone still holds its token: the
/// database refuses every call with `account_deleted` (spec 003, US-017
/// scenario 5, FR-024). No repository forwards it by hand: `guardSupabase`
/// hands it to the real session the app registered.
void main() {
  late FakeAccountServices services;
  late List<String> called;

  Future<Object?> refused(String function, Map<String, Object?> _) async {
    called.add(function);
    throw const PostgrestException(message: 'account_deleted', code: 'P0001');
  }

  String? accountId() => services.current?.user.id;

  setUp(() async {
    called = [];
    services = await FakeAccountServices.create();
    services.session.handleAccountRefusals();
    getIt
      ..registerSingleton<AuthRepository>(services.session)
      ..registerSingleton<Clock>(fixedClock)
      ..registerFactory<SessionNoticeViewModel>(
        () => SessionNoticeViewModel(getIt()),
      );
  });

  tearDown(() async {
    await getIt.reset();
    await services.dispose();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> expectNoticeOnceAsGuest(WidgetTester tester) async {
    expect(find.text(l10n.sessionEndedNotice), findsOneWidget);
    expect(services.session.session, AuthSession.guest);
    expect(services.current, isNull);
    // The notice goes away by itself and does not come back.
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.text(l10n.sessionEndedNotice), findsNothing);
  }

  testWidgets('from Agendamentos: the notice once, and the invitation there', (
    tester,
  ) async {
    services.signIn();
    final repository = SupabaseAppointmentsRepository(
      AgendaService(refused, accountId: accountId, mediaUrl: (path) => path),
      signals: (_) => const Stream.empty(),
      resumes: () => const Stream.empty(),
    );
    addTearDown(repository.dispose);
    getIt.registerFactoryParam<AppointmentsViewModel, AppointmentsTab, void>(
      (tab, _) => AppointmentsViewModel(repository, getIt(), tab: tab),
    );

    final router = await tester.pumpRouted(
      // In the app, the tab is inside the Scaffold of the shell.
      const SessionNoticeHost(child: Scaffold(body: AppointmentsView())),
    );
    await settle(tester);

    expect(called, contains('list_my_appointments'));
    // She stays on the screen she was on, now as a guest (FR-024).
    expect(router.uri.path, '/start');
    expect(find.text(l10n.appointmentsGuestTitle), findsOneWidget);
    await expectNoticeOnceAsGuest(tester);
  });

  testWidgets('from Notificações: the notice once, and the invitation there', (
    tester,
  ) async {
    services.signIn();
    final repository = SupabaseNotificationsRepository(
      NotificationsService(refused, accountId: accountId),
      signals: (_) => const Stream.empty(),
      resumes: () => const Stream.empty(),
    );
    addTearDown(repository.dispose);
    getIt.registerFactory<NotificationsViewModel>(
      () => NotificationsViewModel(repository),
    );

    final router = await tester.pumpRouted(
      const SessionNoticeHost(child: NotificationsView()),
    );
    await settle(tester);

    expect(called, contains('list_my_notifications'));
    expect(router.uri.path, '/start');
    // Not an error: the screen asks for an account, as for any guest.
    expect(find.text(l10n.notificationsGuestTitle), findsOneWidget);
    await expectNoticeOnceAsGuest(tester);
  });

  testWidgets('a guest is never told anything', (tester) async {
    await services.session.continueAsGuest();
    final repository = SupabaseNotificationsRepository(
      NotificationsService(refused, accountId: accountId),
      signals: (_) => const Stream.empty(),
      resumes: () => const Stream.empty(),
    );
    addTearDown(repository.dispose);
    getIt.registerFactory<NotificationsViewModel>(
      () => NotificationsViewModel(repository),
    );

    await tester.pumpRouted(
      const SessionNoticeHost(child: NotificationsView()),
    );
    await settle(tester);

    expect(called, isEmpty);
    expect(find.text(l10n.notificationsGuestTitle), findsOneWidget);
    expect(find.text(l10n.sessionEndedNotice), findsNothing);
  });
}
