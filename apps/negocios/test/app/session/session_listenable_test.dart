import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_app.dart';

// A 1 × 1 transparent PNG.
final Uint8List _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0'
  'C8AAAAASUVORK5CYII=',
);

void main() {
  late MockAuthRepository auth;
  late StreamController<AuthSession> sessions;

  setUp(() {
    auth = MockAuthRepository();
    sessions = StreamController<AuthSession>.broadcast();
    when(auth.watchSession).thenAnswer((_) => sessions.stream);
    when(auth.currentSession)
        .thenAnswer((_) async => const Success(AuthSession.signedIn));
  });
  tearDown(() => sessions.close());

  test('the end of a session, and only the end, clears the images', () async {
    var cleared = 0;
    final session = SessionListenable(auth, onEnded: () => cleared++);
    addTearDown(session.dispose);
    await session.start();
    expect(cleared, 0, reason: 'starting signed in clears nothing');
    sessions.add(AuthSession.needsProfile);
    await Future<void>.delayed(Duration.zero);
    expect(cleared, 0, reason: 'still signed in');
    sessions.add(AuthSession.none);
    await Future<void>.delayed(Duration.zero);
    expect(cleared, 1);
    sessions.add(AuthSession.none);
    await Future<void>.delayed(Duration.zero);
    expect(cleared, 1, reason: 'signed out already');
  });

  test('a device that starts signed out clears nothing', () async {
    when(auth.currentSession)
        .thenAnswer((_) async => const Success(AuthSession.none));
    var cleared = 0;
    final session = SessionListenable(auth, onEnded: () => cleared++);
    addTearDown(session.dispose);
    await session.start();
    expect(cleared, 0);
  });

  testWidgets('by default the photos kept in memory go away', (tester) async {
    final session = SessionListenable(auth);
    addTearDown(session.dispose);
    await tester.runAsync(session.start);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Image.memory(_pixel),
      ),
    );
    await tester.runAsync(
      () => precacheImage(
        MemoryImage(_pixel),
        tester.element(find.byType(Image)),
      ),
    );
    await tester.pumpWidget(const SizedBox());
    final cache = PaintingBinding.instance.imageCache;
    expect(cache.currentSize, greaterThan(0));
    sessions.add(AuthSession.none);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    expect(cache.currentSize, 0);
    expect(cache.liveImageCount, 0);
  });
}
