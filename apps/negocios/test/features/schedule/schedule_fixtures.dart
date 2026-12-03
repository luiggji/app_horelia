import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/hour_range.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/salon_schedule.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/time_off.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';

/// The shape of `get_salon_schedule` as the database writes it
/// (`supabase/tests/fixtures/rpc/get_salon_schedule.json` of the branch of
/// the database, cut short), with odd rows the mapper leaves out.
const Map<String, Object?> salonScheduleAnswer = {
  'can_edit': true,
  'closures': [
    {
      'id': 'c1',
      'starts_on': '2026-12-24',
      'ends_on': '2027-01-02',
      'note': 'Recesso',
    },
    {'id': 'c2', 'starts_on': '2027-06-13', 'ends_on': '2027-06-13'},
    {'id': 'odd', 'starts_on': '24/12'},
  ],
  'holidays': [
    {'id': 'h1', 'date': '2026-12-25', 'name': 'Natal', 'opens': false},
    {'id': 'h2', 'date': '2027-04-21', 'name': 'Tiradentes', 'opens': true},
    {'id': 'odd', 'date': '2027-13-01', 'name': 'Nenhum'},
  ],
  'time_off': [
    {
      'id': '11e1a7de-b512-4c55-88de-5a865e3b5183',
      'kind': 'day_off',
      'reason': 'Consulta médica',
      'all_day': true,
      'ends_at': '2026-12-14T03:00:00+00:00',
      'started': false,
      'starts_at': '2026-12-13T03:00:00+00:00',
      'staff_member_id': 'paula',
    },
    {
      'id': 't2',
      'kind': 'vacation',
      'reason': '  ',
      'all_day': true,
      'ends_at': '2026-12-06T03:00:00+00:00',
      'started': true,
      'starts_at': '2026-12-01T03:00:00+00:00',
      'staff_member_id': 'ana',
    },
    {'id': 'odd', 'kind': 'sabbatical', 'staff_member_id': 'ana'},
  ],
  'timezone': 'America/Sao_Paulo',
  'business_hours': [
    {'ends_at': '12:00', 'weekday': 1, 'starts_at': '09:00'},
    {'ends_at': '19:00', 'weekday': 1, 'starts_at': '13:00'},
    {'ends_at': '18:00:00', 'weekday': 6, 'starts_at': '08:00:00'},
    {'ends_at': '08:00', 'weekday': 2, 'starts_at': '18:00'},
    {'ends_at': '12:00', 'weekday': 0, 'starts_at': '09:00'},
  ],
  'work_schedules': [
    {
      'active': true,
      'ranges': [
        {'ends_at': '18:00', 'weekday': 6, 'starts_at': '08:00'},
      ],
      'display_name': 'Ana',
      'staff_member_id': 'ana',
    },
    {
      'active': false,
      'ranges': <Object>[],
      'display_name': 'Paula',
      'staff_member_id': 'paula',
    },
    {'display_name': 'sem id'},
  ],
  'can_manage_time_off': true,
};

WallClockTime wall(String value) => WallClockTime.parse(value).valueOrNull!;

HourRange hourRange(int weekday, String start, String end) => HourRange(
  weekday: weekday,
  range: WallClockRange.of(wall(start), wall(end)).valueOrNull!,
);

/// The salon of the boards: closed on Sunday and Monday, Wednesday in two
/// ranges, Saturday from 08:00 to 18:00.
final WeekHours boardHours = WeekHours([
  for (final day in [2, 4, 5]) hourRange(day, '09:00', '19:00'),
  hourRange(3, '09:00', '12:00'),
  hourRange(3, '13:00', '20:00'),
  hourRange(6, '08:00', '18:00'),
]);

/// A schedule for tests, in [zone], with Ana active and Juliana not.
SalonSchedule boardSchedule({
  EstablishmentTimeZone? zone,
  bool canEdit = true,
  bool canManageTimeOff = true,
  List<TimeOff> timeOff = const [],
}) => SalonSchedule(
  zone: zone ?? EstablishmentTimeZone.saoPaulo,
  canEdit: canEdit,
  canManageTimeOff: canManageTimeOff,
  businessHours: boardHours,
  staff: [
    StaffSchedule(staffMemberId: 'ana', displayName: 'Ana', week: boardHours),
    StaffSchedule(
      staffMemberId: 'ju',
      displayName: 'Juliana',
      week: WeekHours.closed,
      active: false,
    ),
  ],
  closures: const [
    Closure(
      id: 'c1',
      startsOn: SalonDate(2026, 12, 24),
      endsOn: SalonDate(2027, 1, 2),
      note: 'Recesso',
    ),
  ],
  holidays: const [
    HolidayOpening(
      id: 'h1',
      date: SalonDate(2026, 12, 25),
      name: 'Natal',
      opens: false,
    ),
    HolidayOpening(
      id: 'h2',
      date: SalonDate(2027, 4, 21),
      name: 'Tiradentes',
      opens: true,
    ),
  ],
  timeOff: timeOff,
);
