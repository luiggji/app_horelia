// Spec 010, E70 (US-100, US-101, US-102; FR-001 to FR-013, FR-021,
// SC-001), in Chrome with `flutter drive`, against the local stack only.
//
//   1. Horélia opens a draft with no owner and invites her by e-mail, as
//      `salon create --owner-email` does (a fresh draft and address each run,
//      so the stack may run it again). The invitation e-mail is queued for
//      her address with the name of the salon (the e-mails of the queue go
//      out through Resend only; the sign-in code is the one in Mailpit).
//   2. She opens the button of the e-mail with no session: the sign-in says
//      it comes from an invitation; after the code (Mailpit) she is back on
//      the invitation, sees the salon and "Dona", and accepts it.
//   3. The gate asks for the terms of the establishment; she accepts them
//      in the name of the salon, and the first steps open (NGW-33) with what
//      is missing.
//   4. She fills the details of the salon (NGW-34); the rest of the list
//      (a service with a professional, the hours, the cover and the colour)
//      belongs to the screens of spec 009 already proven by E50 to E53, and
//      is written here through the bridge. The list then has nothing
//      missing, she sends the salon for review, and the screen says Horélia
//      is looking at it; the database moved it to `pending_review` and
//      queued the notice to the Horélia box.
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/bootstrap.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:integration_test/integration_test.dart';

import 'support/access.dart';
import 'support/bridge.dart';
import 'support/salon.dart';

/// A CPF with valid check digits (the database checks them).
const String _cpf = '52998224725';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'E70: the owner invitation, the terms, the first steps and the review',
    timeout: const Timeout(Duration(minutes: 15)),
    (tester) async {
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);

      final mark = runMark();
      final salonName = 'Studio E70 $mark';
      final email = 'dona.e70.$mark@horelia.test';

      // 1. The draft of Horélia and the invitation of the owner.
      final salon = '${await Bridge.value('select gen_random_uuid()::text')}';
      await Bridge.sql('''
        with org as (
          insert into public.organizations (name, owner_profile_id)
          values ('$salonName', null) returning id
        )
        insert into public.establishments (id, organization_id, slug, name,
          kind, listed)
        select '$salon', org.id, 'teste-e70-$mark', '$salonName', 'studio',
          false
        from org;
        insert into public.establishments_private (establishment_id)
        values ('$salon');
        select private.invite_owner('$salon', '$email', '$seedAdminId');
      ''');
      final invitation = await openInvitationOf(salon, email);
      final queued = (await Bridge.rows('''
        select n.audience::text as audience, n.payload,
          private.delivery_address(n, 'email') as address,
          (private.notification_text(n.kind, n.payload, 'America/Sao_Paulo'))
            .title as title
        from public.notifications n
        where n.kind = 'invitation_sent'
          and n.payload ->> 'invitation_id' = '$invitation'
      ''')).single;
      expect(queued['audience'], 'invitee');
      expect(queued['address'], email);
      expect((queued['payload']! as Map)['establishment_name'], salonName);
      expect((queued['payload']! as Map)['role'], 'owner');
      expect('${queued['title']}', isNotEmpty);

      // 2. The button of the e-mail, with no session.
      await bootstrap(AppFlavor.dev);
      await waitFor(tester, find.text(l10n.signInSubmit));
      go(tester, '/invite/$invitation');
      await waitFor(tester, find.text(l10n.signInFromInvite));
      await enter(tester, email, until: button(l10n.inviteAccept));
      expect(find.textContaining(salonName), findsWidgets);
      expect(find.textContaining(l10n.roleWordOwner), findsWidgets);
      await tap(tester, button(l10n.inviteAccept));

      // 3. The terms, then the first steps.
      await acceptTerms(tester, salon: salonName);
      await waitFor(tester, find.text(l10n.startSubmit));
      final accepted = (await Bridge.rows('''
        select m.role::text as role, i.status::text as status
        from public.invitations i
        join public.memberships m on m.establishment_id = i.establishment_id
          and m.profile_id = i.accepted_by
        where i.id = '$invitation'
      ''')).single;
      expect(accepted, {'role': 'owner', 'status': 'accepted'});

      // 4. The details of the salon.
      go(tester, '/e/$salon/registration');
      await waitFor(tester, field(l10n.registrationDocument));
      await type(tester, input(l10n.registrationDocument), _cpf);
      await type(tester, input(l10n.registrationWhatsapp), '43999990070');
      await type(tester, input(l10n.registrationEmail), email);
      await type(tester, input(l10n.registrationPostalCode), '86430000');
      await type(tester, input(l10n.registrationStreet), 'Rua das Flores');
      await type(tester, input(l10n.registrationNumber), '70');
      await type(tester, input(l10n.registrationDistrict), 'Centro');
      await type(
        tester,
        input(l10n.registrationCity),
        'Santo Antônio da Platina',
      );
      await type(tester, input(l10n.registrationState), 'PR');
      await tap(tester, button(l10n.registrationSave));
      await waitFor(tester, find.text(l10n.registrationSaved));
      final owner =
          '${await Bridge.value('''
        select accepted_by::text from public.invitations
        where id = '$invitation'
      ''')}';

      // The parts of spec 009, as postgres.
      await Bridge.sql('''
        do \$\$
        declare
          v_staff uuid := gen_random_uuid();
          v_service uuid := gen_random_uuid();
        begin
          insert into public.business_hours (establishment_id, weekday,
            starts_at, ends_at)
          select '$salon', d, '09:00', '18:00' from generate_series(1, 6) d;
          insert into public.staff_members (id, establishment_id, profile_id,
            display_name, position)
          values (v_staff, '$salon', '$owner', 'Dona E70', 1);
          insert into public.services (id, establishment_id, niche_id,
            service_type_id, name, price_mode, price_cents, duration_minutes,
            buffer_after_minutes, position)
          select v_service, '$salon', t.niche_id, t.id, 'Corte feminino',
            'fixed', 9000, 60, 0, 1
          from public.service_types t where t.code = 'cabelo-corte';
          insert into public.staff_services (establishment_id,
            staff_member_id, service_id)
          values ('$salon', v_staff, v_service);
          insert into public.catalog_photos (establishment_id, kind, path,
            width, height, byte_size, created_by)
          values ('$salon', 'cover',
            '$salon/brand/' || gen_random_uuid() || '.jpg', 1200, 800,
            120000, '$owner');
          update public.establishments set accent_color = '#8E3B5A'
          where id = '$salon';
        end
        \$\$;
      ''');
      final state = await callAs(
        owner,
        "public.get_onboarding_state('$salon')",
      ) as String?;
      expect(state, contains('"missing": []'), reason: state);

      // Nothing missing: she sends it.
      go(tester, '/e/$salon/start');
      await tap(tester, button(l10n.startSubmit));
      await waitFor(tester, find.text(l10n.startReviewTitle));
      final review = (await Bridge.rows('''
        select e.status::text as status,
          (select count(*) from public.notifications n
           where n.establishment_id = e.id
             and n.kind = 'establishment_submitted'
             and n.audience = 'platform') as notices
        from public.establishments e where e.id = '$salon'
      ''')).single;
      expect(review, {'status': 'pending_review', 'notices': 1});
    },
  );
}
