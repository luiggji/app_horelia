import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/system_calendar_repository.dart';
import 'package:horelia_cliente/features/appointments/data/services/device_calendar_service.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/calendar_event.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/device_calendar_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/flow_e_fixtures.dart';

class _Appointments extends Mock implements AppointmentsRepository;

class _Calendar extends Mock implements DeviceCalendarRepository;

class _FakeService implements DeviceCalendarService {
  _FakeService(this.platform, {this.answer = true, this.error});

  @override
  final CalendarPlatform platform;
  final bool answer;
  final Exception? error;
  final List<CalendarEvent> opened = [];

  @override
  Future<bool> open(CalendarEvent event) async {
    opened.add(event);
    if (error case final error?) throw error;
    return answer;
  }
}

/// "Pôr no calendário do celular" (spec 005, FR-071).
void main() {
  final event = CalendarEvent(
    title: 'Escova modelada · Studio Bela Flor',
    start: friday.start,
    end: friday.end,
  );

  group('SystemCalendarRepository', () {
    test('opens the screen of the phone on Android and iOS 17', () async {
      for (final platform in [
        CalendarPlatform.android,
        CalendarPlatform.iosSheet,
      ]) {
        final service = _FakeService(platform);

        final result = await SystemCalendarRepository(service).addEvent(event);

        expect(result, isA<Success<void>>(), reason: platform.name);
        expect(service.opened, [event]);
      }
    });

    test('where it would ask for calendar access it does not open', () async {
      final service = _FakeService(CalendarPlatform.unsupported);

      final result = await SystemCalendarRepository(service).addEvent(event);

      expect(
        (result.failureOrNull! as ConflictFailure).code,
        CalendarFailures.unavailable,
      );
      expect(service.opened, isEmpty);
    });

    test('Android with no calendar app cannot open it', () async {
      final result = await SystemCalendarRepository(
        _FakeService(CalendarPlatform.android, answer: false),
      ).addEvent(event);

      expect(
        (result.failureOrNull! as ConflictFailure).code,
        CalendarFailures.unavailable,
      );
    });

    test('closing the sheet of iOS without saving is no failure', () async {
      final result = await SystemCalendarRepository(
        _FakeService(CalendarPlatform.iosSheet, answer: false),
      ).addEvent(event);

      expect(result, isA<Success<void>>());
    });

    test('an error of the plugin cannot open it', () async {
      final result = await SystemCalendarRepository(
        _FakeService(
          CalendarPlatform.android,
          error: MissingPluginException('no'),
        ),
      ).addEvent(event);

      expect(result.failureOrNull, isA<ConflictFailure>());
    });

    test('reads the major version of iOS', () {
      expect(Add2CalendarService.iosMajorVersion('Version 17.2 (Build x)'), 17);
      expect(Add2CalendarService.iosMajorVersion('16.4.1'), 16);
      expect(Add2CalendarService.iosMajorVersion('?'), 0);
    });
  });

  group('AppointmentDetailViewModel.addToCalendar', () {
    late _Appointments appointments;
    late _Calendar calendar;

    setUp(() {
      registerFallbackValue(event);
      appointments = _Appointments();
      calendar = _Calendar();
      when(() => appointments.watchChanges())
          .thenAnswer((_) => const Stream.empty());
      when(() => calendar.addEvent(any()))
          .thenAnswer((_) async => const Success(null));
    });

    Future<AppointmentDetailViewModel> loaded(Appointment appointment) async {
      when(() => appointments.get(appointment.id))
          .thenAnswer((_) async => Success(appointment));
      final viewModel = AppointmentDetailViewModel(
        appointments,
        wednesday,
        appointment.id,
        calendar: calendar,
      );
      addTearDown(viewModel.close);
      await viewModel.load();
      return viewModel;
    }

    test('a future one opens with its times, zone and address', () async {
      final viewModel = await loaded(friday);

      expect(
        (viewModel.state as AppointmentDetailSuccess).canAddToCalendar,
        isTrue,
      );
      expect(
        await viewModel.addToCalendar('Escova · Studio'),
        CalendarAdd.opened,
      );
      final sent =
          verify(() => calendar.addEvent(captureAny())).captured.single
              as CalendarEvent;
      expect(sent.title, 'Escova · Studio');
      expect(sent.start, friday.start);
      expect(sent.end, friday.end);
      expect(sent.start.zone, friday.start.zone);
      expect(sent.location, friday.place.addressLine);
    });

    test('an address not shown is left out', () async {
      final viewModel = await loaded(
        friday.copyWith(place: friday.place.copyWith(addressLine: ' ')),
      );

      await viewModel.addToCalendar('Escova · Studio');

      final sent =
          verify(() => calendar.addEvent(captureAny())).captured.single
              as CalendarEvent;
      expect(sent.location, isNull);
    });

    for (final (name, appointment) in [
      ('cancelled', cancelled),
      (
        'cancelled by the place',
        friday.copyWith(status: AppointmentStatus.cancelledByEstablishment),
      ),
      ('past', done),
      ('started', today.copyWith(start: november(11, 9))),
    ]) {
      test('a $name one has nothing to add', () async {
        final viewModel = await loaded(appointment);

        expect(
          (viewModel.state as AppointmentDetailSuccess).canAddToCalendar,
          isFalse,
        );
        expect(await viewModel.addToCalendar('x'), CalendarAdd.ignored);
        verifyNever(() => calendar.addEvent(any()));
      });
    }

    test('a phone that cannot open it says so', () async {
      when(() => calendar.addEvent(any())).thenAnswer(
        (_) async =>
            const Failure(ConflictFailure(code: CalendarFailures.unavailable)),
      );
      final viewModel = await loaded(friday);

      expect(await viewModel.addToCalendar('x'), CalendarAdd.unavailable);
    });

    test('a second tap while it opens does nothing', () async {
      final answer = Completer<Result<void>>();
      when(() => calendar.addEvent(any())).thenAnswer((_) => answer.future);
      final viewModel = await loaded(friday);

      final first = viewModel.addToCalendar('x');
      expect(await viewModel.addToCalendar('x'), CalendarAdd.ignored);
      answer.complete(const Success(null));

      expect(await first, CalendarAdd.opened);
      verify(() => calendar.addEvent(any())).called(1);
    });

    test('without the calendar nothing opens', () async {
      when(() => appointments.get(friday.id))
          .thenAnswer((_) async => Success(friday));
      final viewModel = AppointmentDetailViewModel(
        appointments,
        wednesday,
        friday.id,
      );
      addTearDown(viewModel.close);
      await viewModel.load();

      expect(await viewModel.addToCalendar('x'), CalendarAdd.ignored);
    });
  });
}
