-- Development data for the local database (`supabase db reset`).
-- Fictional establishments, services and people only, never real data.
-- Each feature adds what it needs here, after its migration.
-- The cloud project never gets this file (the CI pushes without the seed).

-- ---------------------------------------------------------------------------
-- Spec 001 (tenancy): four establishments in Santo Antônio da Platina, with
-- the names of the demonstration screens (specs/001-tenancy/data-model.md):
-- approved and listed, approved out of the search, in review, and a home
-- service approved and listed (to see the reduced public read, Q2). The
-- slugs carry "teste-": the app sends the demonstration slugs
-- (studio-bela-flor...) to its demonstration data, so these would never open.
-- The owners' accounts have no password nor provider: nobody signs in with
-- them. The documents are the public examples of the validators' tests.
-- ---------------------------------------------------------------------------

insert into auth.users (
  id, instance_id, aud, role, email, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at
)
values
  ('5eed0000-0000-4000-8000-000000000001', '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated', 'dona.belaflor@example.com', now(),
    '{"provider": "email", "providers": ["email"]}', '{"full_name": "Marina Alves"}', now(), now()),
  ('5eed0000-0000-4000-8000-000000000002', '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated', 'dona.dalia@example.com', now(),
    '{"provider": "email", "providers": ["email"]}', '{"full_name": "Dália Rocha"}', now(), now()),
  ('5eed0000-0000-4000-8000-000000000003', '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated', 'dona.iris@example.com', now(),
    '{"provider": "email", "providers": ["email"]}', '{"full_name": "Íris Campos"}', now(), now()),
  ('5eed0000-0000-4000-8000-000000000004', '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated', 'dona.jasmim@example.com', now(),
    '{"provider": "email", "providers": ["email"]}', '{"full_name": "Joana Lima"}', now(), now());

insert into public.organizations (id, name, owner_profile_id)
values
  ('5eed0000-0000-4000-8000-0000000000a1', 'Studio Bela Flor', '5eed0000-0000-4000-8000-000000000001'),
  ('5eed0000-0000-4000-8000-0000000000a2', 'Espaço Dália', '5eed0000-0000-4000-8000-000000000002'),
  ('5eed0000-0000-4000-8000-0000000000a3', 'Ateliê Íris', '5eed0000-0000-4000-8000-000000000003'),
  ('5eed0000-0000-4000-8000-0000000000a4', 'Salão Jasmim', '5eed0000-0000-4000-8000-000000000004');

insert into public.establishments (
  id, organization_id, slug, name, kind, listed,
  postal_code, street, street_number, address_complement, district, city, state,
  latitude, longitude, whatsapp_e164, accent_color, tagline
)
values
  ('5eed0000-0000-4000-8000-0000000000e1', '5eed0000-0000-4000-8000-0000000000a1',
    'teste-studio-bela-flor', 'Studio Bela Flor', 'studio', true,
    '86430000', 'Rua Rui Barbosa', '120', 'Sala 2', 'Centro', 'Santo Antônio da Platina', 'PR',
    -23.2930, -50.0795, '+5543900000011', '#B63B64', 'Beleza no seu tempo'),
  ('5eed0000-0000-4000-8000-0000000000e2', '5eed0000-0000-4000-8000-0000000000a2',
    'teste-espaco-dalia', 'Espaço Dália', 'home_service', true,
    '86430000', 'Rua das Hortênsias', '45', null, 'Vila Maria', 'Santo Antônio da Platina', 'PR',
    -23.290512, -50.069044, '+5543900000012', '#6B3B52', 'Cuidado que vai até você'),
  ('5eed0000-0000-4000-8000-0000000000e3', '5eed0000-0000-4000-8000-0000000000a3',
    'teste-atelie-iris', 'Ateliê Íris', 'studio', false,
    '86430000', 'Avenida Oliveira Motta', '800', null, 'Centro', 'Santo Antônio da Platina', 'PR',
    -23.2915, -50.0930, '+5543900000013', null, null),
  ('5eed0000-0000-4000-8000-0000000000e4', '5eed0000-0000-4000-8000-0000000000a4',
    'salao-jasmim', 'Salão Jasmim', 'salon', true,
    '86430000', 'Rua Marechal Deodoro', '15', null, 'Centro', 'Santo Antônio da Platina', 'PR',
    -23.2948, -50.0811, '+5543900000014', null, null);

insert into public.establishments_private (establishment_id, document_type, document_number, contact_email)
values
  ('5eed0000-0000-4000-8000-0000000000e1', 'cnpj', '11222333000181', 'contato.belaflor@example.com'),
  ('5eed0000-0000-4000-8000-0000000000e2', 'cpf', '52998224725', 'contato.dalia@example.com'),
  ('5eed0000-0000-4000-8000-0000000000e3', 'cnpj', '12ABC34501DE35', 'contato.iris@example.com'),
  ('5eed0000-0000-4000-8000-0000000000e4', 'cpf', '10000000108', 'contato.jasmim@example.com');

insert into public.memberships (establishment_id, profile_id, role)
values
  ('5eed0000-0000-4000-8000-0000000000e1', '5eed0000-0000-4000-8000-000000000001', 'owner'),
  ('5eed0000-0000-4000-8000-0000000000e2', '5eed0000-0000-4000-8000-000000000002', 'owner'),
  ('5eed0000-0000-4000-8000-0000000000e3', '5eed0000-0000-4000-8000-000000000003', 'owner'),
  ('5eed0000-0000-4000-8000-0000000000e4', '5eed0000-0000-4000-8000-000000000004', 'owner');

-- The status cycle is enforced by a trigger, so each one walks its steps.
update public.establishments set status = 'pending_review' where id::text like '5eed0000-%';
update public.establishments set status = 'approved'
where id in (
  '5eed0000-0000-4000-8000-0000000000e1',
  '5eed0000-0000-4000-8000-0000000000e2',
  '5eed0000-0000-4000-8000-0000000000e3'
);

-- ---------------------------------------------------------------------------
-- Spec 004 (catalog and team): the catalog of the four fictional salons,
-- in the shape of the demonstration (data-model.md, "Seed"): services with
-- variants and add-ons, the team, who does what, hours with a lunch break, a
-- holiday the salon opens on, a closure and time off. No photos: the app
-- shows the niche image and the initials. Written as postgres, straight into
-- the tables; nothing of it reaches the cloud.
-- ---------------------------------------------------------------------------

-- An account for the import tool on the local stack: it signs in with the
-- e-mail code that lands in Mailpit. It gets the admin role only when the
-- developer runs, after the reset, the one-off command of spec 001:
--   select private.bootstrap_platform_admin('admin.local@horelia.test');
-- (seeding the role would change the counts the spec 001 tests make).
insert into auth.users (
  id, instance_id, aud, role, email, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at
)
values
  ('5eed0000-0000-4000-8000-000000000005', '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated', 'admin.local@horelia.test', now(),
    '{"provider": "email", "providers": ["email"]}', '{"full_name": "Admin Local"}', now(), now());

-- The Auth server reads these token columns as text and fails on null
-- ("Database error finding user"): the seeded accounts sign in with the
-- e-mail code like any other (quickstart.md, section 3).
update auth.users
set confirmation_token = coalesce(confirmation_token, ''),
  recovery_token = coalesce(recovery_token, ''),
  email_change_token_new = coalesce(email_change_token_new, ''),
  email_change = coalesce(email_change, ''),
  email_change_token_current = coalesce(email_change_token_current, ''),
  phone_change = coalesce(phone_change, ''),
  phone_change_token = coalesce(phone_change_token, ''),
  reauthentication_token = coalesce(reauthentication_token, '')
where id::text like '5eed0000-%';

-- Plans (Q4), set by the admin.
insert into public.subscriptions (establishment_id, plan_id, assigned_by)
select x.e::uuid, p.id, '5eed0000-0000-4000-8000-000000000005'
from (values
  ('5eed0000-0000-4000-8000-0000000000e1', 'flor'),
  ('5eed0000-0000-4000-8000-0000000000e2', 'botao'),
  ('5eed0000-0000-4000-8000-0000000000e3', 'buque'),
  ('5eed0000-0000-4000-8000-0000000000e4', 'flor')
) as x (e, code)
join public.plans p on p.code = x.code;

