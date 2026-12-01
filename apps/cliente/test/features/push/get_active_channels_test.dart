import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_permission.dart';
import 'package:horelia_cliente/features/push/domain/repositories/push_repository.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/get_active_channels.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

class _Notifications extends Mock implements NotificationsRepository;

class _Push extends Mock implements PushRepository;

void main() {
  late _Notifications notifications;
  late _Push push;
  late GetActiveChannels channels;

  void given({
    NotificationChannels on = const NotificationChannels(
      push: true,
      email: true,
    ),
    NotificationPreferences chosen = const NotificationPreferences(),
    PushPermission permission = PushPermission.granted,
  }) {
    when(() => notifications.activeChannels())
        .thenAnswer((_) async => Success(on));
    when(() => notifications.preferences())
        .thenAnswer((_) async => Success(chosen));
    when(() => push.permission()).thenAnswer((_) async => Success(permission));
  }

  setUp(() {
    notifications = _Notifications();
    push = _Push();
    channels = GetActiveChannels(notifications, push);
  });

  test('every channel on, chosen and allowed', () async {
    given();
    expect(
      (await channels()).valueOrNull,
      const NotificationChannels(push: true, email: true),
    );
  });

  test('a channel Horélia keeps off is never named', () async {
    given(on: const NotificationChannels(whatsapp: true));
    expect((await channels()).valueOrNull, const NotificationChannels());
  });

  test('a channel she turned off is not named', () async {
    given(chosen: const NotificationPreferences(push: false, email: false));
    expect((await channels()).valueOrNull, const NotificationChannels());
  });

  test('push needs the permission of this phone', () async {
    for (final permission in [
      PushPermission.denied,
      PushPermission.notAsked,
      PushPermission.unsupported,
    ]) {
      given(permission: permission);
      expect(
        (await channels()).valueOrNull,
        const NotificationChannels(email: true),
        reason: permission.name,
      );
    }
  });

  test(
    'a failure of the channels or of the preferences is a failure',
    () async {
      given();
      when(() => notifications.activeChannels())
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      expect((await channels()).failureOrNull, isA<NetworkFailure>());

      given();
      when(() => notifications.preferences())
          .thenAnswer((_) async => const Failure(UnauthenticatedFailure()));
      expect((await channels()).failureOrNull, isA<UnauthenticatedFailure>());
    },
  );

  test('a permission that does not load is no push', () async {
    given();
    when(() => push.permission())
        .thenAnswer((_) async => const Failure(UnexpectedFailure()));
    expect(
      (await channels()).valueOrNull,
      const NotificationChannels(email: true),
    );
  });
}
