// The expected lines are kept whole, to read as PostHog shows them.
// ignore_for_file: lines_longer_than_80_chars
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/change_preview.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/salon_changes/domain/repositories/change_preview_repository.dart';
import 'package:horelia_negocios/features/salon_changes/ui/view_models/change_preview_view_model.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/domain/entities/service_draft.dart';
import 'package:horelia_negocios/features/services/domain/repositories/salon_services_repository.dart';
import 'package:horelia_negocios/features/services/domain/use_cases/save_service_with_staff.dart';
import 'package:horelia_negocios/features/services/ui/view_models/service_form_view_model.dart';
import 'package:horelia_negocios/features/services/ui/view_models/services_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/services/services_fixtures.dart';
import '../../helpers/recording_analytics.dart';

class _MockServices extends Mock implements SalonServicesRepository;

class _MockPreview extends Mock implements ChangePreviewRepository;

/// The only properties the events of spec 009 may carry
/// (contracts/app.md, section 6).
const Set<String> _allowedKeys = {
  'action',
  'status',
  'kind',
  'appointments_count',
  'blocking',
  'trimmed',
  'schedules',
  'rules',
  'failure',
};

/// Asserts no event carries a name, a price, a text or an id: only the
/// allowed keys, with flags, counts and short snake_case codes.
void expectNoPersonalData(RecordingAnalytics analytics) {
  for (final (name, properties) in analytics.events) {
    for (final MapEntry(:key, :value) in (properties ?? const {}).entries) {
      expect(_allowedKeys, contains(key), reason: '$name.$key');
      final ok = switch (value) {
        bool() || int() => true,
        String() => RegExp(r'^[a-z][a-z_]{0,40}$').hasMatch(value),
        List() => value.every(
          (item) => item is String && RegExp(r'^[a-z_]+$').hasMatch(item),
        ),
        _ => false,
      };
      expect(ok, isTrue, reason: '$name.$key = $value');
    }
  }
}

AffectedAppointment _appointment(String id) => AffectedAppointment(
  appointmentId: id,
  startsAt: DateTime.utc(2026, 12, 9, 12),
  endsAt: DateTime.utc(2026, 12, 9, 13),
  clientLabel: 'Fernanda Lima',
  staffDisplayName: 'Ana Paula',
  services: const ['Escova modelada'],
);