-- The public profile (FR-030, FR-031).
update public.establishments
set description = 'Studio de cabelo e unhas no Centro, com hora marcada e café passado na hora.',
  instagram_handle = 'studiobelaflor', amenities = '{wifi,coffee,accessible}', payment_methods = '{pix,card,cash}'
where id = '5eed0000-0000-4000-8000-0000000000e1';
update public.establishments
set description = 'Design de sobrancelhas e cílios na sua casa, com todo o material.',
  instagram_handle = 'espacodalia', payment_methods = '{pix,cash}', goes_to_client = true
where id = '5eed0000-0000-4000-8000-0000000000e2';
update public.establishments
set description = 'Estética facial e corporal e massagem, num ateliê tranquilo.',
  amenities = '{wifi,parking}', payment_methods = '{pix,card}'
where id = '5eed0000-0000-4000-8000-0000000000e3';
update public.establishments
set payment_methods = '{pix,cash}'
where id = '5eed0000-0000-4000-8000-0000000000e4';

-- Hours of each salon (local time). Bela Flor stops for lunch.
insert into public.business_hours (establishment_id, weekday, starts_at, ends_at)
select '5eed0000-0000-4000-8000-0000000000e1'::uuid, d, r.s::time, r.e::time
from generate_series(1, 5) as d, (values ('09:00', '12:00'), ('13:00', '19:00')) as r (s, e)
union all select '5eed0000-0000-4000-8000-0000000000e1', 6, '09:00', '14:00'
union all select '5eed0000-0000-4000-8000-0000000000e2', d, '08:00', '18:00' from generate_series(2, 6) as d
union all select '5eed0000-0000-4000-8000-0000000000e3', d, '10:00', '19:00' from generate_series(1, 6) as d
union all select '5eed0000-0000-4000-8000-0000000000e4', d, '09:00', '18:00' from generate_series(1, 6) as d;

-- Bela Flor closes for Christmas and opens on the Consciência Negra day.
insert into public.establishment_closures (establishment_id, starts_on, ends_on, note)
values ('5eed0000-0000-4000-8000-0000000000e1', '2026-12-24', '2026-12-26', 'Recesso de Natal');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select '5eed0000-0000-4000-8000-0000000000e1', h.id from public.holidays h where h.holiday_date = '2026-11-20';

-- Services, in the order of each niche.
insert into public.services (
  id, establishment_id, niche_id, service_type_id, name, description, preparation_note,
  price_mode, price_cents, duration_minutes, options_title, buffer_after_minutes,
  maintenance_cycle_days, position
)
select x.id::uuid, x.e::uuid, t.niche_id, t.id, x.name, x.description, x.note,
  x.mode::public.price_mode, x.price, x.minutes, x.options, x.buffer, x.cycle, x.position
from (values
  ('5eed0004-0000-4000-8000-000000000101', '5eed0000-0000-4000-8000-0000000000e1', 'cabelo-corte', 'Corte feminino',
    'Corte com lavagem e finalização.', null, 'fixed', 9000::bigint, 60, null, 10, 60, 1),
  ('5eed0004-0000-4000-8000-000000000102', '5eed0000-0000-4000-8000-0000000000e1', 'cabelo-escova', 'Escova modelada',
    null, 'Venha com o cabelo lavado ou chegue 15 minutos antes.', 'from', 6000, 45, null, 0, null, 2),
  ('5eed0004-0000-4000-8000-000000000103', '5eed0000-0000-4000-8000-0000000000e1', 'cabelo-coloracao', 'Coloração',
    'Cor global com produtos sem amônia.', 'Não lave o cabelo no dia.', 'fixed', null, null, 'Escolha o comprimento', 15, 45, 3),
  ('5eed0004-0000-4000-8000-000000000104', '5eed0000-0000-4000-8000-0000000000e1', 'cabelo-mechas-e-luzes', 'Mechas e luzes',
    'O valor depende do comprimento e da técnica; a avaliação é no salão.', null, 'on_evaluation', null, 180, null, 15, 90, 4),
  ('5eed0004-0000-4000-8000-000000000105', '5eed0000-0000-4000-8000-0000000000e1', 'unhas-manicure', 'Manicure',
    null, null, 'fixed', 4000, 40, null, 0, 15, 1),
  ('5eed0004-0000-4000-8000-000000000106', '5eed0000-0000-4000-8000-0000000000e1', 'unhas-esmaltacao-em-gel', 'Esmaltação em gel',
    'Dura até três semanas.', null, 'fixed', 7000, 60, null, 0, 21, 2),
  ('5eed0004-0000-4000-8000-000000000201', '5eed0000-0000-4000-8000-0000000000e2', 'sobrancelhas-design', 'Design de sobrancelha',
    null, null, 'fixed', 5000, 40, null, 0, 20, 1),
  ('5eed0004-0000-4000-8000-000000000202', '5eed0000-0000-4000-8000-0000000000e2', 'sobrancelhas-design-com-henna', 'Design com henna',
    null, null, 'fixed', 6500, 50, null, 0, 20, 2),
  ('5eed0004-0000-4000-8000-000000000203', '5eed0000-0000-4000-8000-0000000000e2', 'cilios-lash-lifting', 'Lash lifting',
    'Curvatura natural por até oito semanas.', 'Venha sem rímel.', 'fixed', 12000, 60, null, 0, 45, 1),
  ('5eed0004-0000-4000-8000-000000000301', '5eed0000-0000-4000-8000-0000000000e3', 'estetica-facial-limpeza-de-pele', 'Limpeza de pele',
    null, 'Evite ácidos nos três dias anteriores.', 'fixed', 15000, 90, null, 15, 30, 1),
  ('5eed0004-0000-4000-8000-000000000302', '5eed0000-0000-4000-8000-0000000000e3', 'estetica-corporal-drenagem-linfatica', 'Drenagem linfática',
    null, null, 'fixed', 12000, 60, null, 10, null, 1),
  ('5eed0004-0000-4000-8000-000000000303', '5eed0000-0000-4000-8000-0000000000e3', 'massagem-massagem-relaxante', 'Massagem relaxante',
    null, null, 'fixed', 13000, 60, null, 10, null, 1),
  ('5eed0004-0000-4000-8000-000000000401', '5eed0000-0000-4000-8000-0000000000e4', 'cabelo-corte', 'Corte',
    null, null, 'fixed', 7000, 45, null, 0, 45, 1),
  ('5eed0004-0000-4000-8000-000000000402', '5eed0000-0000-4000-8000-0000000000e4', 'unhas-pe-e-mao', 'Pé e mão',
    null, null, 'fixed', 7000, 80, null, 0, 15, 1)
) as x (id, e, code, name, description, note, mode, price, minutes, options, buffer, cycle, position)
join public.service_types t on t.code = x.code;

insert into public.service_variants (id, establishment_id, service_id, name, duration_minutes, price_cents, position)
values
  ('5eed0004-0000-4000-8000-000000001031', '5eed0000-0000-4000-8000-0000000000e1', '5eed0004-0000-4000-8000-000000000103', 'Curto', 90, 15000, 1),
  ('5eed0004-0000-4000-8000-000000001032', '5eed0000-0000-4000-8000-0000000000e1', '5eed0004-0000-4000-8000-000000000103', 'Médio', 150, 22000, 2),
  ('5eed0004-0000-4000-8000-000000001033', '5eed0000-0000-4000-8000-0000000000e1', '5eed0004-0000-4000-8000-000000000103', 'Longo', 180, 26000, 3);
insert into public.service_addons (id, establishment_id, service_id, name, duration_minutes, price_cents, position)
values
  ('5eed0004-0000-4000-8000-000000002031', '5eed0000-0000-4000-8000-0000000000e1', '5eed0004-0000-4000-8000-000000000103', 'Hidratação', 20, 4000, 1),
  ('5eed0004-0000-4000-8000-000000002051', '5eed0000-0000-4000-8000-0000000000e1', '5eed0004-0000-4000-8000-000000000105', 'Spa das mãos', 15, 2000, 1);

