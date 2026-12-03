import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/notifications/data/mappers/notification_mapper.dart';
import 'package:horelia_cliente/features/notifications/data/models/notification_dto.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';

/// The two notices of spec 007 on the list (CLI-51, T085), with the data
/// each one needs to open where it leads (contracts/avisos.md).
void main() {
  NotificationDto dto(
    String kind, {
    String id = 'n1',
    String? slug = 'studio-bela-flor',
    String? appointment = 'a1',
  }) => NotificationDto.read({
    'id': id,
    'kind': kind,
    'title': 'Studio Bela Flor',
    'body':
        'Studio Bela Flor: como foi o seu atendimento de manicure em gel? '
        'Conte em poucos toques.',
    'delivered_at': '2026-12-02T13:00:00Z',
    'timezone': 'America/Sao_Paulo',
    'read': false,
    'has_offer': false,
    'place_slug': slug,
    'appointment_id': appointment,
  });

  test('"Como foi?" is the invitation to review, with its appointment', () {
    final item = NotificationMapper.toItems([dto('review_invitation')]).single;

    expect(item.kind, NotificationKind.reviewInvitation);
    expect(item.appointmentId, 'a1');
    // The sentence is the one the database wrote, as it came.
    expect(item.body, startsWith('Studio Bela Flor: como foi'));
  });

  test('the reply of the salon carries the place it opens', () {
    final item = NotificationMapper.toItems([dto('review_replied')]).single;

    expect(item.kind, NotificationKind.reviewReply);
    expect(item.placeSlug, 'studio-bela-flor');
  });

  test('the kind of each value, and none for an unknown one', () {
    expect(
      NotificationMapper.kind('review_invitation'),
      NotificationKind.reviewInvitation,
    );
    expect(
      NotificationMapper.kind('review_replied'),
      NotificationKind.reviewReply,
    );
    expect(NotificationMapper.kind('review_request'), isNull);
    expect(NotificationMapper.kind('something_new'), isNull);
  });

  test('a notice of a kind this build does not know is left out', () {
    final items = NotificationMapper.toItems([
      dto('review_replied', id: 'reply'),
      dto('review_disputed', id: 'future'),
    ]);

    expect([for (final item in items) item.id], ['reply']);
  });

  group('the three notices of spec 008', () {
    test('booked and moved by the salon carry their appointment', () {
      final items = NotificationMapper.toItems([
        dto('appointment_booked_by_establishment', id: 'b'),
        dto('appointment_rescheduled_by_establishment', id: 'r'),
      ]);

      expect(
        {for (final item in items) item.id: (item.kind, item.appointmentId)},
        {
          'b': (NotificationKind.appointmentBookedByEstablishment, 'a1'),
          'r': (NotificationKind.appointmentRescheduledByEstablishment, 'a1'),
        },
      );
    });

    NotificationDto merge(Map<String, Object?> extra) => NotificationDto.read({
      'id': 'm',
      'kind': 'client_merge_request',
      'title': 'Juntar o seu histórico',
      'body': 'Studio Bela Flor quer juntar o seu histórico.',
      'delivered_at': '2026-12-02T13:00:00Z',
      'timezone': 'America/Sao_Paulo',
      'read': false,
      'has_offer': false,
      'place_slug': 'studio-bela-flor',
      'appointment_id': null,
      ...extra,
    });

    test(
      'the request of the salon carries merge_request_id of the payload',
      () {
        final item = NotificationMapper.toItems([
          merge({
            'payload': {'merge_request_id': 'r1', 'expires_at': '2026-12-09'},
          }),
        ]).single;

        expect(item.kind, NotificationKind.clientMergeRequest);
        expect(item.mergeRequestId, 'r1');
        expect(item.appointmentId, isNull);
      },
    );

    test('or beside the other ids; none when it is missing', () {
      expect(
        NotificationMapper.toItems([
          merge({'merge_request_id': 'r2'}),
        ]).single.mergeRequestId,
        'r2',
      );
      expect(
        NotificationMapper.toItems([
          merge({'payload': <String, Object?>{}}),
        ]).single.mergeRequestId,
        isNull,
      );
      expect(
        NotificationMapper.toItems([
          merge({'payload': 'nope'}),
        ]).single.mergeRequestId,
        isNull,
      );
    });
  });
}
