import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/salon_changes/data/services/change_preview_service.dart';

/// The preview of the demonstration, answered as `preview_salon_change`:
/// "Escova modelada" has four appointments booked; anything else reaches
/// nothing.
class DemoChangePreviewService implements ChangePreviewService {
  DemoChangePreviewService({this._clock = const SystemClock()});

  final Clock _clock;

  static const List<(String, String, int)> _booked = [
    ('Fernanda Lima', 'Ana Paula', 4),
    ('Maria Souza', 'Carla', 6),
    ('Camila Rocha', 'Ana Paula', 7),
    ('Luana Martins', 'Ana Paula', 8),
  ];

  @override
  Future<Object?> previewSalonChange(
    String establishmentId,
    Map<String, Object> change,
  ) async {
    final kind = change['kind'];
    final booked = change['service_id'] == DemoIds.escova;
    final today = _clock.nowUtc();
    final start = DateTime.utc(today.year, today.month, today.day, 12);
    return {
      'kind': kind,
      'blocking': false,
      'refusal': null,
      'appointments_count': booked ? _booked.length : 0,
      if (kind != 'service_update')
        'appointments': [
          if (booked)
            for (final (index, (client, staff, days)) in _booked.indexed)
              {
                'appointment_id':
                    'a0000000-0000-4000-8000-00000000090${index + 1}',
                'starts_at': start.add(Duration(days: days)).toIso8601String(),
                'ends_at': start
                    .add(Duration(days: days, minutes: 50))
                    .toIso8601String(),
                'client_label': client,
                'staff_display_name': staff,
                'services': ['Escova modelada'],
              },
        ],
    };
  }
}