-- The team. The owners who attend have their record linked to their account
-- (PER-04); the others have no login. Schedules are born from the hours.
insert into public.staff_members (id, establishment_id, profile_id, display_name, role_short, role_long, bio, position)
values
  ('5eed0004-0000-4000-8000-00000000f101', '5eed0000-0000-4000-8000-0000000000e1', '5eed0000-0000-4000-8000-000000000001',
    'Marina', 'Cabeleireira · cor e cachos', 'Cabeleireira, especialista em cor e cachos', 'Há doze anos no salão.', 1),
  ('5eed0004-0000-4000-8000-00000000f102', '5eed0000-0000-4000-8000-0000000000e1', null,
    'Carla', 'Manicure', 'Manicure e nail designer', null, 2),
  ('5eed0004-0000-4000-8000-00000000f103', '5eed0000-0000-4000-8000-0000000000e1', null,
    'Bia', 'Cabeleireira', null, null, 3),
  ('5eed0004-0000-4000-8000-00000000f201', '5eed0000-0000-4000-8000-0000000000e2', '5eed0000-0000-4000-8000-000000000002',
    'Dália', 'Sobrancelhas e cílios', 'Designer de sobrancelhas e lash designer', 'Atendo em casa, com hora marcada.', 1),
  ('5eed0004-0000-4000-8000-00000000f301', '5eed0000-0000-4000-8000-0000000000e3', '5eed0000-0000-4000-8000-000000000003',
    'Íris', 'Esteticista', 'Esteticista facial e corporal', null, 1),
  ('5eed0004-0000-4000-8000-00000000f302', '5eed0000-0000-4000-8000-0000000000e3', null,
    'Lu', 'Massoterapeuta', null, null, 2),
  ('5eed0004-0000-4000-8000-00000000f401', '5eed0000-0000-4000-8000-0000000000e4', '5eed0000-0000-4000-8000-000000000004',
    'Joana', 'Cabeleireira', null, null, 1),
  ('5eed0004-0000-4000-8000-00000000f402', '5eed0000-0000-4000-8000-0000000000e4', null,
    'Pri', 'Manicure', null, null, 2);

insert into public.staff_services (establishment_id, staff_member_id, service_id)
select s.establishment_id, x.staff::uuid, x.service::uuid
from (values
  ('5eed0004-0000-4000-8000-00000000f101', '5eed0004-0000-4000-8000-000000000101'),
  ('5eed0004-0000-4000-8000-00000000f101', '5eed0004-0000-4000-8000-000000000103'),
  ('5eed0004-0000-4000-8000-00000000f101', '5eed0004-0000-4000-8000-000000000104'),
  ('5eed0004-0000-4000-8000-00000000f103', '5eed0004-0000-4000-8000-000000000101'),
  ('5eed0004-0000-4000-8000-00000000f103', '5eed0004-0000-4000-8000-000000000102'),
  ('5eed0004-0000-4000-8000-00000000f102', '5eed0004-0000-4000-8000-000000000105'),
  ('5eed0004-0000-4000-8000-00000000f102', '5eed0004-0000-4000-8000-000000000106'),
  ('5eed0004-0000-4000-8000-00000000f201', '5eed0004-0000-4000-8000-000000000201'),
  ('5eed0004-0000-4000-8000-00000000f201', '5eed0004-0000-4000-8000-000000000202'),
  ('5eed0004-0000-4000-8000-00000000f201', '5eed0004-0000-4000-8000-000000000203'),
  ('5eed0004-0000-4000-8000-00000000f301', '5eed0004-0000-4000-8000-000000000301'),
  ('5eed0004-0000-4000-8000-00000000f301', '5eed0004-0000-4000-8000-000000000302'),
  ('5eed0004-0000-4000-8000-00000000f302', '5eed0004-0000-4000-8000-000000000303'),
  ('5eed0004-0000-4000-8000-00000000f401', '5eed0004-0000-4000-8000-000000000401'),
  ('5eed0004-0000-4000-8000-00000000f402', '5eed0004-0000-4000-8000-000000000402')
) as x (staff, service)
join public.staff_members s on s.id = x.staff::uuid;

-- Bia works mornings only; Carla is on vacation at the turn of the year and
-- Bia blocks an afternoon.
delete from public.work_schedules where staff_member_id = '5eed0004-0000-4000-8000-00000000f103';
insert into public.work_schedules (establishment_id, staff_member_id, weekday, starts_at, ends_at)
select '5eed0000-0000-4000-8000-0000000000e1', '5eed0004-0000-4000-8000-00000000f103', d, '09:00', '12:00'
from generate_series(1, 6) as d;
insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, all_day, reason, created_by)
values
  ('5eed0000-0000-4000-8000-0000000000e1', '5eed0004-0000-4000-8000-00000000f102', 'vacation',
    '2026-12-28 00:00-03', '2027-01-03 00:00-03', true, 'Férias', '5eed0000-0000-4000-8000-000000000001'),
  ('5eed0000-0000-4000-8000-0000000000e1', '5eed0004-0000-4000-8000-00000000f103', 'block',
    '2026-12-04 13:00-03', '2026-12-04 19:00-03', false, 'Curso', '5eed0000-0000-4000-8000-000000000001');

-- ---------------------------------------------------------------------------
-- Spec 005 (agenda): a client who signs in with the e-mail code
-- (cliente.local@horelia.test, in Mailpit), with the complete sign-up, an
-- appointment with Ana at Bela Flor inside the deadline (in 5 days) and one
-- outside it (tomorrow morning), and an entry of the waitlist. The rules of
-- the agenda are born with each salon (the defaults of Q8). Written as
-- postgres, relative to the day of the reset; the notices and the blocks are
-- written by the triggers, as in the app.
-- ---------------------------------------------------------------------------

insert into auth.users (
  id, instance_id, aud, role, email, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change_token_new, email_change, email_change_token_current,
  phone_change, phone_change_token, reauthentication_token
)
values
  ('5eed0005-0000-4000-8000-000000000001', '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated', 'cliente.local@horelia.test', now(),
    '{"provider": "email", "providers": ["email"]}', '{"full_name": "Cliente Local"}', now(), now(),
    '', '', '', '', '', '', '', '');
update public.profiles set full_name = 'Cliente Local', phone_e164 = '+5543900000099'
where id = '5eed0005-0000-4000-8000-000000000001';

do $$
declare
  v_salon uuid := '5eed0000-0000-4000-8000-0000000000e1';
  v_staff uuid := '5eed0004-0000-4000-8000-00000000f101';
  v_service public.services;
  v_client uuid;
  v_starts timestamptz;
  v_appointment uuid;
  v_item uuid;
  v_day date;
begin
  select * into v_service from public.services where id = '5eed0004-0000-4000-8000-000000000101';
  insert into public.clients (establishment_id, profile_id) values (v_salon, '5eed0005-0000-4000-8000-000000000001')
  returning id into v_client;
  foreach v_starts in array array[
    -- in 5 days at 10h, and tomorrow at 10h (inside the 24 h of the deadline
    -- when the reset runs in the afternoon)
    private.local_instant(private.local_date(now(), 'America/Sao_Paulo') + 5, '10:00', 'America/Sao_Paulo'),
    private.local_instant(private.local_date(now(), 'America/Sao_Paulo') + 1, '10:00', 'America/Sao_Paulo')
  ] loop
    -- Skip a Sunday and the closed days (the Christmas closure below
    -- the hours, holidays): the seed runs on any date.
    while extract(isodow from v_starts at time zone 'America/Sao_Paulo') = 7
      or private.is_closed_day(v_salon, (v_starts at time zone 'America/Sao_Paulo')::date)
      or exists (
        select 1 from public.agenda_blocks b
        where b.agenda_owner_id = private.agenda_owner_of(v_staff)
          and b.period && tstzrange(v_starts, v_starts + make_interval(mins => coalesce(v_service.duration_minutes, 60)))
      ) loop
      v_starts := v_starts + interval '1 day';
    end loop;
    v_appointment := gen_random_uuid();
    v_item := gen_random_uuid();
    insert into public.appointments (id, establishment_id, client_id, client_profile_id, starts_at, ends_at,
      total_cents, note, cancel_notice_hours, late_tolerance_minutes, request_id)
    values (v_appointment, v_salon, v_client, '5eed0005-0000-4000-8000-000000000001', v_starts,
      v_starts + make_interval(mins => coalesce(v_service.duration_minutes, 60)), coalesce(v_service.price_cents, 0),
      'Recado de teste', 24, 15, gen_random_uuid());
    insert into public.appointment_items (id, establishment_id, appointment_id, position, service_id, service_name,
      price_mode, price_cents, duration_minutes, buffer_after_minutes, staff_member_id, starts_at, ends_at)
    values (v_item, v_salon, v_appointment, 1, v_service.id, v_service.name, v_service.price_mode, v_service.price_cents,
      coalesce(v_service.duration_minutes, 60), v_service.buffer_after_minutes, v_staff, v_starts,
      v_starts + make_interval(mins => coalesce(v_service.duration_minutes, 60)));
    perform private.write_appointment_blocks(v_appointment);
  end loop;

  v_day := private.local_date(now(), 'America/Sao_Paulo') + 3;
  while extract(isodow from v_day) = 7 or private.is_closed_day(v_salon, v_day) loop
    v_day := v_day + 1;
  end loop;
  insert into public.waitlist_entries (establishment_id, client_profile_id, local_date, periods, lines)
  values (v_salon, '5eed0005-0000-4000-8000-000000000001', v_day, '{afternoon}',
    jsonb_build_array(jsonb_build_object('service_id', v_service.id, 'staff_member_id', v_staff)));
