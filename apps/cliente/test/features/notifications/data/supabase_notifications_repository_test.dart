import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/notifications/data/mappers/notification_mapper.dart';
import 'package:horelia_cliente/features/notifications/data/models/notification_dto.dart';
import 'package:horelia_cliente/features/notifications/data/repositories/supabase_notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/data/services/notifications_service.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/waitlist_offer.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../helpers/fake_agenda.dart';

void main() {
  late List<AgendaCall> calls;
  late Map<String, Object? Function(Map<String, Object?>)> answers;
  late String? account;
  late StreamController<void> topic;
  late StreamController<void> resumes;
  late List<String> topics;
  late SupabaseNotificationsRepository repository;

  void answer(String function, Object? value) =>
      answers[function] = (_) => value;

  List<Map<String, Object?>> paramsOf(String function) => [
    for (final call in calls)
      if (call.function == function) call.params,
  ];

  setUp(() {
    calls = [];
    answers = {};
    account = agendaAccountId;
    topic = StreamController<void>.broadcast();
    resumes = StreamController<void>.broadcast();
    topics = [];
    repository = SupabaseNotificationsRepository(
      NotificationsService((function, params) async {
        calls.add((function: function, params: params));
        final value = answers[function]!(params);
        if (value is Exception) throw value;
        return value;
      }, accountId: () => account),
      signals: (name) {
        topics.add(name);
        return topic.stream;
      },
      resumes: () => resumes.stream,
    );
  });

  tearDown(() async {
    await repository.dispose();
    await topic.close();
    await resumes.close();
  });

  Map<String, Object?> notification({
    String id = 'n1',
    String kind = 'appointment_cancelled_by_establishment',
    String deliveredAt = '2026-11-20T13:00:00Z',
    bool hasOffer = false,
  }) => {
    'id': id,
    'kind': kind,
    'title': 'Horário cancelado',
    'body': 'Studio Bela Flor cancelou o seu horário de sexta.',
    'delivered_at': deliveredAt,
    'timezone': 'America/Sao_Paulo',
    'read': false,
    'place_slug': 'studio-bela-flor',
    'appointment_id': 'a1',
    'has_offer': hasOffer,
  };

  group('list', () {
    test('reads every kind the app knows, newest first', () async {
      answer('list_my_notifications', [
        notification(id: 'old', deliveredAt: '2026-11-19T13:00:00Z'),
        notification(id: 'new', kind: 'waitlist_opening', hasOffer: true),
        notification(id: 'future', kind: 'something_new'),
      ]);

      final items = (await repository.list()).valueOrNull!;

      expect([for (final item in items) item.id], ['new', 'old']);
      expect(items.first.kind, NotificationKind.waitlistOpening);
      expect(items.first.hasOffer, isTrue);
      expect(
        items.last.kind,
        NotificationKind.appointmentCancelledByEstablishment,
      );
      expect(items.last.sentAt.hour, 10);
      expect(items.last.appointmentId, 'a1');
      expect(paramsOf('list_my_notifications').single['p_limit'], 50);
    });

    test('reads the list inside an object too', () async {
      answer('list_my_notifications', {
        'notifications': [notification()],
      });

      expect((await repository.list()).valueOrNull, hasLength(1));
    });

    test('a guest is invited to sign in, nothing is asked', () async {
      account = null;

      expect(
        (await repository.list()).failureOrNull,
        isA<UnauthenticatedFailure>(),
      );
      expect(
        (await repository.activeChannels()).failureOrNull,
        isA<UnauthenticatedFailure>(),
      );
      expect(calls, isEmpty);
    });

    test('without connection it is a network failure', () async {
      answer('list_my_notifications', const SocketException('x'));

      expect((await repository.list()).failureOrNull, isA<NetworkFailure>());
    });
  });

  group('the dot on the bell', () {
    test('counts now, at the signal of the account and after a read', () async {
      var count = 2;
      answers['count_my_unread_notifications'] = (_) => count;
      answer('mark_notification_read', null);
      final counts = <int>[];
      final subscription = repository.watchUnreadCount().listen(counts.add);
      await pumpEventQueue();

      count = 3;
      topic.add(null);
      await pumpEventQueue();
      count = 1;
      await repository.markRead('n1');
      await pumpEventQueue();
      count = 0;
      resumes.add(null);
      await pumpEventQueue();

      expect(counts, [2, 3, 1, 0]);
      expect(topics, ['client:$agendaAccountId']);
      expect(paramsOf('mark_notification_read').single, {
        'p_notification_id': 'n1',
      });
      await subscription.cancel();
    });

    test('follows the account of the session: another account signed in '
        'on the phone', () async {
      final sessions = StreamController<void>.broadcast();
      final topicSubscribers = <String, int>{};
      final following = SupabaseNotificationsRepository(
        NotificationsService((function, params) async {
          calls.add((function: function, params: params));
          return account == null ? 0 : (account == 'other' ? 7 : 2);
        }, accountId: () => account),
        signals: (name) {
          topics.add(name);
          return StreamController<void>(
            onListen: () =>
                topicSubscribers[name] = (topicSubscribers[name] ?? 0) + 1,
            onCancel: () =>
                topicSubscribers[name] = topicSubscribers[name]! - 1,
          ).stream;
        },
        resumes: () => resumes.stream,
        accountChanges: () => sessions.stream,
      );
      final counts = <int>[];
      final subscription = following.watchUnreadCount().listen(counts.add);
      await pumpEventQueue();

      // A token refresh of the same account changes nothing.
      sessions.add(null);
      await pumpEventQueue();
      account = null;
      sessions.add(null);
      await pumpEventQueue();
      account = 'other';
      sessions.add(null);
      await pumpEventQueue();

      expect(counts, [2, 0, 7]);
      expect(topics, ['client:$agendaAccountId', 'client:other']);
      expect(topicSubscribers, {
        'client:$agendaAccountId': 0,
        'client:other': 1,
      });
      await subscription.cancel();
      expect(topicSubscribers['client:other'], 0);
      await following.dispose();
      await sessions.close();
    });

    test('a guest has no dot and no topic', () async {
      account = null;
      final counts = <int>[];
      final subscription = repository.watchUnreadCount().listen(counts.add);
      await pumpEventQueue();

      expect(counts, [0]);
      expect(topics, isEmpty);
      await subscription.cancel();
    });

    test('a count that does not load keeps the last one', () async {
      answer('count_my_unread_notifications', const SocketException('x'));
      final counts = <int>[];
      final subscription = repository.watchUnreadCount().listen(counts.add);
      await pumpEventQueue();

      expect(counts, isEmpty);
      await subscription.cancel();
    });

    test('mark all as read', () async {
      answer('mark_all_notifications_read', null);

      expect(await repository.markAllRead(), isA<Success<void>>());
    });
  });

  group('preferences', () {
    final all = {
      'reminder_lead': 'hours_6',
      'waitlist_opening': false,
      'push': true,
      'email': false,
      'review_invitation': false,
    };
    const shown = NotificationPreferences(
      reminderLead: ReminderLead.hours6,
      waitlist: false,
      email: false,
      reviewInvitation: false,
    );

    test('reads the five choices', () async {
      answer('get_notification_preferences', all);

      expect((await repository.preferences()).valueOrNull, shown);
    });

    test('an account that never chose has every switch on (Q3)', () async {
      answer('get_notification_preferences', <String, Object?>{});

      expect(
        (await repository.preferences()).valueOrNull,
        const NotificationPreferences(),
      );
    });

    test('saves one switch alone, by its key', () async {
      answer('set_notification_preference', all);

      for (final (key, name) in [
        (PreferenceKey.waitlist, 'waitlist_opening'),
        (PreferenceKey.push, 'push'),
        (PreferenceKey.email, 'email'),
        (PreferenceKey.reviewInvitation, 'review_invitation'),
      ]) {
        final saved = await repository.setPreference(key, value: false);
        expect(saved.valueOrNull, shown);
        expect(paramsOf('set_notification_preference').last, {
          'p_key': name,
          'p_value': false,
        });
      }
    });

    test('the refusals of a switch are conflicts', () async {
      for (final code in [
        ConflictCodes.invalidPreferenceKey,
        ConflictCodes.invalidPreferenceValue,
        ConflictCodes.accountDeleted,
      ]) {
        answer(
          'set_notification_preference',
          PostgrestException(message: code, code: 'P0001'),
        );
        expect(
          (await repository.setPreference(
            PreferenceKey.email,
            value: true,
          )).failureOrNull,
          isA<ConflictFailure>().having((f) => f.code, 'code', code),
        );
      }
    });

    test('saves the lead and reads every choice after it', () async {
      answer('save_notification_preferences', {'reminder_lead': 'hours_6'});
      answer('get_notification_preferences', all);

      final saved = await repository.saveReminderLead(ReminderLead.hours6);

      expect(saved.valueOrNull, shown);
      expect(
        paramsOf('save_notification_preferences').single['p_reminder_lead'],
        'hours_6',
      );
    });

    test('a guest is invited to sign in, nothing is asked', () async {
      account = null;

      expect(
        (await repository.setPreference(
          PreferenceKey.push,
          value: true,
        )).failureOrNull,
        isA<UnauthenticatedFailure>(),
      );
      expect(
        (await repository.saveReminderLead(ReminderLead.hours2)).failureOrNull,
        isA<UnauthenticatedFailure>(),
      );
      expect(calls, isEmpty);
    });
  });

  test('the channels on today', () async {
    answer('get_notification_channels', {
      'in_app': true,
      'email': true,
      'whatsapp': false,
      'push': false,
    });

    expect(
      (await repository.activeChannels()).valueOrNull,
      const NotificationChannels(email: true),
    );
  });

  group('waitlistOffer', () {
    test('opens on the day with the services of the request', () async {
      answer('get_waitlist_offer', {
        'status': 'open',
        'entry_id': 'w1',
        'establishment_id': 'p1',
        'slug': 'studio-bela-flor',
        'timezone': 'America/Sao_Paulo',
        'date': '2026-11-21',
        'local_date': '2026-11-21',
        'periods': ['morning'],
        'lines': [
          {
            'service_id': 'escova',
            'variant_id': null,
            'addon_ids': <String>[],
            'staff_member_id': null,
          },
          {
            'service_id': 'progressiva',
            'variant_id': 'medio',
            'addon_ids': ['hidratacao'],
            'staff_member_id': 'ana',
          },
        ],
      });

      final offer = (await repository.waitlistOffer('n1')).valueOrNull!;

      expect(offer, isA<WaitlistOfferOpen>());
      final open = offer as WaitlistOfferOpen;
      expect(open.slug, 'studio-bela-flor');
      expect(open.serviceCodes, ['escova', 'progressiva~medio~hidratacao']);
      expect(open.professionalId, 'ana');
      expect(open.day.utc, DateTime.utc(2026, 11, 21, 3));
      expect(paramsOf('get_waitlist_offer').single['p_notification_id'], 'n1');
    });

    test('an entry that is over is expired', () async {
      answer('get_waitlist_offer', {'status': 'expired'});

      expect(
        (await repository.waitlistOffer('n1')).valueOrNull,
        isA<WaitlistOfferExpired>(),
      );
    });

    test('a request with nothing to book is expired too', () {
      expect(
        NotificationMapper.toOffer(
          WaitlistOfferDto.read({
            'status': 'open',
            'slug': 'studio-bela-flor',
            'timezone': 'America/Sao_Paulo',
            'date': '2026-11-21',
            'lines': <Object>[],
          }),
        ),
        isA<WaitlistOfferExpired>(),
      );
      expect(
        NotificationMapper.toOffer(
          WaitlistOfferDto.read({
            'status': 'open',
            'slug': 'studio-bela-flor',
            'timezone': 'America/Sao_Paulo',
            'lines': <Object>[],
          }),
        ),
        isA<WaitlistOfferExpired>(),
      );
    });

    test('one that is not hers is not found', () async {
      answers['get_waitlist_offer'] = (_) => throw const SocketException('x');

      expect(
        (await repository.waitlistOffer('n1')).failureOrNull,
        isA<NetworkFailure>(),
      );
    });
  });
}
