import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/permissions/data/repositories/demo_permissions_repository.dart';
import 'package:horelia_cliente/features/permissions/data/repositories/device_location_repository.dart';
import 'package:horelia_cliente/features/permissions/data/repositories/device_permissions_repository.dart';
import 'package:horelia_cliente/features/permissions/data/services/device_location_service.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/geo_position.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_core/horelia_core.dart';

/// A phone whose answers the test sets.
class _Phone extends Fake implements GeolocatorPlatform {
  LocationPermission permission = LocationPermission.whileInUse;
  LocationPermission afterAsking = LocationPermission.whileInUse;
  bool serviceOn = true;
  Future<Position> Function()? reading;
  int asked = 0;
  int read = 0;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async {
    asked++;
    return permission = afterAsking;
  }

  @override
  Future<bool> isLocationServiceEnabled() async => serviceOn;

  @override
  Future<Position> getCurrentPosition({LocationSettings? locationSettings}) {
    read++;
    return reading?.call() ??
        Future.value(
          Position(
            latitude: -23.295123,
            longitude: -50.076891,
            timestamp: DateTime.utc(2026, 11, 26),
            accuracy: 100,
            altitude: 0,
            altitudeAccuracy: 0,
            heading: 0,
            headingAccuracy: 0,
            speed: 0,
            speedAccuracy: 0,
          ),
        );
  }
}

class _MutableClock implements Clock {
  DateTime now = DateTime.utc(2026, 11, 26, 12);

  @override
  DateTime nowUtc() => now;
}

void main() {
  late _Phone phone;
  late DeviceLocationService service;

  setUp(() {
    phone = _Phone();
    service = DeviceLocationService(platform: phone);
  });

  group('DeviceLocationService', () {
    test('reads the position rounded to three decimal places', () async {
      expect(
        await service.current(),
        const GeoPosition(latitude: -23.295, longitude: -50.077),
      );
    });

    test('never asks while reading; refused is unknown', () async {
      phone.permission = LocationPermission.denied;

      expect(await service.current(), isNull);
      expect(phone.asked, 0);
      expect(phone.read, 0);
    });

    test('with the location of the phone off, unknown', () async {
      phone.serviceOn = false;

      expect(await service.current(), isNull);
      expect(phone.read, 0);
    });

    test('a reading that takes more than 5 s is unknown', () {
      fakeAsync((async) {
        phone.reading = () => Completer<Position>().future;
        GeoPosition? position = const GeoPosition(latitude: 0, longitude: 0);
        unawaited(service.current().then((value) => position = value));
        async.elapse(const Duration(seconds: 6));
        expect(position, isNull);
      });
    });

    test('an error of the phone is unknown, not a crash', () async {
      phone.reading = () =>
          Future.error(const LocationServiceDisabledException());

      expect(await service.current(), isNull);
    });

    test('asks once; the approximate one counts; forever denied does not '
        'ask', () async {
      phone.permission = LocationPermission.denied;
      expect(await service.request(), isTrue);
      expect(phone.asked, 1);

      phone
        ..permission = LocationPermission.denied
        ..afterAsking = LocationPermission.denied;
      expect(await service.request(), isFalse);

      phone.permission = LocationPermission.deniedForever;
      expect(await service.request(), isFalse);
      expect(phone.asked, 2);

      phone.permission = LocationPermission.always;
      expect(await service.request(), isTrue);
      expect(phone.asked, 2);
    });

    test('says nothing about where she is in its text', () {
      expect(
        const GeoPosition(latitude: -23.295, longitude: -50.077).toString(),
        'GeoPosition',
      );
    });
  });

  group('DeviceLocationRepository', () {
    test('reads again only after five minutes, in memory', () async {
      final clock = _MutableClock();
      final repository = DeviceLocationRepository(service, clock: clock);

      await repository.currentPosition();
      await repository.currentPosition();
      expect(phone.read, 1);

      clock.now = clock.now.add(const Duration(minutes: 5));
      await repository.currentPosition();
      expect(phone.read, 2);

      repository.forget();
      await repository.currentPosition();
      expect(phone.read, 3);
    });
  });

  group('DevicePermissionsRepository', () {
    late DemoController demo;
    late DevicePermissionsRepository repository;

    setUp(() {
      demo = DemoController(clock: FixedClock(DateTime.utc(2026, 11, 26)));
      addTearDown(demo.dispose);
      repository = DevicePermissionsRepository(
        others: DemoPermissionsRepository(demo),
        location: service,
        positions: DeviceLocationRepository(service),
      );
    });

    test(
      'the location is asked of the phone, and the answer is kept',
      () async {
        phone
          ..permission = LocationPermission.denied
          ..afterAsking = LocationPermission.denied;

        expect(
          (await repository.request(PermissionKind.location)).valueOrNull,
          isFalse,
        );
        expect(phone.asked, 1);
        expect(
          (await repository.isAnswered(PermissionKind.location)).valueOrNull,
          isTrue,
        );
      },
    );

    test('the notifications stay in the demonstration', () async {
      final result = await repository.request(PermissionKind.notifications);

      expect(result.valueOrNull, isTrue);
      expect(phone.asked, 0);
      await repository.decline(PermissionKind.location);
      expect(
        (await repository.isAnswered(PermissionKind.location)).valueOrNull,
        isTrue,
      );
    });
  });
}