end;
$$;

-- ---------------------------------------------------------------------------
-- Spec 007 (favorites and reviews): a client who signs in with the e-mail
-- code (cliente.avaliacao@horelia.test, in Mailpit; the client of spec 005
-- keeps her visits, which the contract fixtures read) with a visit
-- completed 2 days ago at Bela Flor (she can review it), one 40 days ago
-- (the window is over) and a no show; five reviews at Bela Flor with
-- highlights, one with an example photo and one with the reply of the salon;
-- two at Ateliê Íris (below the rule of 3, so no rating shows). Authors are
-- fictional accounts that never sign in. Written as postgres, relative to
-- the day of the reset; the rating is recounted by the trigger. The example
-- photo has a row and no file in the local storage.
-- ---------------------------------------------------------------------------

insert into auth.users (
  id, instance_id, aud, role, email, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change_token_new, email_change, email_change_token_current,
  phone_change, phone_change_token, reauthentication_token
)
select x.id::uuid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', x.email, now(),
  '{"provider": "email", "providers": ["email"]}', jsonb_build_object('full_name', x.name), now(), now(),
  '', '', '', '', '', '', '', ''
from (values
  ('5eed0007-0000-4000-8000-000000000001', 'autora.um@example.com', 'Juliana Martins'),
  ('5eed0007-0000-4000-8000-000000000002', 'autora.dois@example.com', 'Lívia Souza'),
  ('5eed0007-0000-4000-8000-000000000003', 'autora.tres@example.com', 'Patrícia Gomes'),
  ('5eed0007-0000-4000-8000-000000000004', 'autora.quatro@example.com', 'Renata Dias'),
  ('5eed0007-0000-4000-8000-000000000005', 'autora.cinco@example.com', 'Bruna'),
  ('5eed0007-0000-4000-8000-0000000000c1', 'cliente.avaliacao@horelia.test', 'Cliente Avaliação')
) as x (id, email, name);
update public.profiles p set full_name = u.raw_user_meta_data ->> 'full_name',
  phone_e164 = '+55439000001' || right(p.id::text, 2)
from auth.users u
where u.id = p.id and p.id::text like '5eed0007-0000-4000-8000-00000000000%';
update public.profiles set full_name = 'Cliente Avaliação', phone_e164 = '+5543900000098'
where id = '5eed0007-0000-4000-8000-0000000000c1';

do $$
declare
  v_today date := private.local_date(now(), 'America/Sao_Paulo');
  v_row record;
  v_client uuid;
  v_service public.services;
  v_starts timestamptz;
  v_appointment uuid;
  v_review uuid;
begin
  for v_row in
    select * from (values
      -- label, salon, staff, service, author, days ago, hour, status, rating, highlights, text, photo, reply
      ('local_recent', '5eed0000-0000-4000-8000-0000000000e1', '5eed0004-0000-4000-8000-00000000f102',
        '5eed0004-0000-4000-8000-000000000106', '5eed0007-0000-4000-8000-0000000000c1', 2, time '14:00', 'completed',
        null::int, null::text[], null::text, false, null::text),
      ('local_old', '5eed0000-0000-4000-8000-0000000000e1', '5eed0004-0000-4000-8000-00000000f102',
        '5eed0004-0000-4000-8000-000000000105', '5eed0007-0000-4000-8000-0000000000c1', 40, time '14:00', 'completed',
        null, null, null, false, null),
      ('local_no_show', '5eed0000-0000-4000-8000-0000000000e1', '5eed0004-0000-4000-8000-00000000f102',
        '5eed0004-0000-4000-8000-000000000105', '5eed0007-0000-4000-8000-0000000000c1', 4, time '16:00', 'no_show',
        null, null, null, false, null),
      ('flor_1', '5eed0000-0000-4000-8000-0000000000e1', '5eed0004-0000-4000-8000-00000000f102',
        '5eed0004-0000-4000-8000-000000000106', '5eed0007-0000-4000-8000-000000000001', 3, time '10:00', 'completed',
        5, array['punctuality', 'result'], 'Esmaltação impecável e no horário certinho.', true, 'Obrigada pelo carinho, Juliana!'),
      ('flor_2', '5eed0000-0000-4000-8000-0000000000e1', '5eed0004-0000-4000-8000-00000000f101',
        '5eed0004-0000-4000-8000-000000000101', '5eed0007-0000-4000-8000-000000000002', 5, time '10:00', 'completed',
        5, array['service', 'ambience'], 'Corte lindo, ambiente acolhedor.', false, null),
      ('flor_3', '5eed0000-0000-4000-8000-0000000000e1', '5eed0004-0000-4000-8000-00000000f103',
        '5eed0004-0000-4000-8000-000000000102', '5eed0007-0000-4000-8000-000000000003', 6, time '10:00', 'completed',
        4, array['result'], null, false, null),
      ('flor_4', '5eed0000-0000-4000-8000-0000000000e1', '5eed0004-0000-4000-8000-00000000f102',
        '5eed0004-0000-4000-8000-000000000105', '5eed0007-0000-4000-8000-000000000004', 8, time '15:00', 'completed',
        4, array['punctuality', 'fair_price'], 'Rápida e caprichosa.', false, null),
      ('flor_5', '5eed0000-0000-4000-8000-0000000000e1', '5eed0004-0000-4000-8000-00000000f101',
        '5eed0004-0000-4000-8000-000000000101', '5eed0007-0000-4000-8000-000000000005', 10, time '15:00', 'completed',
        3, '{}'::text[], 'Gostei, mas atrasou um pouco.', false, null),
      ('iris_1', '5eed0000-0000-4000-8000-0000000000e3', '5eed0004-0000-4000-8000-00000000f301',
        '5eed0004-0000-4000-8000-000000000301', '5eed0007-0000-4000-8000-000000000001', 7, time '10:00', 'completed',
        5, array['result', 'service'], 'Pele renovada!', false, null),
      ('iris_2', '5eed0000-0000-4000-8000-0000000000e3', '5eed0004-0000-4000-8000-00000000f302',
        '5eed0004-0000-4000-8000-000000000303', '5eed0007-0000-4000-8000-000000000002', 9, time '10:00', 'completed',
        4, array['ambience'], null, false, null)
    ) as x (label, salon, staff, service, author, days_ago, at_time, status, rating, highlights, body, photo, reply)
  loop
    select * into v_service from public.services where id = v_row.service::uuid;
    insert into public.clients (establishment_id, profile_id) values (v_row.salon::uuid, v_row.author::uuid)
    on conflict (establishment_id, profile_id) do nothing;
    select c.id into v_client from public.clients c where c.establishment_id = v_row.salon::uuid and c.profile_id = v_row.author::uuid;
    v_starts := private.local_instant(v_today - v_row.days_ago, v_row.at_time, 'America/Sao_Paulo');
    v_appointment := gen_random_uuid();
    -- Written already completed (or no show): no notice is born for the past.
    insert into public.appointments (id, establishment_id, client_id, client_profile_id, status, starts_at, ends_at,
      total_cents, cancel_notice_hours, late_tolerance_minutes, request_id, closed_at)
    values (v_appointment, v_row.salon::uuid, v_client, v_row.author::uuid, v_row.status::public.appointment_status, v_starts,
      v_starts + make_interval(mins => coalesce(v_service.duration_minutes, 60)), coalesce(v_service.price_cents, 0),
      24, 15, gen_random_uuid(), v_starts + make_interval(mins => coalesce(v_service.duration_minutes, 60)));
    insert into public.appointment_items (establishment_id, appointment_id, position, service_id, service_name,
      price_mode, price_cents, duration_minutes, buffer_after_minutes, staff_member_id, starts_at, ends_at)
    values (v_row.salon::uuid, v_appointment, 1, v_service.id, v_service.name, v_service.price_mode, v_service.price_cents,
      coalesce(v_service.duration_minutes, 60), v_service.buffer_after_minutes, v_row.staff::uuid, v_starts,
      v_starts + make_interval(mins => coalesce(v_service.duration_minutes, 60)));
    perform private.write_appointment_blocks(v_appointment);

    if v_row.rating is not null then
      v_review := gen_random_uuid();
      insert into public.reviews (id, establishment_id, appointment_id, author_profile_id, author_name, rating, highlights, body,
        service_names, niche_codes, published_at)
      values (v_review, v_row.salon::uuid, v_appointment, v_row.author::uuid, private.review_author_name(v_row.author::uuid),
        v_row.rating, v_row.highlights::public.review_highlight[], v_row.body, array[v_service.name],
        array[(select n.code from public.niches n where n.id = v_service.niche_id)],
        v_starts + interval '5 hours');
      if v_row.photo then
        insert into public.review_photos (establishment_id, review_id, position, path, width, height, byte_size)
        values (v_row.salon::uuid, v_review, 1, '5eed0007-0000-4000-8000-0000000000f1.jpg', 1536, 2048, 800000);
        insert into public.review_photo_authorizations (establishment_id, review_id, declared_by, statement_version, photo_count)
        values (v_row.salon::uuid, v_review, v_row.author::uuid, 'review-photos-1', 1);
      end if;
      if v_row.reply is not null then
        insert into public.review_replies (review_id, establishment_id, body, written_by)
        values (v_review, v_row.salon::uuid, v_row.reply, '5eed0000-0000-4000-8000-000000000001');
      end if;
    end if;
  end loop;
