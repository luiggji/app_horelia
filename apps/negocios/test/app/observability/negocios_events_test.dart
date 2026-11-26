import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/access/ui/view_models/code_view_model.dart';
import 'package:horelia_negocios/features/access/ui/view_models/establishments_state.dart';
import 'package:horelia_negocios/features/access/ui/view_models/establishments_view_model.dart';
import 'package:horelia_negocios/features/access/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_appointment_mapper.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/block_time_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/block_time_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/cancel_by_salon_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/release_block_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/salon_appointment_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/salon_appointment_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/agenda_fixtures.dart';
import '../../helpers/recording_analytics.dart';
import '../../helpers/test_app.dart';

class _MockAgenda extends Mock implements SalonAgendaRepository;

class _MockEstablishments extends Mock implements EstablishmentsRepository;

/// The product events of Horélia Negócios (ADR-0023): names and kinds only,
/// never an e-mail, a code, a client's name or the reason of a cancel.
void main() {
  final email = EmailAddress.parse('marina@bela.com').valueOrNull!;
  late RecordingAnalytics analytics;

  setUpAll(() {
    registerFallbackValue(email);
    registerFallbackValue(CloseOutcome.completed);
    registerFallbackValue(DateTime.utc(2026));
  });
  setUp(() => analytics = RecordingAnalytics());

  void expectNoPersonalData() {
    final all = analytics.described.join(' ');
    expect(all, isNot(contains('marina')));
    expect(all, isNot(contains('123456')));
    expect(all, isNot(contains('Maria')));
    expect(all, isNot(contains('Saiu cedo')));
  }

  test('the sign-in funnel', () async {
    final auth = MockAuthRepository();
    when(() => auth.requestEmailCode(any()))
        .thenAnswer((_) async => const Failure(NetworkFailure()));
    when(() => auth.verifyEmailCode(any(), any()))
        .thenAnswer((_) async => const Success(SignInOutcome.signedIn));
    final signIn = SignInViewModel(auth, analytics: analytics);
    await signIn.submit('marina@bela.com');
    when(() => auth.requestEmailCode(any()))
        .thenAnswer((_) async => const Success(null));
    await signIn.submit('marina@bela.com');
    final code = CodeViewModel(auth, email: email, analytics: analytics);
    await code.verify('123456');
    await Future<void>.delayed(Duration.zero);
    expect(analytics.described, [
      'sign_in_failed {method: email_code, failure: network}',
      'sign_in_code_requested {method: email_code}',
      'sign_in_completed {method: email_code}',
    ]);
    expectNoPersonalData();
    await signIn.close();
    await code.close();
  });

  test('accepting an invitation', () async {
    final repository = _MockEstablishments();
    when(() => repository.acceptInvitation('inv'))
        .thenAnswer((_) async => const Failure(NotFoundFailure()));
    final viewModel = EstablishmentsViewModel(repository, analytics: analytics)
      ..emit(
        EstablishmentsState.success(
          data: MyEstablishments(
            invitations: [
              PendingInvitation(
                id: 'inv',
                establishmentName: 'Ateliê Íris',
                role: MembershipRole.professional,
                expiresAt: DateTime.utc(2026, 12),
              ),
            ],
          ),
        ),
      );
    await viewModel.accept('inv');
    await Future<void>.delayed(Duration.zero);
    expect(analytics.described, [
      'invitation_accept_failed {failure: not_found}',
    ]);
    await viewModel.close();
  });

  test('the actions of the agenda', () async {
    final repository = _MockAgenda();
    when(
      () => repository.watchChanges(
        any(),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => repository.blockTime(
        establishmentId: any(named: 'establishmentId'),
        staffMemberId: any(named: 'staffMemberId'),
        startsAt: any(named: 'startsAt'),
        endsAt: any(named: 'endsAt'),
        note: any(named: 'note'),
      ),
    ).thenAnswer((_) async => const Success(BlockConflict([])));
    when(() => repository.releaseBlock('b1'))
        .thenAnswer((_) async => const Success(null));
    when(() => repository.cancelBySalon(apptId, any()))
        .thenAnswer((_) async => const Success(null));
    when(() => repository.close(apptId, any())).thenAnswer(
      (_) async => const Failure(ConflictFailure(code: 'no_show_too_early')),
    );
    when(() => repository.appointment(apptId)).thenAnswer(
      (_) async => Success(SalonAppointmentMapper.fromJson(appointmentJson())!),
    );

    final block = BlockTimeViewModel(
      repository,
      establishmentId: salonId,
      zone: EstablishmentTimeZone.saoPaulo,
      initial: const BlockForm(
        staffMemberId: ana,
        date: SalonDate(2026, 11, 28),
        startMinute: 600,
        endMinute: 660,
        note: 'Maria',
      ),
      analytics: analytics,
    );
    await block.submit();
    final release = ReleaseBlockViewModel(
      repository,
      blockId: 'b1',
      analytics: analytics,
    );
    await release.release();
    final cancel = CancelBySalonViewModel(
      repository,
      appointmentId: apptId,
      analytics: analytics,
    )..edit('Saiu cedo');
    await cancel.submit();
    final detail = SalonAppointmentViewModel(
      repository,
      establishmentId: salonId,
      appointmentId: apptId,
      analytics: analytics,
    );
    await detail.load();
    expect(detail.state, isA<SalonAppointmentSuccess>());
    await detail.finish(CloseOutcome.noShow);
    await Future<void>.delayed(Duration.zero);
    expect(analytics.described, [
      'agenda_block_refused {failure: agenda_conflict}',
      'agenda_block_released {}',
      'appointment_cancelled_by_salon {}',
      'appointment_close_failed {outcome: no_show, failure: no_show_too_early}',
    ]);
    expectNoPersonalData();
    await block.close();
    await release.close();
    await cancel.close();
    await detail.close();
  });
}
