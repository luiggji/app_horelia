import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/hour_range.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_week.dart';

/// The answer of `get_salon_team` as the database writes it (the shape of
/// `supabase/tests/fixtures/rpc/get_salon_team.json` of the database
/// branch): the owner sees the whole team.
const Map<String, Object?> salonTeamAnswer = {
  'plan': {
    'code': 'flor',
    'name': 'Flor',
    'next': {'code': 'buque', 'name': 'Buquê', 'max_active_staff': 5},
    'active_staff': 3,
    'max_active_staff': 3,
  },
  'staff': [
    {
      'id': 'f103',
      'bio': 'Atendo no Lírio e no Hortênsia.',
      'is_me': false,
      'photo': {'path': 'p.jpg', 'small_path': 'p.sm.jpg'},
      'access': 'linked',
      'active': true,
      'position': 3,
      'role_long': 'Manicure e nail designer',
      'role_short': 'Manicure',
      'service_ids': ['s104', 's105'],
      'display_name': 'Paula',
      'data_erased_at': null,
      'portfolio_count': 0,
      'can_edit_profile': true,
    },
    {
      'id': 'f101',
      'bio': 'Dona do Studio Lírio.',
      'is_me': true,
      'photo': null,
      'access': 'linked',
      'active': true,
      'position': 1,
      'role_long': 'Cabeleireira e colorista',
      'role_short': 'Cabeleireira',
      'service_ids': ['s101'],
      'display_name': 'Lívia',
      'data_erased_at': null,
      'portfolio_count': 0,
      'can_edit_profile': true,
    },
    {
      'id': 'f102',
      'bio': null,
      'is_me': false,
      'photo': null,
      'access': 'none',
      'active': false,
      'position': 2,
      'role_long': null,
      'role_short': 'Cabeleireira',
      'service_ids': ['s101', 's102'],
      'display_name': 'Ana',
      'data_erased_at': '2026-01-12T15:00:00+00:00',
      'portfolio_count': 0,
      'can_edit_profile': true,
    },
    // Without a name: left out.
    {'id': 'broken'},
  ],
  'can_edit': true,
  'can_manage_time_off': true,
};

/// `get_salon_team` with `p_staff_member_id`: one object, with the
/// portfolio.
const Map<String, Object?> salonTeamMemberAnswer = {
  'plan': {
    'code': 'flor',
    'name': 'Flor',
    'next': {'code': 'buque', 'name': 'Buquê', 'max_active_staff': 5},
    'active_staff': 3,
    'max_active_staff': 3,
  },
  'staff': {
    'id': 'f103',
    'bio': 'Atendo no Lírio e no Hortênsia.',
    'is_me': false,
    'photo': null,
    'access': 'no_access',
    'active': true,
    'position': 3,
    'portfolio': <Object>[],
    'role_long': 'Manicure e nail designer',
    'role_short': 'Manicure',
    'service_ids': ['s104', 's105'],
    'display_name': 'Paula',
    'data_erased_at': null,
    'portfolio_count': 0,
    'can_edit_profile': true,
  },
  'can_edit': true,
  'can_manage_time_off': true,
};

/// A part of `get_salon_schedule`: the salon's hours and two schedules.
const Map<String, Object?> salonScheduleAnswer = {
  'timezone': 'America/Manaus',
  'can_edit': true,
  'business_hours': [
    {'weekday': 1, 'starts_at': '09:00', 'ends_at': '12:00'},
    {'weekday': 1, 'starts_at': '13:00', 'ends_at': '19:00'},
    {'weekday': 6, 'starts_at': '08:00', 'ends_at': '14:00'},
    // Inverted: left out.
    {'weekday': 2, 'starts_at': '18:00', 'ends_at': '08:00'},
  ],
  'work_schedules': [
    {
      'staff_member_id': 'other',
      'display_name': 'Ana',
      'active': true,
      'ranges': [
        {'weekday': 1, 'starts_at': '09:00', 'ends_at': '12:00'},
      ],
    },
    {
      'staff_member_id': 'f103',
      'display_name': 'Paula',
      'active': true,
      'ranges': [
        {'weekday': 6, 'starts_at': '08:00', 'ends_at': '12:00'},
      ],
    },
  ],
};

HourRange hours(int weekday, String start, String end) => HourRange(
  weekday: weekday,
  range: WallClockRange.of(
    WallClockTime.parse(start).valueOrNull!,
    WallClockTime.parse(end).valueOrNull!,
  ).valueOrNull!,
);

const PlanUsage florFull = PlanUsage(
  code: 'flor',
  name: 'Flor',
  activeStaff: 3,
  maxActiveStaff: 3,
  next: NextPlan(code: 'buque', name: 'Buquê', maxActiveStaff: 5),
);

const PlanUsage florRoom = PlanUsage(
  code: 'flor',
  name: 'Flor',
  activeStaff: 2,
  maxActiveStaff: 3,
  next: NextPlan(code: 'buque', name: 'Buquê', maxActiveStaff: 5),
);

const StaffMember ana = StaffMember(
  id: 'st1',
  displayName: 'Ana Paula',
  roleShort: 'Cabeleireira',
  roleLong: 'Coloração e mechas',
  bio: 'Há 12 anos cuidando de cabelos.',
  position: 1,
  serviceIds: ['s1', 's2'],
  portfolioCount: 14,
  canEditProfile: true,
);

const StaffMember bia = StaffMember(
  id: 'st2',
  displayName: 'Bianca',
  roleShort: 'Manicure',
  position: 2,
  access: StaffAccess.linked,
  serviceIds: ['s3'],
  canEditProfile: true,
);

const StaffMember ju = StaffMember(
  id: 'st3',
  displayName: 'Juliana',
  roleShort: 'Lash designer',
  active: false,
  position: 3,
  portfolioCount: 4,
  canEditProfile: true,
);

/// The team the owner sees.
SalonTeam team({
  bool canEdit = true,
  PlanUsage? plan = florRoom,
  List<StaffMember> staff = const [ana, bia, ju],
}) => SalonTeam(
  canEdit: canEdit,
  canManageTimeOff: true,
  plan: plan,
  staff: staff,
);

StaffWeek week({List<HourRange>? schedule, bool canEdit = true}) => StaffWeek(
  zone: EstablishmentTimeZone.saoPaulo,
  canEdit: canEdit,
  businessHours: [hours(2, '09:00', '19:00'), hours(6, '08:00', '14:00')],
  workSchedule: schedule ?? [hours(2, '09:00', '19:00')],
);

/// The salon's services for the tab "Serviços".
SalonServices staffServices() => SalonServices(
  zone: EstablishmentTimeZone.saoPaulo,
  canEdit: true,
  categories: const [
    ServiceCategory(
      niche: Niche(id: 'n1', name: 'Cabelo'),
      services: [
        SalonService(
          id: 's1',
          name: 'Escova modelada',
          nicheId: 'n1',
          price: Money.fromCents(7000),
          duration: Duration(minutes: 50),
        ),
        SalonService(
          id: 's2',
          name: 'Hidratação',
          nicheId: 'n1',
          status: ServiceStatus.paused,
        ),
        SalonService(
          id: 's3',
          name: 'Coloração',
          nicheId: 'n1',
          priceMode: PriceMode.onEvaluation,
          duration: Duration(minutes: 120),
        ),
      ],
    ),
  ],
);
