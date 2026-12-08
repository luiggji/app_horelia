import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/data/mappers/establishments_mapper.dart';
import 'package:horelia_negocios/features/access/data/repositories/establishments_repository_impl.dart';
import 'package:horelia_negocios/features/access/data/services/demo_establishments_service.dart';
import 'package:horelia_negocios/features/access/data/services/establishments_service.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:mocktail/mocktail.dart';

class _MockService extends Mock implements EstablishmentsService;

void main() {
  group('EstablishmentsMapper', () {
    test('reads the salons and the invitations of the contract', () {
      final data = EstablishmentsMapper.fromJson({
        'establishments': [
          {
            'id': 'a',
            'name': 'Studio Bela Flor',
            'status': 'approved',
            'role': 'owner',
            'staff_member_id': null,
          },
          {
            'id': 'b',
            'name': 'Salão Primavera',
            'status': 'closed',
            'role': 'professional',
            'staff_member_id': 's',
          },
          {'id': 'c', 'name': 'Sem papel', 'role': 'boss'},
        ],
        'invitations': [
          {
            'id': 'i',
            'establishment_name': 'Ateliê Íris',
            'role': 'manager',
            'expires_at': '2026-12-01T12:00:00Z',
          },
          {'id': 'broken'},
        ],
      });
      expect(data.establishments, hasLength(2));
      expect(data.establishments.last.status.readOnly, isTrue);
      expect(data.establishments.last.staffMemberId, 's');
      expect(data.invitations.single.role, MembershipRole.manager);
      expect(data.invitations.single.expiresAt.isUtc, isTrue);
      expect(data.byId('a')?.name, 'Studio Bela Flor');
      expect(data.byId('z'), isNull);
      expect(data.isEmpty, isFalse);
    });

    test('an empty or odd answer is no salon', () {
      expect(EstablishmentsMapper.fromJson(null).isEmpty, isTrue);
      expect(EstablishmentsMapper.fromJson('x').isEmpty, isTrue);
    });

    test('an unknown status counts as suspended', () {
      expect(
        EstablishmentsMapper.statusOf('frozen'),
        EstablishmentStatus.suspended,
      );
      expect(EstablishmentsMapper.statusOf('draft'), EstablishmentStatus.draft);
      expect(
        EstablishmentsMapper.statusOf('pending_review'),
        EstablishmentStatus.pendingReview,
      );
    });
  });

  group('EstablishmentsRepositoryImpl', () {
    test('accepts an invitation and returns the salon', () async {
      final service = _MockService();
      when(() => service.acceptInvitation('i'))
          .thenAnswer((_) async => 'salon-id');
      final repository = EstablishmentsRepositoryImpl(service);
      expect((await repository.acceptInvitation('i')).valueOrNull, 'salon-id');
    });

    test('an odd answer to accepting is a failure', () async {
      final service = _MockService();
      when(() => service.acceptInvitation('i')).thenAnswer((_) async => 3);
      final result = await EstablishmentsRepositoryImpl(service)
          .acceptInvitation('i');
      expect(result, isA<Failure<String>>());
    });
  });

  group('the demonstration', () {
    test('lists three salons and the invitation, then accepts it', () async {
      final repository = EstablishmentsRepositoryImpl(
        DemoEstablishmentsService(
          clock: FixedClock(DateTime.utc(2026, 11, 27)),
        ),
      );
      final before = (await repository.list()).valueOrNull!;
      expect(before.establishments, hasLength(3));
      expect(before.invitations.single.id, DemoIds.irisInvitation);
      final accepted = await repository.acceptInvitation(
        DemoIds.irisInvitation,
      );
      // The membership, never the salon (spec 001).
      expect(accepted.valueOrNull, isNot(DemoIds.irisInvitation));
      expect(accepted.valueOrNull, isNotNull);
      final after = (await repository.list()).valueOrNull!;
      expect(after.establishments, hasLength(4));
      expect(after.invitations, isEmpty);
      final missing = await repository.acceptInvitation('other');
      expect((missing as Failure).failure, isA<NotFoundFailure>());
    });
  });
}
