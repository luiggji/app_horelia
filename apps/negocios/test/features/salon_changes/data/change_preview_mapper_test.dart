import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/salon_changes/data/mappers/change_preview_mapper.dart';
import 'package:horelia_negocios/features/salon_changes/data/models/change_preview_dto.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/hour_range.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';

/// The answer of contracts/rpc.md, "A prévia", for `staff_deactivate`.
const Map<String, Object?> staffDeactivateAnswer = {
  'kind': 'staff_deactivate',
  'blocking': false,
  'refusal': null,
  'appointments_count': 4,
  'appointments': [
    {
      'appointment_id': 'ap1',
      'starts_at': '2026-12-09T12:00:00Z',
      'ends_at': '2026-12-09T13:00:00Z',
      'client_label': 'Juliana Martins',
      'staff_member_id': 'st1',
      'staff_display_name': 'Paula',
      'services': ['Manicure em gel'],
    },
    // A row without its times is left out.
    {'appointment_id': 'ap2', 'client_label': 'x'},
  ],
  'released': {
    'time_off': 1,
    'blocks': 2,
    'items': [
      {
        'kind': 'vacation',
        'starts_at': '2026-12-20T03:00:00Z',
        'ends_at': '2026-12-27T03:00:00Z',
      },
      {'kind': 'block'},
    ],
  },
  'schedules': [
    {
      'staff_member_id': 'st2',
      'display_name': 'Ana',
      'before': [
        {'weekday': 6, 'starts_at': '08:00', 'ends_at': '18:00'},
      ],
      'after': [
        {'weekday': 6, 'starts_at': '08:00', 'ends_at': '14:00'},
        // Sunday is 7 (ISO); 0 and 9 are no day.
        {'weekday': 7, 'starts_at': '09:00', 'ends_at': '13:00'},
        // Until midnight.
        {'weekday': 7, 'starts_at': '20:00', 'ends_at': '24:00'},
        {'weekday': 0, 'starts_at': '09:00', 'ends_at': '13:00'},
        {'weekday': 9, 'starts_at': '08:00', 'ends_at': '14:00'},
        {'weekday': 1, 'starts_at': '14:00', 'ends_at': '08:00'},
      ],
    },
    {'display_name': 'sem id'},
  ],
  'services_without_staff': [
    {'id': 'sv1', 'name': 'Escova modelada'},
    {'id': 'sv2'},
  ],
};

WallClockTime _t(String value) => WallClockTime.parse(value).valueOrNull!;

HourRange _r(int weekday, String start, String end) => HourRange(
  weekday: weekday,
  range: WallClockRange.of(_t(start), _t(end)).valueOrNull!,
);

