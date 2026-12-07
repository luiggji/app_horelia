// The expected lines are kept whole, to read as PostHog shows them.
// ignore_for_file: lines_longer_than_80_chars
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';

import '../../helpers/recording_analytics.dart';

// Spec 008, T059 (FR-037): the events carry flags, counts and short codes,
// never a name, a phone, a note or an id.
void main() {
  test('each event with exactly its properties', () async {
    final analytics = RecordingAnalytics();
    await SalonBookingEvents.started(analytics, SalonBookingEntry.agenda);
    await SalonBookingEvents.started(analytics, SalonBookingEntry.record);
    await SalonBookingEvents.done(
      analytics,
      fitIn: true,
      newClient: false,
      duration: const Duration(seconds: 42),
    );
    await SalonBookingEvents.refused(
      analytics,
      const ConflictFailure(code: ConflictCodes.slotUnavailable),
    );
    await SalonBookingEvents.rescheduled(analytics, staffChanged: true);
    await SalonBookingEvents.recordOpened(analytics);
    await SalonBookingEvents.noteSaved(analytics);
    await SalonBookingEvents.mergeRequested(analytics);
    expect(analytics.described, [
      'salon_booking_started {entry: agenda}',
      'salon_booking_started {entry: record}',
      'salon_booking_done {fit_in: true, new_client: false, duration_ms: 42000}',
      'salon_booking_refused {code: slot_unavailable}',
      'salon_reschedule_done {staff_changed: true}',
      'client_record_opened {}',
      'client_note_saved {}',
      'client_merge_requested {}',
    ]);
  });

  test('a refusal never carries a message, only its kind', () async {
    final analytics = RecordingAnalytics();
    await SalonBookingEvents.refused(
      analytics,
      const ConflictFailure(code: 'Dona Cida +5543988887777'),
    );
    await SalonBookingEvents.refused(analytics, const NetworkFailure());
    expect(analytics.described, [
      'salon_booking_refused {code: conflict}',
      'salon_booking_refused {code: network}',
    ]);
  });

  test('no property value is a text that could hold personal data', () async {
    final analytics = RecordingAnalytics();
    await SalonBookingEvents.done(
      analytics,
      fitIn: false,
      newClient: true,
      duration: Duration.zero,
    );
    await SalonBookingEvents.rescheduled(analytics, staffChanged: false);
    for (final (_, properties) in analytics.events) {
      for (final value in properties!.values) {
        expect(value, anyOf(isA<bool>(), isA<int>()));
      }
    }
  });
}
