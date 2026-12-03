import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/salon_changes/data/repositories/supabase_change_preview_repository.dart';
import 'package:horelia_negocios/features/salon_changes/data/services/change_preview_service.dart';
import 'package:horelia_negocios/features/salon_changes/data/services/demo_change_preview_service.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'change_preview_mapper_test.dart';

class _MockService extends Mock implements ChangePreviewService;

void main() {
  late _MockService service;
  late SupabaseChangePreviewRepository repository;

  setUp(() {
    service = _MockService();
    repository = SupabaseChangePreviewRepository(service);
  });

  test('sends the change and reads the answer', () async {
    when(
      () => service.previewSalonChange('e', {
        'kind': 'staff_deactivate',
        'staff_member_id': 'p',
      }),
    ).thenAnswer((_) async => staffDeactivateAnswer);
    final result = await repository.preview(
      'e',
      const StaffDeactivateChange('p'),
    );
    expect(result.valueOrNull?.appointmentsCount, 4);
  });

  test('refusals come typed', () async {
    when(() => service.previewSalonChange(any(), any())).thenThrow(
      const PostgrestException(message: 'invalid_change', code: 'P0001'),
    );
    expect(
      (await repository.preview(
        'e',
        const ServicePauseChange('s'),
      )).failureOrNull,
      const ConflictFailure(code: ConflictCodes.invalidChange),
    );
    when(
      () => service.previewSalonChange(any(), any()),
    ).thenThrow(const PostgrestException(message: 'not_found', code: 'P0002'));
    expect(
      (await repository.preview(
        'e',
        const ServicePauseChange('s'),
      )).failureOrNull,
      isA<NotFoundFailure>(),
    );
  });

  test(
    'the demonstration has four appointments on "Escova modelada"',
    () async {
      final demo = SupabaseChangePreviewRepository(
        DemoChangePreviewService(clock: FixedClock(DateTime.utc(2026, 12, 3))),
      );
      final pause = await demo.preview(
        DemoIds.belaFlor,
        const ServicePauseChange(DemoIds.escova),
      );
      expect(pause.valueOrNull?.appointments, hasLength(4));
      final update = await demo.preview(
        DemoIds.belaFlor,
        const ServiceUpdateChange(
          serviceId: DemoIds.escova,
          price: Money.fromCents(9000),
        ),
      );
      expect(update.valueOrNull?.appointmentsCount, 4);
      expect(update.valueOrNull?.appointments, isEmpty);
      final other = await demo.preview(
        DemoIds.belaFlor,
        const ServicePauseChange(DemoIds.corte),
      );
      expect(other.valueOrNull?.reachesNothing, isTrue);
    },
  );
}
