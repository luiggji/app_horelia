-- The link between a record and an account (spec 004, FR-015 to FR-017,
-- Q5): the invitation that points at a record, the acceptance that links it,
-- the owner who links and unlinks, and the deactivated membership that
-- keeps the link but takes the access. The account deletion part (C12)
-- waits for migration 10 of spec 003.
begin;

select plan(29);

select tests.create_user('ana@a.test', 'Ana Dona', '16000000-0000-4000-8000-0000000000a1');
select tests.create_user('iris@a.test', 'Iris', '16000000-0000-4000-8000-0000000000a2');
select tests.create_user('lia@a.test', 'Lia', '16000000-0000-4000-8000-0000000000a3');
select tests.create_user('mia@a.test', 'Mia Gerente', '16000000-0000-4000-8000-0000000000a4');
select tests.create_user('zoe@a.test', 'Zoe', '16000000-0000-4000-8000-0000000000a5');
select tests.create_user('eva@a.test', 'Eva', '16000000-0000-4000-8000-0000000000a6');
select tests.create_user('bob@b.test', 'Bob Dono B', '16000000-0000-4000-8000-0000000000a7');
select tests.create_establishment('16000000-0000-4000-8000-0000000000a1', 'Salao A', 'salon', '16000000-0000-4000-8000-0000000000e1');
select tests.create_establishment('16000000-0000-4000-8000-0000000000a7', 'Salao B', 'salon', '16000000-0000-4000-8000-0000000000e2');
select tests.set_plan('16000000-0000-4000-8000-0000000000e1', 'jardim');
select set_config('tests.mia', tests.add_member('16000000-0000-4000-8000-0000000000e1', '16000000-0000-4000-8000-0000000000a4', 'manager')::text, true);
select tests.add_staff('16000000-0000-4000-8000-0000000000e1', 'Iris', null, true, '16000000-0000-4000-8000-00000000f001');
select tests.add_staff('16000000-0000-4000-8000-0000000000e1', 'Lia', null, true, '16000000-0000-4000-8000-00000000f002');
select tests.add_staff('16000000-0000-4000-8000-0000000000e1', 'Zoe', null, true, '16000000-0000-4000-8000-00000000f003');
select tests.add_staff('16000000-0000-4000-8000-0000000000e1', 'Eva', null, true, '16000000-0000-4000-8000-00000000f004');
select tests.add_staff('16000000-0000-4000-8000-0000000000e1', 'Ana', null, true, '16000000-0000-4000-8000-00000000f005');
select tests.add_staff('16000000-0000-4000-8000-0000000000e1', 'Mia', null, true, '16000000-0000-4000-8000-00000000f006');
select tests.add_staff('16000000-0000-4000-8000-0000000000e2', 'Outra B', null, true, '16000000-0000-4000-8000-00000000f0b1');

-- Inviting a professional needs her record.
select tests.act_as('16000000-0000-4000-8000-0000000000a1');
select throws_ok(
  $$ select public.create_invitation('16000000-0000-4000-8000-0000000000e1', 'professional', 'iris@a.test') $$,
  'P0001', 'staff_member_required', 'a professional invitation without a record is refused'
);
select throws_ok(
  $$ select public.create_invitation('16000000-0000-4000-8000-0000000000e1', 'professional', 'iris@a.test', '16000000-0000-4000-8000-00000000f0b1') $$,
  '42501', null, 'a record of another salon is refused'
);
select lives_ok(
  $$ select public.create_invitation('16000000-0000-4000-8000-0000000000e1', 'manager', 'nova@a.test') $$,
  'a manager may still be invited without a record (Q5e)'
);

-- By e-mail: accepting links the record (scenario 6).
select set_config('tests.iris_inv',
  (select invitation_id::text from public.create_invitation('16000000-0000-4000-8000-0000000000e1', 'professional', 'iris@a.test', '16000000-0000-4000-8000-00000000f001')), true);
