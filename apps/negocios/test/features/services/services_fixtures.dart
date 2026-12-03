import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';

/// The answer of contracts/rpc.md for `get_salon_services`.
const Map<String, Object?> salonServicesAnswer = {
  'establishment': {
    'id': 'e',
    'status': 'approved',
    'timezone': 'America/Sao_Paulo',
  },
  'can_edit': true,
  'categories': [
    {
      'niche': {'id': 'n1', 'name': 'Cabelo', 'slug': 'cabelo'},
      'services': [
        {
          'id': 's1',
          'name': 'Escova modelada',
          'service_type': {'id': 't1', 'name': 'Escova'},
          'status': 'active',
          'taken_down': null,
          'price_mode': 'fixed',
          'price_cents': 7000,
          'price_from_cents': 7000,
          'duration_minutes': 50,
          'photo': {'path': 'p', 'small_path': 'p_s'},
          'staff': [
            {'id': 'st1', 'display_name': 'Ana', 'active': true},
          ],
          'warnings': ['no_schedule'],
        },
        {
          'id': 's2',
          'name': 'Progressiva',
          'status': 'paused',
          'taken_down': {
            'at': '2026-11-30T15:00:00Z',
            'reason': 'motivo longo',
          },
          'price_mode': 'on_evaluation',
          'price_cents': null,
          'duration_minutes': 180,
          'staff': <Object>[],
          'warnings': ['no_staff'],
        },
        {
          'id': 's3',
          'name': 'Coloração',
          'price_mode': 'from',
          'price_from_cents': 18000,
          'duration_minutes': 120,
          'description': 'Cor',
          'preparation_note': 'Cabelo seco',
          'options_title': 'Comprimento',
          'buffer_after_minutes': 10,
          'maintenance_cycle_days': 45,
          'variants': [
            {
              'id': 'v1',
              'name': 'Curto',
              'duration_minutes': 120,
              'price_cents': 18000,
            },
            {'id': 'v2'},
          ],
          'addons': [
            {
              'id': 'a1',
              'name': 'Tonalizante',
              'duration_minutes': 20,
              'price_cents': 4000,
            },
          ],
        },
        {'name': 'sem id'},
        {'id': 'gone', 'name': 'Excluído', 'status': 'deleted'},
      ],
    },
    {
      'niche': {'name': 'sem id'},
      'services': <Object>[],
    },
  ],
};

const ServiceStaff ana = ServiceStaff(id: 'st1', displayName: 'Ana');
const ServiceStaff bia = ServiceStaff(id: 'st2', displayName: 'Bianca');

const Niche hair = Niche(id: 'n1', name: 'Cabelo', code: 'cabelo');
const Niche nails = Niche(id: 'n2', name: 'Unhas', code: 'unhas');

SalonService service(
  String id, {
  String name = 'Serviço',
  String nicheId = 'n1',
  int? price = 7000,
  int duration = 50,
  List<ServiceStaff> staff = const [ana],
  ServiceStatus status = ServiceStatus.active,
  TakenDown? takenDown,
  List<ServiceItem> variants = const [],
  List<ServiceItem> addons = const [],
}) => SalonService(
  id: id,
  name: name,
  nicheId: nicheId,
  serviceType: const ServiceType(id: 't1', name: 'Escova'),
  price: price == null ? null : Money.fromCents(price),
  duration: Duration(minutes: duration),
  staff: staff,
  status: status,
  takenDown: takenDown,
  variants: variants,
  addons: addons,
);

SalonServices salon({bool canEdit = true, List<ServiceCategory>? categories}) =>
    SalonServices(
      zone: EstablishmentTimeZone.saoPaulo,
      canEdit: canEdit,
      categories:
          categories ??
          [
            ServiceCategory(
              niche: hair,
              services: [
                service('s1', name: 'Escova'),
                service('s2', name: 'Corte'),
                service('s3', name: 'Coloração'),
              ],
            ),
            ServiceCategory(
              niche: nails,
              services: [service('s4', name: 'Manicure', nicheId: 'n2')],
            ),
          ],
    );