end;
$$;

-- ---------------------------------------------------------------------------
-- Spec 009 (Negócios: catalog and team by the salon): the salons of the
-- quickstart, fictional and out of the search (listed = false, no
-- coordinates), so the reads and fixtures of the earlier specs stay as they
-- were. The salons of spec 001 do not serve as Salão A and B: Bela Flor
-- (Flor, three active) and Dália (Botão, one active) would go over the limit
-- of the plan with Paula, who works in both (PER-03).
--   * Salão A, Studio Lírio: Flor, three active (Lívia, the owner who
--     attends; Ana, without login; Paula), times booked in the week, a
--     service nobody does, Paula with a day off and two blocks ahead.
--   * Salão B, Espaço Hortênsia: Flor, with Helena (the owner) and Paula.
--   * Salão Violeta, suspended; Salão Camélia, closed.
--   * Ateliê Orquídea, in Manaus (America/Manaus, another IANA zone, R15).
-- Accounts that sign in with the e-mail code (Mailpit): the owner, the
-- manager and Paula of A, the owner of B, the client of the times, and a
-- support account. The platform roles are not seeded (the spec 001 tests
-- count them); after the reset, as postgres:
--   select private.bootstrap_platform_admin('admin.local@horelia.test');
--   insert into public.platform_roles (profile_id, role)
--   values ('5eed0009-0000-4000-8000-000000000008', 'support');
-- Written as postgres, relative to the day of the reset; the blocks of the
-- times and of the time off are written by the triggers.
-- ---------------------------------------------------------------------------

insert into auth.users (
  id, instance_id, aud, role, email, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change_token_new, email_change, email_change_token_current,
  phone_change, phone_change_token, reauthentication_token
)
select x.id::uuid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', x.email, now(),
  '{"provider": "email", "providers": ["email"]}', jsonb_build_object('full_name', x.name), now(), now(),
  '', '', '', '', '', '', '', ''
from (values
  ('5eed0009-0000-4000-8000-000000000001', 'dona.lirio@horelia.test', 'Lívia Prado'),
  ('5eed0009-0000-4000-8000-000000000002', 'gerente.lirio@horelia.test', 'Renata Gomes'),
  ('5eed0009-0000-4000-8000-000000000003', 'paula.profissional@horelia.test', 'Paula Nunes'),
  ('5eed0009-0000-4000-8000-000000000004', 'dona.hortensia@horelia.test', 'Helena Dias'),
  ('5eed0009-0000-4000-8000-000000000005', 'dona.violeta@horelia.test', 'Vera Lopes'),
  ('5eed0009-0000-4000-8000-000000000006', 'dona.camelia@horelia.test', 'Cecília Ramos'),
  ('5eed0009-0000-4000-8000-000000000007', 'dona.orquidea@horelia.test', 'Olívia Matos'),
  ('5eed0009-0000-4000-8000-000000000008', 'suporte.local@horelia.test', 'Suporte Local'),
  ('5eed0009-0000-4000-8000-000000000009', 'cliente.negocios@horelia.test', 'Juliana Martins')
) as x (id, email, name);
update public.profiles set full_name = 'Juliana Martins', phone_e164 = '+5543900000098'
where id = '5eed0009-0000-4000-8000-000000000009';

insert into public.organizations (id, name, owner_profile_id)
values
  ('5eed0009-0000-4000-8000-0000000000a1', 'Studio Lírio', '5eed0009-0000-4000-8000-000000000001'),
  ('5eed0009-0000-4000-8000-0000000000a2', 'Espaço Hortênsia', '5eed0009-0000-4000-8000-000000000004'),
  ('5eed0009-0000-4000-8000-0000000000a3', 'Salão Violeta', '5eed0009-0000-4000-8000-000000000005'),
  ('5eed0009-0000-4000-8000-0000000000a4', 'Salão Camélia', '5eed0009-0000-4000-8000-000000000006'),
  ('5eed0009-0000-4000-8000-0000000000a5', 'Ateliê Orquídea', '5eed0009-0000-4000-8000-000000000007');

insert into public.establishments (
  id, organization_id, slug, name, kind, listed, timezone,
  postal_code, street, street_number, district, city, state, whatsapp_e164, accent_color, tagline
)
values
  ('5eed0009-0000-4000-8000-0000000000e1', '5eed0009-0000-4000-8000-0000000000a1', 'teste-studio-lirio',
    'Studio Lírio', 'studio', false, 'America/Sao_Paulo',
    '86430000', 'Rua Rui Barbosa', '300', 'Centro', 'Santo Antônio da Platina', 'PR', '+5543900000021', '#B63B64', 'Seu momento, sua cor'),
  ('5eed0009-0000-4000-8000-0000000000e2', '5eed0009-0000-4000-8000-0000000000a2', 'teste-espaco-hortensia',
    'Espaço Hortênsia', 'salon', false, 'America/Sao_Paulo',
    '86430000', 'Rua das Hortênsias', '80', 'Vila Maria', 'Santo Antônio da Platina', 'PR', '+5543900000022', '#6B3B52', null),
  ('5eed0009-0000-4000-8000-0000000000e3', '5eed0009-0000-4000-8000-0000000000a3', 'teste-salao-violeta',
    'Salão Violeta', 'salon', false, 'America/Sao_Paulo',
    '86430000', 'Rua Paraná', '12', 'Centro', 'Santo Antônio da Platina', 'PR', '+5543900000023', '#6B3B52', null),
  ('5eed0009-0000-4000-8000-0000000000e4', '5eed0009-0000-4000-8000-0000000000a4', 'teste-salao-camelia',
    'Salão Camélia', 'salon', false, 'America/Sao_Paulo',
    '86430000', 'Rua Bahia', '44', 'Centro', 'Santo Antônio da Platina', 'PR', '+5543900000024', '#6B3B52', null),
  ('5eed0009-0000-4000-8000-0000000000e5', '5eed0009-0000-4000-8000-0000000000a5', 'teste-atelie-orquidea',
    'Ateliê Orquídea', 'studio', false, 'America/Manaus',
    '69005000', 'Rua Saldanha Marinho', '9', 'Centro', 'Manaus', 'AM', '+5592900000025', '#6B3B52', null);

