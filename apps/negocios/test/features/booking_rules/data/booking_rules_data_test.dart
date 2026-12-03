import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/booking_rules/data/mappers/booking_rules_mapper.dart';
import 'package:horelia_negocios/features/booking_rules/data/models/booking_rules_dto.dart';
import 'package:horelia_negocios/features/booking_rules/data/repositories/supabase_booking_rules_repository.dart';
import 'package:horelia_negocios/features/booking_rules/data/services/booking_rules_service.dart';
import 'package:horelia_negocios/features/booking_rules/data/services/demo_booking_rules_service.dart';
import 'package:horelia_negocios/features/booking_rules/domain/entities/booking_rules.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../booking_rules_fixtures.dart';

class _MockService extends Mock implements BookingRulesService;

void main() {
  group('BookingRulesMapper', () {
    test('reads the answer of the contract', () {
      final rules = BookingRulesMapper.rules(
        BookingRulesDto.fromJson(bookingRulesAnswer),
      );
      expect(rules.canEdit, isTrue);
      expect(rules.values.minAdvanceMinutes, 120);
      expect(rules.values.horizonDays, 60);
      expect(rules.values.noPreferenceEnabled, isTrue);
      expect(rules.defaults, defaultRules);
      expect(rules.limits[BookingRule.horizon], const RuleRange(1, 365));
      expect(rules.limits, hasLength(6));
    });

    test('an odd answer reads as the defaults, without limits', () {
      final rules = BookingRulesMapper.rules(
        BookingRulesDto.fromJson({
          'can_edit': 'yes',
          'rules': {'horizon_days': 'x', 'no_preference_enabled': 1},
          'limits': {
            'horizon_days': [1],
            'slot_step_minutes': ['a', 'b'],
          },
        }),
      );
      expect(rules.canEdit, isFalse);
      expect(rules.values, BookingRulesMapper.fallback);
      expect(rules.limits, isEmpty);
    });

    test('the missing values of the salon come from the defaults', () {
      final rules = BookingRulesMapper.rules(
        BookingRulesDto.fromJson({
          'rules': {'horizon_days': 90},
          'defaults': {'free_cancel_hours': 12},
        }),
      );
      expect(rules.values.horizonDays, 90);
      expect(rules.values.freeCancelHours, 12);
    });

    test('sends only the rules asked, by their keys', () {
      final values = defaultRules
          .withNumber(BookingRule.horizon, 90)
          .withNoPreference(enabled: false);
      expect(
        BookingRulesMapper.changes(values, [
          BookingRule.horizon,
          BookingRule.noPreference,
        ]),
        {'horizon_days': 90, 'no_preference_enabled': false},
      );
    });
  });

  group('SupabaseBookingRulesRepository', () {
    late _MockService service;
    late SupabaseBookingRulesRepository repository;

    setUp(() {
      service = _MockService();
      repository = SupabaseBookingRulesRepository(service);
    });

    test('loads the rules', () async {
      when(() => service.getBookingRules('e'))
          .thenAnswer((_) async => bookingRulesAnswer);
      final result = await repository.load('e');
      expect(result.valueOrNull?.values.minAdvanceMinutes, 120);
    });

    test('a salon not hers is not found', () async {
      when(() => service.getBookingRules('e')).thenThrow(
        const PostgrestException(message: 'not_found', code: 'P0002'),
      );
      expect(
        (await repository.load('e')).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });

    test('saves only what changed and reads the answer', () async {
      when(() => service.updateBookingRules('e', {'horizon_days': 90}))
          .thenAnswer(
            (_) async => {
              ...bookingRulesAnswer['rules']! as Map,
              'horizon_days': 90,
            },
          );
      final result = await repository.save(
        'e',
        defaultRules.withNumber(BookingRule.horizon, 90),
        [BookingRule.horizon],
      );
      expect(result.valueOrNull?.horizonDays, 90);
      expect(result.valueOrNull?.minAdvanceMinutes, 120);
    });

    test('a refusal keeps the rule it points at', () async {
      when(() => service.updateBookingRules(any(), any())).thenThrow(
        const PostgrestException(
          message: 'invalid_booking_rule',
          code: 'P0001',
          details: ' horizon_days ',
        ),
      );
      final failure = (await repository.save('e', defaultRules, [
        BookingRule.horizon,
      ])).failureOrNull;
      expect(failure, isA<ConflictFailure>());
      final conflict = failure! as ConflictFailure;
      expect(conflict.code, ConflictCodes.invalidBookingRule);
      expect(conflict.detail, 'horizon_days');
    });

    test('a refusal without detail stays as it came', () async {
      when(() => service.updateBookingRules(any(), any())).thenThrow(
        const PostgrestException(
          message: 'invalid_booking_rule',
          code: 'P0001',
        ),
      );
      final failure =
          (await repository.save('e', defaultRules, const [])).failureOrNull!
              as ConflictFailure;
      expect(failure.detail, isNull);
    });

    test('forbidden and offline are told apart', () async {
      when(() => service.getBookingRules('e')).thenThrow(
        const PostgrestException(message: 'forbidden', code: '42501'),
      );
      expect(
        (await repository.load('e')).failureOrNull,
        isA<PermissionFailure>(),
      );
    });
  });

  group('DemoBookingRulesService', () {
    test('Bela Flor edits; Dália only reads; another is not found', () async {
      final demo = DemoBookingRulesService();
      final repository = SupabaseBookingRulesRepository(demo);
      final bela = (await repository.load(DemoIds.belaFlor)).valueOrNull!;
      expect(bela.canEdit, isTrue);
      expect(bela.values.minAdvanceMinutes, 120);
      final dalia = (await repository.load(DemoIds.dalia)).valueOrNull!;
      expect(dalia.canEdit, isFalse);
      expect(
        (await repository.load('x')).failureOrNull,
        isA<NotFoundFailure>(),
      );
      expect(
        (await repository.save(DemoIds.dalia, dalia.values, [
          BookingRule.horizon,
        ])).failureOrNull,
        isA<PermissionFailure>(),
      );
    });

    test('Bela Flor saves inside the limits and refuses out of them', () async {
      final repository = SupabaseBookingRulesRepository(
        DemoBookingRulesService(),
      );
      final saved = await repository.save(
        DemoIds.belaFlor,
        defaultRules
            .withNumber(BookingRule.freeCancel, 48)
            .withNoPreference(enabled: false),
        [BookingRule.freeCancel, BookingRule.noPreference],
      );
      expect(saved.valueOrNull?.freeCancelHours, 48);
      expect(saved.valueOrNull?.noPreferenceEnabled, isFalse);
      expect(
        (await repository.load(DemoIds.belaFlor))
            .valueOrNull
            ?.values
            .freeCancelHours,
        48,
      );
      final refused = await repository.save(
        DemoIds.belaFlor,
        defaultRules.withNumber(BookingRule.horizon, 400),
        [BookingRule.horizon],
      );
      expect(
        (refused.failureOrNull! as ConflictFailure).detail,
        'horizon_days',
      );
    });
  });
}