// Spec 009, T082 (ADR-0023, FR-049): the events of the catalog and of the
// preview, with the kind, the status and the numbers only.
void main() {
  late _MockServices services;
  late RecordingAnalytics analytics;

  setUpAll(() {
    registerFallbackValue(const ServiceDraft());
    registerFallbackValue(ServiceStatus.active);
    registerFallbackValue(const ServicePauseChange('s'));
  });

  setUp(() {
    analytics = RecordingAnalytics();
    services = _MockServices();
    final salonServices = salon();
    when(() => services.load('e'))
        .thenAnswer((_) async => Success(salonServices));
    when(() => services.loadService('e', 's1'))
        .thenAnswer((_) async => Success(salonServices));
    when(() => services.niches())
        .thenAnswer((_) async => const Success([hair, nails]));
    when(() => services.team('e'))
        .thenAnswer((_) async => const Success([ana, bia]));
    when(() => services.serviceTypes(any()))
        .thenAnswer((_) async => const Success([]));
    when(() => services.save(any(), any()))
        .thenAnswer((_) async => const Success('s1'));
    when(() => services.setStaff(any(), any()))
        .thenAnswer((_) async => const Success(null));
    when(() => services.setStatus(any(), any()))
        .thenAnswer((_) async => const Success(null));
    when(() => services.delete(any()))
        .thenAnswer((_) async => const Success(null));
    when(() => services.reorder(any(), any(), any()))
        .thenAnswer((_) async => const Success(null));
  });

  test('the list: pausing, reactivating and deleting say the status', () async {
    final viewModel = ServicesViewModel(
      services,
      establishmentId: 'e',
      analytics: analytics,
    );
    addTearDown(viewModel.close);
    await viewModel.load();
    await viewModel.pause('s1');
    await viewModel.reactivate('s1');
    await viewModel.delete('s2');
    // Moving is not a change of status.
    await viewModel.move('s2', 1);
    expect(analytics.described, [
      'catalog_service_status_changed {status: paused}',
      'catalog_service_status_changed {status: active}',
      'catalog_service_status_changed {status: deleted}',
    ]);
    expectNoPersonalData(analytics);
  });

  test('the form: saved (created or updated) and its status', () async {
    ServiceFormViewModel form(String? id) => ServiceFormViewModel(
      services,
      SaveServiceWithStaff(services),
      establishmentId: 'e',
      serviceId: id,
      analytics: analytics,
    );
    final edit = form('s1');
    addTearDown(edit.close);
    await edit.open();
    edit.setName('Escova da Fernanda');
    await edit.commit();
    final created = form(null);
    addTearDown(created.close);
    await created.open();
    created
      ..setName('Coloração Ana Paula')
      ..setPrice(const Money.fromCents(15000));
    await created.commit();
    final status = form('s1');
    addTearDown(status.close);
    await status.open();
    await status.pause();
    expect(analytics.described, [
      'catalog_service_saved {action: updated}',
      'catalog_service_saved {action: created}',
      'catalog_service_status_changed {status: paused}',
    ]);
    expectNoPersonalData(analytics);
  });

  test(
    'the preview: shown with the numbers, confirmed with the kind',
    () async {
      final preview = _MockPreview();
      when(() => preview.preview('e', any())).thenAnswer(
        (_) async => Success(
          ChangePreview(
            kind: ChangeKind.staffDeactivate,
            appointmentsCount: 16,
            appointments: [_appointment('a1'), _appointment('a2')],
          ),
        ),
      );
      final viewModel = ChangePreviewViewModel(
        preview,
        establishmentId: 'e',
        change: const StaffDeactivateChange('p'),
        commit: () async => const Success(null),
        analytics: analytics,
      );
      addTearDown(viewModel.close);
      await viewModel.open();
      await viewModel.confirm();
      expect(analytics.described, [
        'change_preview_shown {kind: staff_deactivate, appointments_count: 16, blocking: false}',
        'change_preview_confirmed {kind: staff_deactivate}',
      ]);
      expectNoPersonalData(analytics);
    },
  );

  test('a preview that will be refused is shown, never confirmed', () async {
    final preview = _MockPreview();
    when(() => preview.preview('e', any())).thenAnswer(
      (_) async => const Success(
        ChangePreview(
          kind: ChangeKind.closure,
          blocking: true,
          appointmentsCount: 2,
        ),
      ),
    );
    final viewModel = ChangePreviewViewModel(
      preview,
      establishmentId: 'e',
      change: const ServicePauseChange('s'),
      commit: () async => const Success(null),
      analytics: analytics,
    );
    addTearDown(viewModel.close);
    await viewModel.open();
    await viewModel.confirm();
    expect(analytics.described, [
      'change_preview_shown {kind: service_pause, appointments_count: 2, blocking: true}',
    ]);
  });

  test('the check catches a name, a price or an id', () {
    final leaking = RecordingAnalytics()
      ..events.add(('catalog_service_saved', {'name': 'Escova'}));
    expect(() => expectNoPersonalData(leaking), throwsA(isA<TestFailure>()));
    final price = RecordingAnalytics()
      ..events.add(('catalog_service_saved', {'status': r'R$ 90,00'}));
    expect(() => expectNoPersonalData(price), throwsA(isA<TestFailure>()));
    final id = RecordingAnalytics()
      ..events.add((
        'change_preview_confirmed',
        {'kind': '7b1e0c62-4f0a-4c39-9a51-000000000001'},
      ));
    expect(() => expectNoPersonalData(id), throwsA(isA<TestFailure>()));
  });
}