insert into public.establishments_private (establishment_id, document_type, document_number, contact_email)
select e.id, 'cpf', '52998224725', 'contato.' || split_part(e.slug, '-', 3) || '@example.com'
from public.establishments e where e.id::text like '5eed0009-%';

insert into public.memberships (establishment_id, profile_id, role)
values
  ('5eed0009-0000-4000-8000-0000000000e1', '5eed0009-0000-4000-8000-000000000001', 'owner'),
  ('5eed0009-0000-4000-8000-0000000000e1', '5eed0009-0000-4000-8000-000000000002', 'manager'),
  ('5eed0009-0000-4000-8000-0000000000e1', '5eed0009-0000-4000-8000-000000000003', 'professional'),
  ('5eed0009-0000-4000-8000-0000000000e2', '5eed0009-0000-4000-8000-000000000004', 'owner'),
  ('5eed0009-0000-4000-8000-0000000000e2', '5eed0009-0000-4000-8000-000000000003', 'professional'),
  ('5eed0009-0000-4000-8000-0000000000e3', '5eed0009-0000-4000-8000-000000000005', 'owner'),
  ('5eed0009-0000-4000-8000-0000000000e4', '5eed0009-0000-4000-8000-000000000006', 'owner'),
  ('5eed0009-0000-4000-8000-0000000000e5', '5eed0009-0000-4000-8000-000000000007', 'owner');

insert into public.subscriptions (establishment_id, plan_id, assigned_by)
select x.e::uuid, p.id, '5eed0000-0000-4000-8000-000000000005'
from (values
  ('5eed0009-0000-4000-8000-0000000000e1', 'flor'),
  ('5eed0009-0000-4000-8000-0000000000e2', 'flor'),
  ('5eed0009-0000-4000-8000-0000000000e3', 'botao'),
  ('5eed0009-0000-4000-8000-0000000000e4', 'botao'),
  ('5eed0009-0000-4000-8000-0000000000e5', 'botao')
) as x (e, code)
join public.plans p on p.code = x.code;

-- Hours (local time of each salon). Lírio stops for lunch.
insert into public.business_hours (establishment_id, weekday, starts_at, ends_at)
select '5eed0009-0000-4000-8000-0000000000e1'::uuid, d, r.s::time, r.e::time
from generate_series(1, 5) as d, (values ('09:00', '12:00'), ('13:00', '19:00')) as r (s, e)
union all select '5eed0009-0000-4000-8000-0000000000e1', 6, '08:00', '18:00'
union all select '5eed0009-0000-4000-8000-0000000000e2', d, '08:00', '18:00' from generate_series(2, 6) as d
union all select '5eed0009-0000-4000-8000-0000000000e3', d, '09:00', '18:00' from generate_series(1, 6) as d
union all select '5eed0009-0000-4000-8000-0000000000e4', d, '09:00', '18:00' from generate_series(1, 6) as d
union all select '5eed0009-0000-4000-8000-0000000000e5', d, '08:00', '17:00' from generate_series(1, 6) as d;

insert into public.services (
  id, establishment_id, niche_id, service_type_id, name, description, price_mode, price_cents,
  duration_minutes, buffer_after_minutes, position
)
select x.id::uuid, x.e::uuid, t.niche_id, t.id, x.name, x.description, 'fixed', x.price, x.minutes, 0, x.position
from (values
  ('5eed0009-0000-4000-8000-000000000101', '5eed0009-0000-4000-8000-0000000000e1', 'cabelo-corte', 'Corte feminino',
    'Corte com lavagem e finalização.', 9000::bigint, 60, 1),
  ('5eed0009-0000-4000-8000-000000000102', '5eed0009-0000-4000-8000-0000000000e1', 'cabelo-escova', 'Escova modelada',
    null, 7000, 50, 2),
  ('5eed0009-0000-4000-8000-000000000103', '5eed0009-0000-4000-8000-0000000000e1', 'cabelo-coloracao', 'Coloração',
    'Ainda sem profissional.', 15000, 120, 3),
  ('5eed0009-0000-4000-8000-000000000104', '5eed0009-0000-4000-8000-0000000000e1', 'unhas-manicure', 'Manicure',
    null, 4000, 40, 1),
  ('5eed0009-0000-4000-8000-000000000105', '5eed0009-0000-4000-8000-0000000000e1', 'unhas-esmaltacao-em-gel', 'Manicure em gel',
    'Dura até três semanas.', 7000, 60, 2),
  ('5eed0009-0000-4000-8000-000000000201', '5eed0009-0000-4000-8000-0000000000e2', 'unhas-manicure', 'Manicure',
    null, 4500, 40, 1),
  ('5eed0009-0000-4000-8000-000000000202', '5eed0009-0000-4000-8000-0000000000e2', 'sobrancelhas-design', 'Design de sobrancelha',
    null, 5000, 40, 1),
  ('5eed0009-0000-4000-8000-000000000301', '5eed0009-0000-4000-8000-0000000000e3', 'cabelo-corte', 'Corte',
    null, 7000, 45, 1),
  ('5eed0009-0000-4000-8000-000000000501', '5eed0009-0000-4000-8000-0000000000e5', 'unhas-manicure', 'Manicure',
    null, 4000, 40, 1)
) as x (id, e, code, name, description, price, minutes, position)
join public.service_types t on t.code = x.code;

-- The teams. Schedules are born from the hours of each salon.
insert into public.staff_members (id, establishment_id, profile_id, display_name, role_short, role_long, bio, position)
values
  ('5eed0009-0000-4000-8000-00000000f101', '5eed0009-0000-4000-8000-0000000000e1', '5eed0009-0000-4000-8000-000000000001',
    'Lívia', 'Cabeleireira', 'Cabeleireira e colorista', 'Dona do Studio Lírio.', 1),
  ('5eed0009-0000-4000-8000-00000000f102', '5eed0009-0000-4000-8000-0000000000e1', null,
    'Ana', 'Cabeleireira', null, null, 2),
  ('5eed0009-0000-4000-8000-00000000f103', '5eed0009-0000-4000-8000-0000000000e1', '5eed0009-0000-4000-8000-000000000003',
    'Paula', 'Manicure', 'Manicure e nail designer', 'Atendo no Lírio e no Hortênsia.', 3),
  ('5eed0009-0000-4000-8000-00000000f201', '5eed0009-0000-4000-8000-0000000000e2', '5eed0009-0000-4000-8000-000000000004',
    'Helena', 'Designer de sobrancelhas', null, null, 1),
  ('5eed0009-0000-4000-8000-00000000f202', '5eed0009-0000-4000-8000-0000000000e2', '5eed0009-0000-4000-8000-000000000003',
    'Paula', 'Manicure', null, null, 2),
  ('5eed0009-0000-4000-8000-00000000f301', '5eed0009-0000-4000-8000-0000000000e3', '5eed0009-0000-4000-8000-000000000005',
    'Vera', 'Cabeleireira', null, null, 1),
  ('5eed0009-0000-4000-8000-00000000f501', '5eed0009-0000-4000-8000-0000000000e5', '5eed0009-0000-4000-8000-000000000007',
    'Olívia', 'Manicure', null, null, 1);

insert into public.staff_services (establishment_id, staff_member_id, service_id)
select s.establishment_id, x.staff::uuid, x.service::uuid
from (values
  ('5eed0009-0000-4000-8000-00000000f101', '5eed0009-0000-4000-8000-000000000101'),
  ('5eed0009-0000-4000-8000-00000000f102', '5eed0009-0000-4000-8000-000000000101'),
  ('5eed0009-0000-4000-8000-00000000f102', '5eed0009-0000-4000-8000-000000000102'),
  ('5eed0009-0000-4000-8000-00000000f103', '5eed0009-0000-4000-8000-000000000104'),
  ('5eed0009-0000-4000-8000-00000000f103', '5eed0009-0000-4000-8000-000000000105'),
  ('5eed0009-0000-4000-8000-00000000f201', '5eed0009-0000-4000-8000-000000000202'),
  ('5eed0009-0000-4000-8000-00000000f202', '5eed0009-0000-4000-8000-000000000201'),
  ('5eed0009-0000-4000-8000-00000000f301', '5eed0009-0000-4000-8000-000000000301'),
  ('5eed0009-0000-4000-8000-00000000f501', '5eed0009-0000-4000-8000-000000000501')
) as x (staff, service)
join public.staff_members s on s.id = x.staff::uuid;

