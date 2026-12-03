import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/change_preview.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';

AffectedAppointment _appointment(int n) => AffectedAppointment(
  appointmentId: 'a$n',
  startsAt: DateTime.utc(2026, 12, 9, 12),
  endsAt: DateTime.utc(2026, 12, 9, 13),
  clientLabel: 'Cliente $n',
  staffDisplayName: 'Ana',
);

void main() {
  group('ChangePreview.lines, by kind', () {
    test('service_update: the price of when they were booked', () {
      const preview = ChangePreview(
        kind: ChangeKind.serviceUpdate,
        appointmentsCount: 3,
      );
      expect(preview.lines, [const KeptPriceLine(3)]);
      expect(preview.reachesNothing, isFalse);
      expect(preview.notListed, 3);
    });

    for (final kind in [
      ChangeKind.servicePause,
      ChangeKind.serviceDelete,
      ChangeKind.staffServices,
      ChangeKind.workSchedule,
    ]) {
      test('${kind.name}: the appointments continue valid', () {
        final preview = ChangePreview(
          kind: kind,
          appointmentsCount: 2,
          appointments: [_appointment(1), _appointment(2)],
        );
        expect(preview.lines, [const KeptAppointmentsLine(2)]);
        expect(preview.notListed, 0);
        expect(preview.refused, isFalse);
      });
    }

    test('staff_deactivate: appointments, released, services alone', () {
      final preview = ChangePreview(
        kind: ChangeKind.staffDeactivate,
        appointmentsCount: 16,
        appointments: [_appointment(1), _appointment(2), _appointment(3)],
        released: const ReleasedAgenda(timeOff: 1, blocks: 2),
        servicesWithoutStaff: const [
          ServiceRef(id: 's1', name: 'Extensão de cílios'),
        ],
      );
      expect(preview.lines, [
        const KeptAppointmentsLine(16),
        const ReleasedLine(3),
        const ServicesWithoutStaffLine(['Extensão de cílios']),
      ]);
      expect(preview.notListed, 13);
    });

    test('business_hours: the schedules cut and the ones outside', () {
      const preview = ChangePreview(
        kind: ChangeKind.businessHours,
        appointmentsCount: 5,
        schedules: [
          ScheduleDiff(staffMemberId: 'a', displayName: 'Ana'),
          ScheduleDiff(staffMemberId: 'p', displayName: 'Paula'),
        ],
      );
      expect(preview.lines, [
        const KeptAppointmentsLine(5),
        const TrimmedSchedulesLine(['Ana', 'Paula']),
      ]);
    });

    for (final kind in [
      ChangeKind.closure,
      ChangeKind.holidayClose,
      ChangeKind.timeOff,
    ]) {
      test('${kind.name} over booked times will be refused', () {
        final preview = ChangePreview(
          kind: kind,
          blocking: true,
          appointmentsCount: 2,
        );
        expect(preview.lines, [const BlockingAppointmentsLine(2)]);
        expect(preview.refused, isTrue);
        expect(preview.reachesNothing, isFalse);
      });
    }

    test('a refusal already known comes first', () {
      const preview = ChangePreview(
        kind: ChangeKind.timeOff,
        refusal: 'staff_inactive',
      );
      expect(preview.lines, [const RefusalLine('staff_inactive')]);
      expect(preview.refused, isTrue);
      expect(preview.reachesNothing, isFalse);
    });

    test('nothing reached', () {
      const preview = ChangePreview(kind: ChangeKind.servicePause);
      expect(preview.lines, isEmpty);
      expect(preview.reachesNothing, isTrue);
    });
  });

  test('lines compare by value', () {
    expect(const KeptPriceLine(1), const KeptPriceLine(1));
    expect(const KeptPriceLine(1).hashCode, const KeptPriceLine(1).hashCode);
    expect(const RefusalLine('a').hashCode, const RefusalLine('a').hashCode);
    expect(
      const TrimmedSchedulesLine(['a']),
      isNot(const TrimmedSchedulesLine(['a', 'b'])),
    );
    expect(
      const ServicesWithoutStaffLine(['a']).hashCode,
      const ServicesWithoutStaffLine(['a']).hashCode,
    );
    expect(const ReleasedLine(2).hashCode, const ReleasedLine(2).hashCode);
    expect(
      const BlockingAppointmentsLine(2).hashCode,
      const BlockingAppointmentsLine(2).hashCode,
    );
    expect(
      const KeptAppointmentsLine(2).hashCode,
      const KeptAppointmentsLine(2).hashCode,
    );
    expect(
      const TrimmedSchedulesLine(['x']).hashCode,
      const TrimmedSchedulesLine(['x']).hashCode,
    );
  });
}
