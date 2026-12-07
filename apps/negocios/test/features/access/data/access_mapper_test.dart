import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/data/mappers/access_mapper.dart';
import 'package:horelia_negocios/features/access/data/mappers/establishments_mapper.dart';
import 'package:horelia_negocios/features/access/data/repositories/establishments_repository_impl.dart';
import 'package:horelia_negocios/features/access/data/repositories/invitations_repository_impl.dart';
import 'package:horelia_negocios/features/access/data/services/demo_establishments_service.dart';
import 'package:horelia_negocios/features/access/data/services/demo_invitations_service.dart';
import 'package:horelia_negocios/features/access/domain/entities/invitation.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/entities/salon_access.dart';

// Spec 010, T065: the answers of get_my_access, the invitations and the
// salon computer, in the shape of contracts/rpc.md.
void main() {
  group('AccessMapper.accessFromJson', () {
    test('reads every field of get_my_access', () {
      final access = AccessMapper.accessFromJson({
        'role': 'manager',
        'active': true,
        'staff_member_id': 's1',
        'second_step': 'verify',
        'session': 'ended',
        'client': 'outdated',
        'min_build': 12,
        'terms': 'accept',
        'terms_version': '2026-12-01',
        'privacy_version': '2026-11-20',
        'change_summary': ['O teste começa na aprovação.', '', 3],
        'establishment_status': 'suspended',
        'suspension_reason': 'documento em conferência',
      });
      expect(
        access,
        const SalonAccess(
          role: MembershipRole.manager,
          staffMemberId: 's1',
          secondStep: SecondStepNeed.verify,
          sessionEnded: true,
          clientOutdated: true,
          minBuild: 12,
          terms: TermsNeed.accept,
          termsVersion: '2026-12-01',
          privacyVersion: '2026-11-20',
          changeSummary: ['O teste começa na aprovação.'],
          establishmentStatus: EstablishmentStatus.suspended,
          suspensionReason: 'documento em conferência',
        ),
      );
      expect(access.hashCode, isNot(0));
      expect(access.isOwner, isFalse);
    });

    test('takes the defaults for what is missing', () {
      final access = AccessMapper.accessFromJson({
        'role': 'owner',
        'establishment_status': 'draft',
        'change_summary': 'Uma linha só',
      });
      expect(access.secondStep, SecondStepNeed.ok);
      expect(access.sessionEnded, isFalse);
      expect(access.clientOutdated, isFalse);
      expect(access.terms, TermsNeed.ok);
      expect(access.changeSummary, ['Uma linha só']);
      expect(access.isOwner, isTrue);
      expect(access.establishmentStatus, EstablishmentStatus.draft);
      expect(access == AccessMapper.accessFromJson({'role': 'owner'}), isFalse);
    });

    test('refuses an unknown role', () {
      expect(
        () => AccessMapper.accessFromJson({'role': 'admin'}),
        throwsFormatException,
      );
      expect(() => AccessMapper.accessFromJson(null), throwsFormatException);
    });
  });

  group('AccessMapper.invitationFromJson', () {
    test('reads a pending invitation', () {
      final view = AccessMapper.invitationFromJson({
        'state': 'pending',
        'establishment_name': 'Studio Bela Flor',
        'role': 'professional',
        'expires_at': '2026-12-10T02:59:59Z',
        'expires_on_local': '2026-12-09',
        'invited_by_name': 'Marina Alves',
        'email_masked': 'ca•••@email.com',
      });
      expect(view.state, InvitationStatus.pending);
      expect(view.role, MembershipRole.professional);
      expect(view.expiresAt, DateTime.utc(2026, 12, 10, 2, 59, 59));
      expect(view.expiresOnLocal, DateTime.utc(2026, 12, 9));
      expect(view.invitedByName, 'Marina Alves');
      expect(view.emailMasked, 'ca•••@email.com');
      expect(view.isOwnerInvitation, isFalse);
      expect(view.toString(), 'InvitationView(pending)');
      expect(
        view,
        AccessMapper.invitationFromJson({
          'state': 'pending',
          'establishment_name': 'Studio Bela Flor',
          'role': 'professional',
          'expires_at': '2026-12-10T02:59:59Z',
          'expires_on_local': '2026-12-09',
          'invited_by_name': 'Marina Alves',
          'email_masked': 'ca•••@email.com',
        }),
      );
    });

    test('reads every state', () {
      for (final (raw, state) in [
        ('expired', InvitationStatus.expired),
        ('cancelled', InvitationStatus.cancelled),
        ('used', InvitationStatus.used),
        ('other_email', InvitationStatus.otherEmail),
        ('establishment_closed', InvitationStatus.establishmentClosed),
      ]) {
        final view = AccessMapper.invitationFromJson({
          'state': raw,
          'establishment_name': 'Studio Bela Flor',
          'expires_on_local': 'ontem',
        });
        expect(view.state, state);
        expect(view.expiresOnLocal, isNull);
      }
    });

    test('refuses an unknown state or a missing salon', () {
      expect(
        () => AccessMapper.invitationFromJson({
          'state': 'lost',
          'establishment_name': 'X',
        }),
        throwsFormatException,
      );
      expect(
        () => AccessMapper.invitationFromJson({'state': 'pending'}),
        throwsFormatException,
      );
    });
  });

  group('acceptance and the salon computer', () {
    test('accept_invitation answers the salon', () {
      expect(
        AccessMapper.acceptanceFromJson('salon-1'),
        const JoinedEstablishment('salon-1'),
      );
      expect(
        () => AccessMapper.acceptanceFromJson(null),
        throwsFormatException,
      );
    });

    test('accept_invitation_link always waits for the owner', () {
      expect(
        AccessMapper.linkAcceptanceFromJson('invitation-1'),
        const AwaitingOwnerConfirmation(),
      );
      expect(
        () => AccessMapper.linkAcceptanceFromJson(''),
        throwsFormatException,
      );
      expect(
        const AwaitingOwnerConfirmation().hashCode,
        const AwaitingOwnerConfirmation().hashCode,
      );
      expect(
        const JoinedEstablishment('a').hashCode,
        const JoinedEstablishment('a').hashCode,
      );
    });

    test('mark_shared_device_session answers when it ends', () {
      expect(
        AccessMapper.sharedDeviceFromJson({
          'expires_at': '2026-12-07T22:00:00Z',
        }),
        DateTime.utc(2026, 12, 7, 22),
      );
      expect(
        () => AccessMapper.sharedDeviceFromJson({}),
        throwsFormatException,
      );
    });

    test('list_my_establishments reads second_step_needed', () {
      final salons = EstablishmentsMapper.fromJson({
        'establishments': [
          {
            'id': 'a',
            'name': 'A',
            'status': 'draft',
            'role': 'owner',
            'second_step_needed': true,
          },
        ],
      });
      expect(salons.establishments.single.secondStepNeeded, isTrue);
    });
  });

  group('the demonstration', () {
    final clock = FixedClock(DateTime.utc(2026, 12, 7, 15));
    late DemoEstablishmentsService salons;
    late EstablishmentsRepositoryImpl establishments;
    late InvitationsRepositoryImpl invitations;

    setUp(() {
      salons = DemoEstablishmentsService(clock: clock);
      establishments = EstablishmentsRepositoryImpl(salons);
      invitations = InvitationsRepositoryImpl(
        DemoInvitationsService(salons, clock: clock),
      );
    });

    test(
      'answers get_my_access for each salon and not_found for others',
      () async {
        final access = await establishments.getAccess(DemoIds.belaFlor);
        expect(access.valueOrNull?.role, MembershipRole.owner);
        expect(access.valueOrNull?.terms, TermsNeed.ok);
        final other = await establishments.getAccess('outro');
        expect(other.failureOrNull, isA<NotFoundFailure>());
      },
    );

    test(
      'the owner invitation opens a salon in draft with the terms',
      () async {
        final view = await invitations.get(DemoIds.lirioInvitation);
        expect(view.valueOrNull?.state, InvitationStatus.pending);
        expect(view.valueOrNull?.isOwnerInvitation, isTrue);
        expect(view.valueOrNull?.expiresOnLocal, DateTime.utc(2026, 12, 10));
        final accepted = await invitations.accept(DemoIds.lirioInvitation);
        expect(accepted.valueOrNull, const JoinedEstablishment(DemoIds.lirio));
        final access = await establishments.getAccess(DemoIds.lirio);
        expect(access.valueOrNull?.terms, TermsNeed.accept);
        expect(
          access.valueOrNull?.establishmentStatus,
          EstablishmentStatus.draft,
        );
        salons.acceptTerms();
        final after = await establishments.getAccess(DemoIds.lirio);
        expect(after.valueOrNull?.terms, TermsNeed.ok);
        final used = await invitations.get(DemoIds.lirioInvitation);
        expect(used.valueOrNull?.state, InvitationStatus.used);
        expect(used.valueOrNull?.alreadyMember, isTrue);
        final again = await invitations.accept(DemoIds.lirioInvitation);
        expect(
          again.failureOrNull,
          isA<ConflictFailure>().having(
            (f) => f.code,
            'code',
            'invitation_not_pending',
          ),
        );
      },
    );

    test('the link waits for the owner and is used once', () async {
      final view = await invitations.getByToken(DemoIds.linkToken);
      expect(view.valueOrNull?.invitedByName, 'Débora Lima');
      final accepted = await invitations.acceptLink(DemoIds.linkToken);
      expect(accepted.valueOrNull, const AwaitingOwnerConfirmation());
      final used = await invitations.getByToken(DemoIds.linkToken);
      expect(used.valueOrNull?.state, InvitationStatus.used);
      expect(
        (await invitations.acceptLink(DemoIds.linkToken)).failureOrNull,
        isA<ConflictFailure>(),
      );
      expect(
        (await invitations.getByToken('outro')).failureOrNull,
        isA<NotFoundFailure>(),
      );
      expect(
        (await invitations.acceptLink('outro')).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });

    test('other invitations', () async {
      expect(
        (await invitations.get(DemoIds.expiredInvitation)).valueOrNull?.state,
        InvitationStatus.expired,
      );
      expect(
        (await invitations.get('outro')).failureOrNull,
        isA<NotFoundFailure>(),
      );
      expect(
        (await invitations.accept(DemoIds.irisInvitation)).valueOrNull,
        const JoinedEstablishment(DemoIds.irisInvitation),
      );
    });

    test('marks the salon computer for 8 hours', () async {
      final result = await establishments.markSharedDevice();
      expect(result.valueOrNull, DateTime.utc(2026, 12, 7, 23));
    });
  });
}
