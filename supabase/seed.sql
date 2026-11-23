-- Development data for the local database (`supabase db reset`).
-- Fictional establishments, services and people only, never real data.
-- Each feature adds what it needs here, after its migration.
-- The cloud project never gets this file (the CI pushes without the seed).

-- ---------------------------------------------------------------------------
-- Spec 001 (tenancy): four establishments in Santo Antônio da Platina, with
-- the names of the demonstration screens (specs/001-tenancy/data-model.md):
-- approved and listed, approved out of the search, in review, and a home
-- service approved and listed (to see the reduced public read, Q2).
-- The owners' accounts have no password nor provider: nobody signs in with
-- them. The documents are the public examples of the validators' tests.
-- ---------------------------------------------------------------------------

insert into auth.users (
  id, instance_id, aud, role, email, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at
)
values
  ('5eed0000-0000-4000-8000-000000000001', '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated', 'dona.belaflor@exemplo.com', now(),
    '{"provider": "email", "providers": ["email"]}', '{"full_name": "Marina Alves"}', now(), now()),
  ('5eed0000-0000-4000-8000-000000000002', '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated', 'dona.dalia@exemplo.com', now(),
    '{"provider": "email", "providers": ["email"]}', '{"full_name": "Dália Rocha"}', now(), now()),
  ('5eed0000-0000-4000-8000-000000000003', '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated', 'dona.iris@exemplo.com', now(),
    '{"provider": "email", "providers": ["email"]}', '{"full_name": "Íris Campos"}', now(), now()),
  ('5eed0000-0000-4000-8000-000000000004', '00000000-0000-0000-0000-000000000000',
    'authenticated', 'authenticated', 'dona.jasmim@exemplo.com', now(),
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
    'studio-bela-flor', 'Studio Bela Flor', 'studio', true,
    '86430000', 'Rua Rui Barbosa', '120', 'Sala 2', 'Centro', 'Santo Antônio da Platina', 'PR',
    -23.2930, -50.0795, '+5543991110001', '#B63B64', 'Beleza no seu tempo'),
  ('5eed0000-0000-4000-8000-0000000000e2', '5eed0000-0000-4000-8000-0000000000a2',
    'espaco-dalia', 'Espaço Dália', 'home_service', true,
    '86430000', 'Rua das Hortênsias', '45', null, 'Vila Maria', 'Santo Antônio da Platina', 'PR',
    -23.290512, -50.069044, '+5543991110002', '#6B3B52', 'Cuidado que vai até você'),
  ('5eed0000-0000-4000-8000-0000000000e3', '5eed0000-0000-4000-8000-0000000000a3',
    'atelie-iris', 'Ateliê Íris', 'studio', false,
    '86430000', 'Avenida Oliveira Motta', '800', null, 'Centro', 'Santo Antônio da Platina', 'PR',
    -23.2915, -50.0930, '+5543991110003', null, null),
  ('5eed0000-0000-4000-8000-0000000000e4', '5eed0000-0000-4000-8000-0000000000a4',
    'salao-jasmim', 'Salão Jasmim', 'salon', true,
    '86430000', 'Rua Marechal Deodoro', '15', null, 'Centro', 'Santo Antônio da Platina', 'PR',
    -23.2948, -50.0811, '+5543991110004', null, null);

insert into public.establishments_private (establishment_id, document_type, document_number, contact_email)
values
  ('5eed0000-0000-4000-8000-0000000000e1', 'cnpj', '11222333000181', 'contato.belaflor@exemplo.com'),
  ('5eed0000-0000-4000-8000-0000000000e2', 'cpf', '52998224725', 'contato.dalia@exemplo.com'),
  ('5eed0000-0000-4000-8000-0000000000e3', 'cnpj', '12ABC34501DE35', 'contato.iris@exemplo.com'),
  ('5eed0000-0000-4000-8000-0000000000e4', 'cpf', '10000000108', 'contato.jasmim@exemplo.com');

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