-- The status cycle, step by step: A, B and Orquídea approved; Violeta
-- suspended; Camélia closed.
update public.establishments set status = 'pending_review' where id::text like '5eed0009-%';
update public.establishments set status = 'approved' where id::text like '5eed0009-%';
update public.establishments set status = 'suspended' where id = '5eed0009-0000-4000-8000-0000000000e3';

-- Times booked in the week at Lírio (Juliana with Paula on D+2 and D+4 at
-- 10h, with Ana on D+3 at 15h; a Sunday moves to Monday), Paula's day off
-- on D+10 and two blocks of hers on D+6 and D+8, from 14h to 15h.
do $$
declare
  v_salon uuid := '5eed0009-0000-4000-8000-0000000000e1';
  v_tz text := 'America/Sao_Paulo';
  v_client uuid;
  v_line record;
  v_service public.services;
  v_day date;
  v_starts timestamptz;
  v_appointment uuid;
begin
  insert into public.clients (establishment_id, profile_id) values (v_salon, '5eed0009-0000-4000-8000-000000000009')
  returning id into v_client;
  for v_line in
    select * from (values
      (2, time '10:00', '5eed0009-0000-4000-8000-00000000f103'::uuid, '5eed0009-0000-4000-8000-000000000105'::uuid),
      (3, time '15:00', '5eed0009-0000-4000-8000-00000000f102'::uuid, '5eed0009-0000-4000-8000-000000000102'::uuid),
      (4, time '10:00', '5eed0009-0000-4000-8000-00000000f103'::uuid, '5eed0009-0000-4000-8000-000000000104'::uuid)
    ) as x (plus, at, staff, service)
  loop
    select * into v_service from public.services where id = v_line.service;
    v_day := private.local_date(now(), v_tz) + v_line.plus;
    while extract(isodow from v_day) = 7 or private.is_closed_day(v_salon, v_day) loop
      v_day := v_day + 1;
    end loop;
    v_starts := private.local_instant(v_day, v_line.at, v_tz);
    v_appointment := gen_random_uuid();
    insert into public.appointments (id, establishment_id, client_id, client_profile_id, starts_at, ends_at,
      total_cents, cancel_notice_hours, late_tolerance_minutes, request_id)
    values (v_appointment, v_salon, v_client, '5eed0009-0000-4000-8000-000000000009', v_starts,
      v_starts + make_interval(mins => v_service.duration_minutes), v_service.price_cents, 24, 15, gen_random_uuid());
    insert into public.appointment_items (establishment_id, appointment_id, position, service_id, service_name,
      price_mode, price_cents, duration_minutes, buffer_after_minutes, staff_member_id, starts_at, ends_at)
    values (v_salon, v_appointment, 1, v_service.id, v_service.name, v_service.price_mode, v_service.price_cents,
      v_service.duration_minutes, v_service.buffer_after_minutes, v_line.staff, v_starts,
      v_starts + make_interval(mins => v_service.duration_minutes));
    perform private.write_appointment_blocks(v_appointment);
  end loop;

  v_day := private.local_date(now(), v_tz) + 10;
  insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, all_day, reason, created_by)
  values (v_salon, '5eed0009-0000-4000-8000-00000000f103', 'day_off', private.local_day_start(v_day, v_tz),
    private.local_day_start(v_day + 1, v_tz), true, 'Consulta médica', '5eed0009-0000-4000-8000-000000000001');
  insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind, note, created_by)
  select v_salon, '5eed0009-0000-4000-8000-00000000f103',
    tstzrange(private.local_instant(private.local_date(now(), v_tz) + d, '14:00', v_tz),
              private.local_instant(private.local_date(now(), v_tz) + d, '15:00', v_tz), '[)'),
    'block', 'Reunião', '5eed0009-0000-4000-8000-000000000001'
  from unnest(array[6, 8]) as d;
end;
$$;

-- Camélia closes last, with nothing ahead.
update public.establishments set status = 'closed' where id = '5eed0009-0000-4000-8000-0000000000e4';

-- ---------------------------------------------------------------------------
-- Spec 008 (Negócios: booking for the client and the client record), at
-- Studio Bela Flor: Dona Cida without an account (six visits with Carla and a
-- time to come booked by the salon, with a note of the salon), Lívia with an
-- account (a visit and a time to come by the app) and a record of paper
-- with her phone (six visits and a time to come: the suggested pair of the
-- merge), and a fit-in out of the schedule. Written as
-- postgres, relative to the day of the reset; never in the cloud.
-- ---------------------------------------------------------------------------

insert into auth.users (
  id, instance_id, aud, role, email, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change_token_new, email_change, email_change_token_current,
  phone_change, phone_change_token, reauthentication_token
)
values
  ('5eed0008-0000-4000-8000-000000000001', '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated', 'livia.local@horelia.test', now(),
    '{"provider": "email", "providers": ["email"]}', '{"full_name": "Lívia Santos"}', now(), now(),
    '', '', '', '', '', '', '', '');
update public.profiles set full_name = 'Lívia Santos', phone_e164 = '+5543999990000'
where id = '5eed0008-0000-4000-8000-000000000001';

do $$
declare
  v_salon uuid := '5eed0000-0000-4000-8000-0000000000e1';
  v_owner uuid := '5eed0000-0000-4000-8000-000000000001';
  v_tz text := 'America/Sao_Paulo';
  v_today date := private.local_date(now(), 'America/Sao_Paulo');
  v_cida uuid := '5eed0008-0000-4000-8000-0000000000c1';
  v_paper uuid := '5eed0008-0000-4000-8000-0000000000c2';
  v_livia uuid;
  v_line record;
  v_service public.services;
  v_day date;
  v_starts timestamptz;
  v_appointment uuid;