select tests.act_as('16000000-0000-4000-8000-0000000000a2');
select lives_ok(format('select public.accept_invitation(%L)', current_setting('tests.iris_inv')), 'Iris accepts by e-mail');
select tests.act_as_postgres();
select is(
  (select profile_id from public.staff_members where id = '16000000-0000-4000-8000-00000000f001'),
  '16000000-0000-4000-8000-0000000000a2'::uuid,
  'her record is linked to her account'
);
select results_eq(
  $$ select actor_id, actor_capacity from public.audit_log
     where action = 'staff_member.linked' and record_id = '16000000-0000-4000-8000-00000000f001' $$,
  $$ values ('16000000-0000-4000-8000-0000000000a2'::uuid, 'self') $$,
  'the link is logged once, by her'
);
select tests.act_as('16000000-0000-4000-8000-0000000000a1');
select throws_ok(
  $$ select public.create_invitation('16000000-0000-4000-8000-0000000000e1', 'professional', null, '16000000-0000-4000-8000-00000000f001') $$,
  'P0001', 'staff_member_already_linked', 'a linked record takes no new invitation'
);

-- By link: the record is linked when the owner confirms.
select set_config('tests.lia_token',
  (select token from public.create_invitation('16000000-0000-4000-8000-0000000000e1', 'professional', null, '16000000-0000-4000-8000-00000000f002')), true);
select tests.act_as('16000000-0000-4000-8000-0000000000a3');
select set_config('tests.lia_inv', public.accept_invitation_link(current_setting('tests.lia_token'))::text, true);
select tests.act_as_postgres();
select is(
  (select profile_id from public.staff_members where id = '16000000-0000-4000-8000-00000000f002'),
  null,
  'consuming the link does not link the record yet'
);
select tests.act_as('16000000-0000-4000-8000-0000000000a1');
select lives_ok(format('select public.confirm_invitation(%L)', current_setting('tests.lia_inv')), 'the owner confirms');
select tests.act_as_postgres();
select is(
  (select profile_id from public.staff_members where id = '16000000-0000-4000-8000-00000000f002'),
  '16000000-0000-4000-8000-0000000000a3'::uuid,
  'confirming links her record'
);

-- A record or an account already linked refuse the whole acceptance.
select tests.act_as_postgres();
select set_config('tests.zoe_inv', tests.add_invitation(
  '16000000-0000-4000-8000-0000000000e1', '16000000-0000-4000-8000-0000000000a1', 'professional', 'zoe@a.test')::text, true);
update public.invitations set staff_member_id = '16000000-0000-4000-8000-00000000f003' where id = current_setting('tests.zoe_inv')::uuid;
update public.staff_members set profile_id = '16000000-0000-4000-8000-0000000000a6' where id = '16000000-0000-4000-8000-00000000f003';
select tests.act_as('16000000-0000-4000-8000-0000000000a5');
select throws_ok(
  format('select public.accept_invitation(%L)', current_setting('tests.zoe_inv')),
  'P0001', 'staff_member_already_linked', 'a record linked meanwhile refuses the acceptance'
);
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.memberships where profile_id = '16000000-0000-4000-8000-0000000000a5'),
  0,
  'and nothing changed: no membership for her'
);
select set_config('tests.eva_inv', tests.add_invitation(
  '16000000-0000-4000-8000-0000000000e1', '16000000-0000-4000-8000-0000000000a1', 'professional', 'eva@a.test')::text, true);
update public.invitations set staff_member_id = '16000000-0000-4000-8000-00000000f004' where id = current_setting('tests.eva_inv')::uuid;
select tests.act_as('16000000-0000-4000-8000-0000000000a6');
select throws_ok(
  format('select public.accept_invitation(%L)', current_setting('tests.eva_inv')),
  'P0001', 'account_already_linked', 'an account already linked in the salon refuses the acceptance'
);

-- The owner links herself and the manager who attends (PER-04, Q5e).
select tests.act_as('16000000-0000-4000-8000-0000000000a1');
select lives_ok(
  format('select public.link_staff_member(%L, %L)', '16000000-0000-4000-8000-00000000f005',
    (select id from public.memberships where profile_id = '16000000-0000-4000-8000-0000000000a1')),
  'the owner links her own record'
);
select lives_ok(
  format('select public.link_staff_member(%L, %L)', '16000000-0000-4000-8000-00000000f006', current_setting('tests.mia')),
  'and the record of the manager who attends'
);
select throws_ok(
  format('select public.link_staff_member(%L, %L)', '16000000-0000-4000-8000-00000000f002', current_setting('tests.mia')),
  'P0001', 'staff_member_already_linked', 'a record linked to another account is refused'
);
select throws_ok(
  format('select public.link_staff_member(%L, %L)', '16000000-0000-4000-8000-00000000f004', current_setting('tests.mia')),
  'P0001', 'account_already_linked', 'an account linked to another record of the salon is refused'
);
select tests.act_as('16000000-0000-4000-8000-0000000000a4');
select throws_ok(
  format('select public.unlink_staff_member(%L)', '16000000-0000-4000-8000-00000000f006'),
  '42501', null, 'the manager does not unlink'
);

