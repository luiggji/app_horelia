import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/supabase_appointments_repository.dart';
import 'package:horelia_cliente/features/reviews/data/mappers/review_mapper.dart';
import 'package:horelia_cliente/features/reviews/data/repositories/supabase_reviews_repository.dart';
import 'package:horelia_cliente/features/reviews/data/services/reviews_service.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_draft.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../helpers/fake_agenda.dart';

const String _fixtures = '../../supabase/tests/fixtures/rpc';

Object? _fixture(String name) =>
    jsonDecode(File('$_fixtures/$name.json').readAsStringSync());

/// A review sent or deleted on the database tells the appointments, wired
/// as in the DI, so "Anteriores" and the detail read again at once (spec
/// 007, rule 17): no live signal comes for a review.
void main() {
  late FakeAgenda agenda;
  late SupabaseAppointmentsRepository appointments;
  late SupabaseReviewsRepository reviews;
  late Map<String, Object? Function()> answers;
  late int changes;
  late StreamSubscription<void> watching;

  setUp(() {
    agenda = FakeAgenda();
    appointments = SupabaseAppointmentsRepository(
      agenda.service,
      signals: (_) => const Stream.empty(),
      resumes: () => const Stream.empty(),
    );
    answers = {};
    reviews = SupabaseReviewsRepository(
      service: ReviewsService(
        (function, params) async => answers[function]!(),
        upload: (path, bytes) async {},
        accountId: () => 'account-1',
      ),
      mapper: ReviewMapper(
        catalogMediaUrl: (path) => 'catalog/$path',
        reviewMediaUrl: (path) => 'review/$path',
      ),
      appointments: appointments,
    );
    changes = 0;
    watching = appointments.watchChanges().listen((_) => changes++);
  });

  tearDown(() async {
    await watching.cancel();
    await appointments.dispose();
  });

  ReviewDraft draft(String appointmentId) =>
      ReviewDraft(appointmentId: appointmentId, requestId: 'q1', rating: 5);

  // The appointment of the fixtures.
  String sentAppointment() => '1fed3483-728a-4a29-aab7-ecf8f9618fd0';

  test('a review sent makes the appointments load again', () async {
    answers['submit_review'] = () => _fixture('submit_review');

    final sent = await reviews.submit(draft(sentAppointment()));
    await pumpEventQueue();

    expect(sent, isA<Success<Object?>>());
    expect(changes, 1);
  });

  test('a review deleted makes the appointments load again', () async {
    answers['delete_my_review'] = () => _fixture('delete_my_review');

    final deleted = await reviews.delete('review-1');
    await pumpEventQueue();

    expect(deleted, isA<Success<void>>());
    expect(changes, 1);
  });

  test('a refusal changes nothing', () async {
    answers['submit_review'] = () => throw const PostgrestException(
      message: 'review_window_closed',
      code: 'P0001',
    );

    final sent = await reviews.submit(draft(sentAppointment()));
    await pumpEventQueue();

    expect(sent.failureOrNull, isA<ConflictFailure>());
    expect(changes, 0);
  });

  test('without the appointments wired it still sends', () async {
    final alone = SupabaseReviewsRepository(
      service: ReviewsService(
        (function, params) async => _fixture('submit_review'),
        upload: (path, bytes) async {},
        accountId: () => 'account-1',
      ),
      mapper: ReviewMapper(
        catalogMediaUrl: (path) => path,
        reviewMediaUrl: (path) => path,
      ),
    );

    expect(
      await alone.submit(draft(sentAppointment())),
      isA<Success<Object?>>(),
    );
  });
}