begin
  insert into public.clients (id, establishment_id, full_name, phone_e164, created_by, first_booked_at)
  values (v_cida, v_salon, 'Dona Cida', '+5543988887777', v_owner, now() - interval '90 days'),
         (v_paper, v_salon, 'Lívia (caderno)', '+5543999990000', v_owner, now() - interval '60 days');
  insert into public.clients (establishment_id, profile_id, first_booked_at)
  values (v_salon, '5eed0008-0000-4000-8000-000000000001', now() - interval '20 days')
  returning id into v_livia;

  for v_line in
    select * from (values
      -- Dona Cida: six visits with Carla, a time to come booked by the salon
      -- and a fit-in after the schedule.
      (v_cida, -84, time '14:00', '5eed0004-0000-4000-8000-00000000f102'::uuid, '5eed0004-0000-4000-8000-000000000105'::uuid, 'completed', false, 'establishment'),
      (v_cida, -70, time '14:00', '5eed0004-0000-4000-8000-00000000f102'::uuid, '5eed0004-0000-4000-8000-000000000105'::uuid, 'completed', false, 'establishment'),
      (v_cida, -56, time '14:00', '5eed0004-0000-4000-8000-00000000f102'::uuid, '5eed0004-0000-4000-8000-000000000106'::uuid, 'completed', false, 'establishment'),
      (v_cida, -42, time '14:00', '5eed0004-0000-4000-8000-00000000f102'::uuid, '5eed0004-0000-4000-8000-000000000105'::uuid, 'completed', false, 'establishment'),
      (v_cida, -28, time '14:00', '5eed0004-0000-4000-8000-00000000f102'::uuid, '5eed0004-0000-4000-8000-000000000105'::uuid, 'completed', true, 'establishment'),
      (v_cida, -14, time '14:00', '5eed0004-0000-4000-8000-00000000f102'::uuid, '5eed0004-0000-4000-8000-000000000106'::uuid, 'completed', false, 'establishment'),
      (v_cida, 7, time '16:00', '5eed0004-0000-4000-8000-00000000f102'::uuid, '5eed0004-0000-4000-8000-000000000105'::uuid, 'confirmed', false, 'establishment'),
      (v_cida, 9, time '19:30', '5eed0004-0000-4000-8000-00000000f102'::uuid, '5eed0004-0000-4000-8000-000000000105'::uuid, 'confirmed', true, 'establishment'),
      -- Lívia: a visit and a time to come by the app; her record of paper,
      -- six visits and a time to come booked by the salon.
      (v_livia, -10, time '10:00', '5eed0004-0000-4000-8000-00000000f103'::uuid, '5eed0004-0000-4000-8000-000000000101'::uuid, 'completed', false, 'app'),
      (v_livia, 6, time '10:00', '5eed0004-0000-4000-8000-00000000f103'::uuid, '5eed0004-0000-4000-8000-000000000101'::uuid, 'confirmed', false, 'app'),
      (v_paper, -77, time '15:00', '5eed0004-0000-4000-8000-00000000f103'::uuid, '5eed0004-0000-4000-8000-000000000102'::uuid, 'completed', false, 'establishment'),
      (v_paper, -63, time '15:00', '5eed0004-0000-4000-8000-00000000f103'::uuid, '5eed0004-0000-4000-8000-000000000102'::uuid, 'completed', false, 'establishment'),
      (v_paper, -49, time '15:00', '5eed0004-0000-4000-8000-00000000f103'::uuid, '5eed0004-0000-4000-8000-000000000102'::uuid, 'completed', false, 'establishment'),
      (v_paper, -35, time '15:00', '5eed0004-0000-4000-8000-00000000f103'::uuid, '5eed0004-0000-4000-8000-000000000102'::uuid, 'completed', false, 'establishment'),
      (v_paper, -21, time '15:00', '5eed0004-0000-4000-8000-00000000f103'::uuid, '5eed0004-0000-4000-8000-000000000102'::uuid, 'completed', false, 'establishment'),
      (v_paper, -7, time '15:00', '5eed0004-0000-4000-8000-00000000f103'::uuid, '5eed0004-0000-4000-8000-000000000102'::uuid, 'completed', false, 'establishment'),
      (v_paper, 13, time '15:00', '5eed0004-0000-4000-8000-00000000f103'::uuid, '5eed0004-0000-4000-8000-000000000102'::uuid, 'confirmed', false, 'establishment')
    ) as x (client, plus, at, staff, service, status, fit_in, source)
  loop
    select * into v_service from public.services where id = v_line.service;
    v_day := v_today + v_line.plus;
    -- Weekdays only (Saturday closes at 14h, Sunday is closed), and never on
    -- a closed day (the Christmas closure, holidays): the seed runs on any date.
    -- The staff's own time off (the fixed vacation above) counts too.
    while extract(isodow from v_day) in (6, 7) or private.is_closed_day(v_salon, v_day) or exists (
      select 1 from public.agenda_blocks b
      where b.agenda_owner_id = private.agenda_owner_of(v_line.staff)
        and b.period && tstzrange(private.local_instant(v_day, v_line.at, v_tz),
          private.local_instant(v_day, v_line.at, v_tz)
            + make_interval(mins => v_service.duration_minutes + coalesce(v_service.buffer_after_minutes, 0)))
    ) loop
      v_day := v_day + 1;
    end loop;
    v_starts := private.local_instant(v_day, v_line.at, v_tz);
    v_appointment := gen_random_uuid();
    insert into public.appointments (id, establishment_id, client_id, client_profile_id, source, booked_by, fit_in, staff_note,
      starts_at, ends_at, total_cents, cancel_notice_hours, late_tolerance_minutes, request_id)
    values (v_appointment, v_salon, v_line.client,
      case when v_line.client = v_livia then '5eed0008-0000-4000-8000-000000000001'::uuid end,
      v_line.source::public.appointment_source, case when v_line.source = 'establishment' then v_owner end, v_line.fit_in,
      case when v_line.plus = 7 then 'Prefere esmalte claro' end,
      v_starts, v_starts + make_interval(mins => v_service.duration_minutes), v_service.price_cents, 24, 15, gen_random_uuid());
    insert into public.appointment_items (establishment_id, appointment_id, position, service_id, service_name,
      price_mode, price_cents, duration_minutes, buffer_after_minutes, staff_member_id, starts_at, ends_at)
    values (v_salon, v_appointment, 1, v_service.id, v_service.name, v_service.price_mode, v_service.price_cents,
      v_service.duration_minutes, v_service.buffer_after_minutes, v_line.staff, v_starts,
      v_starts + make_interval(mins => v_service.duration_minutes));
    perform private.write_appointment_blocks(v_appointment);
    if v_line.status <> 'confirmed' then
      update public.appointments set status = v_line.status::public.appointment_status, closed_at = v_starts + interval '1 hour'
      where id = v_appointment;
    end if;
  end loop;

  insert into public.client_notes (client_id, establishment_id, body, updated_by)
  values (v_cida, v_salon, 'Prefere esmalte claro e horário de manhã.', v_owner);
end;
$$;

-- ---------------------------------------------------------------------------
-- Spec 010 (Negócios: first steps, team access and the panel on the web):
-- a draft opened by Horélia with no owner and the invitation of the owner
-- for the person of the tests (dona.nova@horelia.test, who signs in with the
-- e-mail code in Mailpit and accepts it); at Salão Jasmim (no contract
-- fixture reads it), Júlia in the management (julia.acesso@horelia.test) and
-- Carla linked to the record of Pri (carla.acesso@horelia.test), and an
-- invitation that expired; a test
-- version of the terms of the establishment, only here (the cloud has none
-- until the lawyer's text); the switches of the second step stay off (M5).
-- Written as postgres; the e-mails go to the queue as in the app.
-- ---------------------------------------------------------------------------

insert into auth.users (
  id, instance_id, aud, role, email, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change_token_new, email_change, email_change_token_current,
  phone_change, phone_change_token, reauthentication_token
)
select x.id::uuid, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', x.email, now(),
  '{"provider": "email", "providers": ["email"]}', jsonb_build_object('full_name', x.name), now(), now(),
  '', '', '', '', '', '', '', ''
from (values
  ('5eed0010-0000-4000-8000-000000000001', 'julia.acesso@horelia.test', 'Júlia Lima'),
  ('5eed0010-0000-4000-8000-000000000002', 'carla.acesso@horelia.test', 'Carla Dias')
) as x (id, email, name);

-- The draft of Horélia, with no owner, and the invitation of the owner.
insert into public.organizations (id, name, owner_profile_id)
values ('5eed0010-0000-4000-8000-0000000000a1', 'Studio Primavera', null);
insert into public.establishments (id, organization_id, slug, name, kind, listed)
values ('5eed0010-0000-4000-8000-0000000000e1', '5eed0010-0000-4000-8000-0000000000a1',
  'teste-studio-primavera', 'Studio Primavera', 'studio', false);
insert into public.establishments_private (establishment_id) values ('5eed0010-0000-4000-8000-0000000000e1');
select private.invite_owner('5eed0010-0000-4000-8000-0000000000e1', 'dona.nova@horelia.test', '5eed0000-0000-4000-8000-000000000005');

-- Salão Jasmim: Júlia in the management, Carla with the record of Pri, and
-- an invitation that expired.
insert into public.memberships (establishment_id, profile_id, role)
values
  ('5eed0000-0000-4000-8000-0000000000e4', '5eed0010-0000-4000-8000-000000000001', 'manager'),
  ('5eed0000-0000-4000-8000-0000000000e4', '5eed0010-0000-4000-8000-000000000002', 'professional');
update public.staff_members set profile_id = '5eed0010-0000-4000-8000-000000000002'
where id = '5eed0004-0000-4000-8000-00000000f402';
insert into public.invitations (establishment_id, role, email, invited_by, expires_at, created_at)
values ('5eed0000-0000-4000-8000-0000000000e4', 'manager', 'vencida.local@horelia.test',
  '5eed0000-0000-4000-8000-000000000004', now() - interval '2 days', now() - interval '9 days');

-- The test version of the terms of the establishment (local only).
insert into private.legal_document_versions (kind, version, published_at, change_summary)
values ('establishment_terms', '2026-12-teste', now(), 'Versão de teste da pilha local.');