-- A deactivated membership keeps the link and loses the access (Q5b).
select tests.act_as('16000000-0000-4000-8000-0000000000a1');
select public.deactivate_membership(
  (select id from public.memberships where profile_id = '16000000-0000-4000-8000-0000000000a2'), 'Saiu');
select tests.act_as('16000000-0000-4000-8000-0000000000a2');
select is_empty($$ select * from private.my_staff_member_ids() $$, 'with the membership deactivated, she is no professional with login');
select is_empty($$ select * from public.staff_members $$, 'and reads nothing of the salon');
select tests.act_as('16000000-0000-4000-8000-0000000000a1');
select throws_ok(
  format('select public.link_staff_member(%L, %L)', '16000000-0000-4000-8000-00000000f004',
    (select id from public.memberships where profile_id = '16000000-0000-4000-8000-0000000000a2')),
  'P0001', 'membership_not_active', 'an inactive membership cannot be linked'
);
select public.reactivate_membership((select id from public.memberships where profile_id = '16000000-0000-4000-8000-0000000000a2'));
select tests.act_as('16000000-0000-4000-8000-0000000000a2');
select results_eq(
  $$ select * from private.my_staff_member_ids() $$,
  $$ values ('16000000-0000-4000-8000-00000000f001'::uuid) $$,
  'reactivating gives everything back'
);

-- The owner unlinks: the record stays, with no login.
select tests.act_as('16000000-0000-4000-8000-0000000000a1');
select lives_ok(format('select public.unlink_staff_member(%L)', '16000000-0000-4000-8000-00000000f001'), 'the owner unlinks a record');
select tests.act_as_postgres();
select results_eq(
  $$ select s.profile_id is null, (select count(*)::int from public.audit_log a
       where a.action = 'staff_member.unlinked' and a.record_id = s.id and a.actor_capacity = 'owner')
     from public.staff_members s where s.id = '16000000-0000-4000-8000-00000000f001' $$,
  $$ values (true, 1) $$,
  'the record stays without an account, and the unlink is logged once'
);

-- Deleting the account unlinks her records and keeps them in the salon (C12,
-- Q5d), also in a closed salon.
select tests.act_as_postgres();
update public.staff_members set profile_id = '16000000-0000-4000-8000-0000000000a3'
where id = '16000000-0000-4000-8000-00000000f002';
update public.staff_members set profile_id = '16000000-0000-4000-8000-0000000000a6'
where id = '16000000-0000-4000-8000-00000000f0b1';
update public.establishments set status = 'closed' where id = '16000000-0000-4000-8000-0000000000e2';
select lives_ok(
  $$ select private.erase_account('16000000-0000-4000-8000-0000000000a3', 'admin') $$,
  'a professional with a linked record deletes her account'
);
select results_eq(
  $$ select s.profile_id is null, s.active, (select count(*)::int from public.audit_log a
       where a.action = 'staff_member.unlinked' and a.record_id = s.id)
     from public.staff_members s where s.id = '16000000-0000-4000-8000-00000000f002' $$,
  $$ values (true, true, 1) $$,
  'her record stays in the salon, active, without the account, and the unlink is logged'
);
select lives_ok(
  $$ select private.erase_account('16000000-0000-4000-8000-0000000000a6', 'admin') $$,
  'the deletion goes through with a record in a closed salon'
);
select is(
  (select profile_id from public.staff_members where id = '16000000-0000-4000-8000-00000000f0b1'),
  null::uuid,
  'the record in the closed salon is unlinked too'
);
select is(
  (select count(*)::int from public.staff_members
   where profile_id in ('16000000-0000-4000-8000-0000000000a3', '16000000-0000-4000-8000-0000000000a6')),
  0,
  'no record points to a deleted account'
);

select * from finish();
rollback;
