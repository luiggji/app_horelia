// The real channel is inspected and driven without a server, through members
// the Supabase packages mark as internal.
// ignore_for_file: invalid_use_of_internal_member

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late SupabaseClient client;
  late SupabaseRealtimeTransport transport;

  setUp(() {
    client = SupabaseClient(
      'http://127.0.0.1:54321',
      'sb_publishable_test',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    transport = SupabaseRealtimeTransport(client);
  });

  tearDown(() async {
    await client.dispose();
  });

  test('opens a private channel on the topic and leaves it on close', () async {
    final link = transport.open(
      'agenda:est-1',
      onMessage: () {},
      onStatus: (_) {},
    );

    final channels = client.getChannels();
    expect(channels, hasLength(1));
    expect(channels.single.topic, 'realtime:agenda:est-1');
    final config = channels.single.params['config'] as Map<String, dynamic>;
    expect(config['private'], isTrue);

    await link.close();
    expect(client.getChannels(), isEmpty);
  });

  test('any broadcast event is a signal, and its payload is ignored', () {
    var messages = 0;
    transport.open(
      'client:profile-1',
      onMessage: () => messages++,
      onStatus: (_) {},
    );

    client.getChannels().single
      ..trigger('broadcast', {
        'event': 'appointment_changed',
        'payload': <String, dynamic>{'day': '2026-11-27'},
      })
      ..trigger('broadcast', {
        'event': 'waitlist_changed',
        'payload': <String, dynamic>{},
      });

    expect(messages, 2);
  });

  test('reports the link states the channel goes through', () {
    final states = <RealtimeLinkStatus>[];
    transport.open('agenda:est-1', onMessage: () {}, onStatus: states.add);
    final channel = client.getChannels().single
      ..trigger('phx_error', <String, dynamic>{})
      ..trigger('phx_close', <String, dynamic>{});

    expect(channel.topic, 'realtime:agenda:est-1');
    expect(states, contains(RealtimeLinkStatus.error));
    expect(states, contains(RealtimeLinkStatus.closed));
  });

  test('hands only renewed tokens over', () async {
    final tokens = <String>[];
    final subscription = transport.accessTokenRefreshes.listen(tokens.add);

    final session = Session(
      accessToken: 'token-2',
      tokenType: 'bearer',
      user: const User(
        id: 'profile-1',
        appMetadata: <String, dynamic>{},
        userMetadata: <String, dynamic>{},
        aud: 'authenticated',
        createdAt: '2026-11-24T00:00:00Z',
      ),
    );
    client.auth
      ..notifyAllSubscribers(AuthChangeEvent.signedIn, session: session)
      ..notifyAllSubscribers(AuthChangeEvent.tokenRefreshed, session: session);
    await Future<void>.delayed(Duration.zero);

    expect(tokens, ['token-2']);
    await subscription.cancel();

    await transport.updateAccessToken('token-2');
    expect(client.realtime.accessToken, 'token-2');
  });
}