void main() {
  group('ChangePreviewMapper.preview', () {
    test('reads the answer of the contract', () {
      final preview = ChangePreviewMapper.preview(
        ChangePreviewDto.fromJson(staffDeactivateAnswer),
        ChangeKind.staffDeactivate,
      );
      expect(preview.kind, ChangeKind.staffDeactivate);
      expect(preview.appointmentsCount, 4);
      expect(preview.appointments, hasLength(1));
      final first = preview.appointments.single;
      expect(first.clientLabel, 'Juliana Martins');
      expect(first.staffDisplayName, 'Paula');
      expect(first.staffMemberId, 'st1');
      expect(first.services, ['Manicure em gel']);
      expect(first.startsAt, DateTime.utc(2026, 12, 9, 12));
      expect(preview.released.total, 3);
      expect(preview.released.items, hasLength(1));
      expect(preview.schedules, hasLength(1));
      expect(preview.schedules.single.before, [_r(6, '08:00', '18:00')]);
      expect(preview.schedules.single.after, [
        _r(6, '08:00', '14:00'),
        _r(7, '09:00', '13:00'),
        HourRange(
          weekday: 7,
          range: WallClockRange.of(
            _t('20:00'),
            WallClockTime.endOfDay,
          ).valueOrNull!,
        ),
      ]);
      expect(preview.servicesWithoutStaff.single.name, 'Escova modelada');
      expect(preview.notListed, 3);
    });

    test('an odd answer reads as nothing, with the asked kind', () {
      final preview = ChangePreviewMapper.preview(
        ChangePreviewDto.fromJson('odd'),
        ChangeKind.closure,
      );
      expect(preview.kind, ChangeKind.closure);
      expect(preview.reachesNothing, isTrue);
    });

    test('a count smaller than the list is the list', () {
      final preview = ChangePreviewMapper.preview(
        ChangePreviewDto.fromJson({
          'kind': 'closure',
          'blocking': true,
          'appointments_count': 0,
          'appointments': staffDeactivateAnswer['appointments'],
        }),
        ChangeKind.closure,
      );
      expect(preview.appointmentsCount, 1);
      expect(preview.refused, isTrue);
    });
  });

  group('ChangePreviewMapper.change', () {
    test('service_update sends only what changes', () {
      expect(
        ChangePreviewMapper.change(
          const ServiceUpdateChange(
            serviceId: 's',
            price: Money.fromCents(8000),
            variants: [
              ServiceItemChange(id: 'v', duration: Duration(minutes: 40)),
            ],
            addons: [ServiceItemChange(id: 'a', price: Money.fromCents(500))],
          ),
        ),
        {
          'kind': 'service_update',
          'service_id': 's',
          'price_cents': 8000,
          'variants': [
            {'id': 'v', 'duration_minutes': 40},
          ],
          'addons': [
            {'id': 'a', 'price_cents': 500},
          ],
        },
      );
      expect(
        ChangePreviewMapper.change(
          const ServiceUpdateChange(
            serviceId: 's',
            duration: Duration(hours: 1),
          ),
        ),
        {'kind': 'service_update', 'service_id': 's', 'duration_minutes': 60},
      );
    });

    test('each kind with its fields', () {
      final week = [_r(6, '08:00', '14:00')];
      final cases = <ScheduleChange, Map<String, Object>>{
        const ServicePauseChange('s'): {
          'kind': 'service_pause',
          'service_id': 's',
        },
        const ServiceDeleteChange('s'): {
          'kind': 'service_delete',
          'service_id': 's',
        },
        const StaffDeactivateChange('p'): {
          'kind': 'staff_deactivate',
          'staff_member_id': 'p',
        },
        const StaffServicesChange(staffMemberId: 'p', serviceIds: ['s']): {
          'kind': 'staff_services',
          'staff_member_id': 'p',
          'service_ids': ['s'],
        },
        WorkScheduleChange(staffMemberId: 'p', week: week): {
          'kind': 'work_schedule',
          'staff_member_id': 'p',
          'week': [
            {'weekday': 6, 'starts_at': '08:00', 'ends_at': '14:00'},
          ],
        },
        BusinessHoursChange(week): {
          'kind': 'business_hours',
          'week': [
            {'weekday': 6, 'starts_at': '08:00', 'ends_at': '14:00'},
          ],
        },
        const ClosureChange(
          startsOn: SalonDate(2026, 12, 24),
          endsOn: SalonDate(2027, 1, 2),
        ): {
          'kind': 'closure',
          'starts_on': '2026-12-24',
          'ends_on': '2027-01-02',
        },
        const HolidayCloseChange('h'): {
          'kind': 'holiday_close',
          'holiday_id': 'h',
        },
        TimeOffChange(
          staffMemberId: 'p',
          startsAt: DateTime.utc(2026, 12, 20, 3),
          endsAt: DateTime.utc(2026, 12, 27, 3),
        ): {
          'kind': 'time_off',
          'staff_member_id': 'p',
          'starts_at': '2026-12-20T03:00:00.000Z',
          'ends_at': '2026-12-27T03:00:00.000Z',
        },
      };
      for (final MapEntry(key: change, value: json) in cases.entries) {
        expect(ChangePreviewMapper.change(change), json, reason: '$change');
      }
    });

    test('every kind has its wire name', () {
      final codes = ChangeKind.values.map(ChangePreviewMapper.kindCode);
      expect(codes.toSet(), hasLength(ChangeKind.values.length));
    });
  });

  test('hour ranges compare by value', () {
    expect(_r(1, '08:00', '09:00'), _r(1, '08:00', '09:00'));
    expect(_r(1, '08:00', '09:00').hashCode, _r(1, '08:00', '09:00').hashCode);
    expect(
      const ServiceItemChange(id: 'a', price: Money.fromCents(1)),
      const ServiceItemChange(id: 'a', price: Money.fromCents(1)),
    );
    expect(
      const ServiceItemChange(id: 'a').hashCode,
      const ServiceItemChange(id: 'a').hashCode,
    );
  });
}
