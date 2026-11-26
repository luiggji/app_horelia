-- Spec 004 (catalog and team), migration C1: the catalog types, the text
-- fold of the search and the Horélia taxonomy (niches and service types),
-- with the list the owner approved (data-model.md, Q2b). FR-001 to FR-003,
-- US-029; research R1, R5.

-- ---------------------------------------------------------------------------
-- Types (data-model.md, "Tipos enumerados")
-- ---------------------------------------------------------------------------

create type public.price_mode as enum ('fixed', 'from', 'on_evaluation');
create type public.service_status as enum ('active', 'paused', 'deleted');
create type public.time_off_kind as enum ('day_off', 'vacation', 'block', 'other');
create type public.photo_kind as enum ('logo', 'cover', 'gallery', 'service', 'staff', 'portfolio');
-- kids_area and private_room: owner's decision of 26/11/2026 (no search filter).
create type public.amenity as enum ('wifi', 'coffee', 'parking', 'accessible', 'kids_area', 'private_room');
create type public.payment_method as enum ('pix', 'card', 'cash');

-- ---------------------------------------------------------------------------
-- Internal helpers (no EXECUTE for the API roles)
-- ---------------------------------------------------------------------------

-- Lower case without accents, with single spaces: what the search compares
-- and what the indexes keep. Immutable (fixed dictionary), so it can index.
create function private.search_fold(p_value text)
returns text
language sql
immutable
parallel safe
set search_path = ''
as $$
  select nullif(
    btrim(regexp_replace(
      lower(extensions.unaccent('extensions.unaccent'::regdictionary, coalesce(p_value, ''))),
      '\s+', ' ', 'g'
    )),
    ''
  );
$$;

-- The searchable text of a service type: its name and synonyms, folded.
create function private.service_type_search_text(p_name text, p_synonyms text[])
returns text
language sql
immutable
parallel safe
set search_path = ''
as $$
  select private.search_fold(
    coalesce(p_name, '') || ' ' || coalesce(
      (select string_agg(s, ' ') from unnest(p_synonyms) as s), ''
    )
  );
$$;

-- A free text field of the catalog: trimmed, empty becomes null, and longer
-- than the limit raises text_too_long with the field in the detail.
create function private.clean_text(p_value text, p_max int, p_field text)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_value text := nullif(btrim(p_value), '');
begin
  if char_length(v_value) > p_max then
    raise exception 'text_too_long' using detail = p_field;
  end if;
  return v_value;
end;
$$;

-- Search text: folded words only (letters and digits), so a word boundary is
-- a space.
create function private.search_doc(p_value text)
returns text
language sql
immutable
parallel safe
set search_path = ''
as $$
  select nullif(btrim(regexp_replace(coalesce(private.search_fold(p_value), ''), '[^a-z0-9]+', ' ', 'g')), '');
$$;

-- Harmonization and injectables are out of Horélia (FR-001), whatever the
-- spelling: the search finds nothing for them, and no service, variant,
-- add-on, professional's profile or salon's name, description and phrase is saved
-- with them (vetoed_term; security review, finding 6; re-check, finding D).
-- Moderation stays the backstop.
--
-- The text the veto reads: lower case without accents; the digits and
-- signs that stand for letters read as letters (b0t0x); the signs inside a
-- word dropped (b.o.t.o.x, bo-tox); any other sign a space; letters spelt
-- one by one joined (b o t o x); and a repeated letter read once
-- (preeenchimento, bottox), so the terms below are written that way too.
create function private.veto_fold(p_value text)
returns text
language sql
immutable
parallel safe
set search_path = ''
as $$
  select nullif(btrim(
    regexp_replace(
      regexp_replace(
        regexp_replace(
          regexp_replace(
            translate(
              lower(extensions.unaccent('extensions.unaccent'::regdictionary, coalesce(p_value, ''))),
              '01345@$7', 'oieasast'
            ),
            '([a-z])[._*''`^~|-]+(?=[a-z])', '\1', 'g'
          ),
          '[^a-z]+', ' ', 'g'
        ),
        '\m([a-z]) (?=[a-z]\M)', '\1', 'g'
      ),
      '([a-z])\1+', '\1', 'g'
    )
  ), '');
$$;

-- Whether two words are at most one letter apart: one letter more, less,
-- swapped for another or traded with its neighbor.
create function private.within_one_edit(p_a text, p_b text)
returns boolean
language plpgsql
immutable
parallel safe
set search_path = ''
as $$
declare
  v_la int := char_length(p_a);
  v_lb int := char_length(p_b);
  v_i int := 1;
begin
  if p_a is null or p_b is null or abs(v_la - v_lb) > 1 then
    return false;
  end if;
  while v_i <= least(v_la, v_lb) and substr(p_a, v_i, 1) = substr(p_b, v_i, 1) loop
    v_i := v_i + 1;
  end loop;
  if v_i > least(v_la, v_lb) then
    return true;
  end if;
  if v_la = v_lb then
    return substr(p_a, v_i + 1) = substr(p_b, v_i + 1)
      or (substr(p_a, v_i, 1) = substr(p_b, v_i + 1, 1)
        and substr(p_a, v_i + 1, 1) = substr(p_b, v_i, 1)
        and substr(p_a, v_i + 2) = substr(p_b, v_i + 2));
  elsif v_la > v_lb then
    return substr(p_a, v_i + 1) = substr(p_b, v_i);
  end if;
  return substr(p_a, v_i) = substr(p_b, v_i + 1);
end;
$$;

-- The vetoed terms of data-model.md (harmonização, botox, preenchimento,
-- toxina, botulínica, bioestimulador, fios de PDO, lipo enzimática,
-- intradermoterapia, enzimas, PMMA, skinbooster) inside any word, and,
-- conservatively, a word of eight letters or more one letter away from the
-- long ones (hamonizacao, armonização, preenchimeto, botulinca). "botox
-- capilar" is a hair treatment of the approved list. Harmonization is the
-- noun only: "harmoniza com o rosto" is how visagismo talks, and the verb
-- passes.
--
-- "Preenchimento de sobrancelha(s)" is brow design with henna or pencil
-- (owner's decision of 26/11/2026): the fill word, one letter off or not,
-- followed by a brow word (sobrancelha, sombrancelha...), with or without
-- "de", "da", "das", "na", "nas" or "em" between them, passes. A text that
-- also names lips or the face (labial, lábios, boca, facial, face, rosto,
-- bigode chinês, malar, mandíbula, queixo, olheiras, nariz) keeps every
-- "preenchimento" refused, and so does "preenchimento" on its own.
create function private.is_vetoed_text(p_value text)
returns boolean
language plpgsql
immutable
parallel safe
set search_path = ''
as $$
declare
  v_doc text := btrim(regexp_replace(coalesce(private.veto_fold(p_value), ''), 'botox ?capilar', ' ', 'g'));
  v_words text[];
  v_kept text := '';
  v_i int := 1;
  v_j int;
begin
  if v_doc = '' then
    return false;
  end if;

  if v_doc !~ '\m(labial|labiais|labios?|boca|facial|faciais|face|rosto|bigode|malar|mandibula|queixo|olheiras?|nariz)\M' then
    v_words := regexp_split_to_array(v_doc, ' ');
    while v_i <= cardinality(v_words) loop
      if v_words[v_i] ~ 'prenchiment'
        or private.within_one_edit(v_words[v_i], 'prenchimento')
        or private.within_one_edit(v_words[v_i], 'prenchimentos') then
        v_j := v_i + 1;
        if v_words[v_j] in ('de', 'da', 'das', 'na', 'nas', 'em') then
          v_j := v_j + 1;
        end if;
        if private.within_one_edit(v_words[v_j], 'sobrancelha')
          or private.within_one_edit(v_words[v_j], 'sobrancelhas') then
          v_i := v_j + 1;
          continue;
        end if;
      end if;
      v_kept := v_kept || ' ' || v_words[v_i];
      v_i := v_i + 1;
    end loop;
    v_doc := btrim(v_kept);
  end if;

  return v_doc ~ '(harmoni[sz]ac|botox|boto[ck]s|prenchiment|toxina|botulinic|bioestimulador|\mpdo\M|lipo ?enzimatica|intradermoterapia|\menzimas?\M|\mpma\M|skin ?boster)'
    or exists (
      select 1
      from regexp_split_to_table(v_doc, ' ') as w (word)
      join unnest(array[
        'harmonizacao', 'harmonizacoes', 'prenchimento', 'prenchimentos', 'bioestimulador',
        'bioestimuladores', 'intradermoterapia', 'lipoenzimatica', 'skinboster', 'botulinica'
      ]) as t (term)
        on char_length(w.word) >= 8 and abs(char_length(w.word) - char_length(t.term)) <= 1
      where private.within_one_edit(w.word, t.term)
    );
end;
$$;

-- ---------------------------------------------------------------------------
-- niches and service_types: platform data, no establishment_id. Any
-- signed-in person reads them; only the admin writes, through functions.
-- ---------------------------------------------------------------------------

create table public.niches (
  id uuid primary key default gen_random_uuid(),
  code text not null,
  name text not null,
  image_path text,
  position int not null,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint niches_code_key unique (code),
  constraint niches_code_format check (code ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  constraint niches_name_length check (char_length(name) between 2 and 60),
  constraint niches_image_path_format check (image_path ~ '^niches/[a-z0-9-]+\.jpg$')
);

comment on table public.niches is
  'Horélia niches (spec 004, US-029). Platform data; the code is the Niche.id of the app.';

create table public.service_types (
  id uuid primary key default gen_random_uuid(),
  niche_id uuid not null references public.niches (id),
  code text not null,
  name text not null,
  synonyms text[] not null default '{}',
  is_other boolean not null default false,
  position int not null,
  active boolean not null default true,
  search_text text generated always as (private.service_type_search_text(name, synonyms)) stored,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- Target of the composite key of services: the type is always of the niche.
  constraint service_types_id_niche_key unique (id, niche_id),
  constraint service_types_code_key unique (code),
  constraint service_types_code_format check (code ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  constraint service_types_name_length check (char_length(name) between 2 and 60)
);

comment on table public.service_types is
  'Horélia service types of each niche (spec 004, US-029). Platform data.';

create unique index service_types_niche_name_key
  on public.service_types (niche_id, private.search_fold(name));
-- Exactly one "Outro" per niche: at most one here, and the load and the
-- admin functions keep at least one.
create unique index service_types_one_other_key
  on public.service_types (niche_id) where is_other;
create index service_types_niche_position_idx on public.service_types (niche_id, position);
create index service_types_search_text_trgm_idx
  on public.service_types using gin (search_text extensions.gin_trgm_ops);

create trigger niches_set_updated_at
  before update on public.niches
  for each row execute function private.set_updated_at();

create trigger service_types_set_updated_at
  before update on public.service_types
  for each row execute function private.set_updated_at();

alter table public.niches enable row level security;

create policy niches_select_signed_in on public.niches
  for select to authenticated
  using (true);

grant select on public.niches to authenticated;

alter table public.service_types enable row level security;

create policy service_types_select_signed_in on public.service_types
  for select to authenticated
  using (true);

grant select on public.service_types to authenticated;

-- ---------------------------------------------------------------------------
-- Initial load (data-model.md, "Lista inicial (Q2b)"), approved by the owner
-- on 24/11/2026. Harmonization and injectables exist nowhere (FR-001).
-- ---------------------------------------------------------------------------

insert into public.niches (code, name, position)
values
  ('cabelo', 'Cabelo', 1),
  ('unhas', 'Unhas', 2),
  ('cilios', 'Cílios', 3),
  ('sobrancelhas', 'Sobrancelhas', 4),
  ('maquiagem', 'Maquiagem', 5),
  ('trancas', 'Tranças e penteados afro', 6),
  ('depilacao', 'Depilação (cera e linha)', 7),
  ('depilacao-laser', 'Depilação a laser', 8),
  ('estetica-facial', 'Estética facial', 9),
  ('estetica-corporal', 'Estética corporal', 10),
  ('massagem', 'Massagem e spa', 11),
  ('podologia', 'Podologia', 12),
  ('micropigmentacao', 'Micropigmentação', 13),
  ('bronzeamento', 'Bronzeamento', 14),
  ('visagismo', 'Consultoria de imagem e visagismo', 15);

with t (niche_code, position, name, synonyms) as (
  values
    ('cabelo', 1, 'Corte', array['corte feminino', 'cortar', 'aparar', 'franja']),
    ('cabelo', 2, 'Corte infantil', '{}'::text[]),
    ('cabelo', 3, 'Corte masculino', '{}'),
    ('cabelo', 4, 'Escova', array['escova modelada', 'escova lisa', 'brushing']),
    ('cabelo', 5, 'Coloração', array['tintura', 'pintar', 'retoque de raiz', 'cor']),
    ('cabelo', 6, 'Mechas e luzes', array['luzes', 'mechas', 'balayage', 'ombré', 'morena iluminada', 'reflexo']),
    ('cabelo', 7, 'Progressiva e alisamento', array['progressiva', 'escova progressiva', 'alisamento', 'selagem', 'botox capilar']),
    ('cabelo', 8, 'Hidratação e tratamento', array['hidratação', 'nutrição', 'reconstrução', 'cronograma capilar', 'cauterização']),
    ('cabelo', 9, 'Cachos e crespos', array['definição', 'fitagem', 'corte para cachos', 'day after']),
    ('cabelo', 10, 'Penteado', array['penteado de festa', 'coque', 'penteado de noiva']),
    ('cabelo', 11, 'Mega hair e extensão', array['mega hair', 'aplique', 'alongamento capilar']),
    ('cabelo', 12, 'Outro', '{}'),
    ('unhas', 1, 'Manicure', array['mão', 'fazer as unhas']),
    ('unhas', 2, 'Pedicure', array['pé']),
    ('unhas', 3, 'Pé e mão', array['manicure e pedicure']),
    ('unhas', 4, 'Esmaltação em gel', array['esmalte em gel', 'semipermanente']),
    ('unhas', 5, 'Alongamento', array['unha de gel', 'fibra de vidro', 'acrílico', 'polygel', 'postiça']),
    ('unhas', 6, 'Manutenção de alongamento', '{}'),
    ('unhas', 7, 'Blindagem', array['banho de gel']),
    ('unhas', 8, 'Nail art', array['decoração', 'unha decorada']),
    ('unhas', 9, 'Spa dos pés', array['plástica dos pés']),
    ('unhas', 10, 'Remoção de gel ou alongamento', '{}'),
    ('unhas', 11, 'Outro', '{}'),
    ('cilios', 1, 'Extensão fio a fio', array['clássico']),
    ('cilios', 2, 'Volume', array['volume brasileiro', 'russo', 'híbrido', 'mega volume']),
    ('cilios', 3, 'Manutenção de extensão', '{}'),
    ('cilios', 4, 'Lash lifting', array['lifting', 'permanente de cílios']),
    ('cilios', 5, 'Tintura de cílios', '{}'),
    ('cilios', 6, 'Remoção de extensão', '{}'),
    ('cilios', 7, 'Outro', '{}'),
    ('sobrancelhas', 1, 'Design', array['design de sobrancelha', 'modelagem']),
    ('sobrancelhas', 2, 'Design com henna', array['henna']),
    ('sobrancelhas', 3, 'Design com linha', array['linha', 'egípcia']),
    ('sobrancelhas', 4, 'Tintura de sobrancelha', '{}'),
    ('sobrancelhas', 5, 'Brow lamination', array['laminação']),
    ('sobrancelhas', 6, 'Outro', '{}'),
    ('maquiagem', 1, 'Maquiagem social', array['make', 'festa', 'formatura', 'madrinha']),
    ('maquiagem', 2, 'Maquiagem de noiva', array['noiva']),
    ('maquiagem', 3, 'Automaquiagem', array['aula', 'curso']),
    ('maquiagem', 4, 'Maquiagem artística', '{}'),
    ('maquiagem', 5, 'Outro', '{}'),
    ('trancas', 1, 'Box braids', array['tranças box']),
    ('trancas', 2, 'Nagô', array['trança raiz', 'cornrows']),
    ('trancas', 3, 'Twist', array['senegalese']),
    ('trancas', 4, 'Fulani', '{}'),
    ('trancas', 5, 'Crochet braids', array['crochê']),
    ('trancas', 6, 'Dreads', array['locs', 'dreadlocks']),
    ('trancas', 7, 'Manutenção de tranças ou dreads', '{}'),
    ('trancas', 8, 'Remoção de tranças', '{}'),
    ('trancas', 9, 'Outro', '{}'),
    ('depilacao', 1, 'Pernas', array['perna inteira', 'meia perna']),
    ('depilacao', 2, 'Virilha', array['cavada', 'completa', 'simples']),
    ('depilacao', 3, 'Axilas', array['axila']),
    ('depilacao', 4, 'Buço', '{}'),
    ('depilacao', 5, 'Rosto', array['facial', 'linha']),
    ('depilacao', 6, 'Braços', '{}'),
    ('depilacao', 7, 'Abdômen e costas', '{}'),
    ('depilacao', 8, 'Pacote corpo', '{}'),
    ('depilacao', 9, 'Outro', '{}'),
    ('depilacao-laser', 1, 'Laser axilas', '{}'),
    ('depilacao-laser', 2, 'Laser virilha', '{}'),
    ('depilacao-laser', 3, 'Laser pernas', '{}'),
    ('depilacao-laser', 4, 'Laser rosto', array['buço', 'queixo']),
    ('depilacao-laser', 5, 'Laser corpo inteiro', '{}'),
    ('depilacao-laser', 6, 'Avaliação para laser', '{}'),
    ('depilacao-laser', 7, 'Outro', '{}'),
    ('estetica-facial', 1, 'Limpeza de pele', array['limpeza', 'extração']),
    ('estetica-facial', 2, 'Peeling', array['químico', 'de diamante', 'microdermoabrasão']),
    ('estetica-facial', 3, 'Hidratação facial', '{}'),
    ('estetica-facial', 4, 'Microagulhamento', '{}'),
    ('estetica-facial', 5, 'Radiofrequência facial', '{}'),
    ('estetica-facial', 6, 'Tratamento de acne', '{}'),
    ('estetica-facial', 7, 'Tratamento de manchas', array['clareamento']),
    ('estetica-facial', 8, 'Revitalização facial', array['skincare', 'glow']),
    ('estetica-facial', 9, 'Drenagem facial', '{}'),
    ('estetica-facial', 10, 'Outro', '{}'),
    ('estetica-corporal', 1, 'Drenagem linfática', array['drenagem']),
    ('estetica-corporal', 2, 'Massagem modeladora', array['redutora']),
    ('estetica-corporal', 3, 'Radiofrequência corporal', '{}'),
    ('estetica-corporal', 4, 'Lipocavitação', array['ultrassom']),
    ('estetica-corporal', 5, 'Criolipólise', '{}'),
    ('estetica-corporal', 6, 'Tratamento de celulite', '{}'),
    ('estetica-corporal', 7, 'Tratamento de estrias', '{}'),
    ('estetica-corporal', 8, 'Pós-operatório', array['drenagem pós-operatória']),
    ('estetica-corporal', 9, 'Outro', '{}'),
    ('massagem', 1, 'Massagem relaxante', array['relaxante']),
    ('massagem', 2, 'Massagem terapêutica', array['desportiva', 'terapêutica']),
    ('massagem', 3, 'Quick massage', array['massagem rápida']),
    ('massagem', 4, 'Pedras quentes', '{}'),
    ('massagem', 5, 'Reflexologia', array['podal']),
    ('massagem', 6, 'Shiatsu', '{}'),
    ('massagem', 7, 'Massagem para gestantes', array['gestante']),
    ('massagem', 8, 'Ventosaterapia', array['ventosa']),
    ('massagem', 9, 'Day spa', array['spa']),
    ('massagem', 10, 'Outro', '{}'),
    ('podologia', 1, 'Podologia', array['consulta', 'podóloga']),
    ('podologia', 2, 'Unha encravada', '{}'),
    ('podologia', 3, 'Calos e calosidades', '{}'),
    ('podologia', 4, 'Micose de unha', array['onicomicose']),
    ('podologia', 5, 'Órtese de unha', '{}'),
    ('podologia', 6, 'Outro', '{}'),
    ('micropigmentacao', 1, 'Sobrancelha fio a fio', array['microblading', 'nanoblading']),
    ('micropigmentacao', 2, 'Sobrancelha shadow', array['powder brows', 'esfumado']),
    ('micropigmentacao', 3, 'Lábios', array['labial', 'revitalização labial']),
    ('micropigmentacao', 4, 'Delineado', array['eyeliner', 'olhos']),
    ('micropigmentacao', 5, 'Retoque de micropigmentação', '{}'),
    ('micropigmentacao', 6, 'Remoção de micropigmentação', '{}'),
    ('micropigmentacao', 7, 'Outro', '{}'),
    ('bronzeamento', 1, 'Bronze natural', array['fita', 'marquinha', 'sol']),
    ('bronzeamento', 2, 'Bronze a jato', array['spray']),
    ('bronzeamento', 3, 'Esfoliação pré-bronze', '{}'),
    ('bronzeamento', 4, 'Outro', '{}'),
    ('visagismo', 1, 'Visagismo', array['corte visagista']),
    ('visagismo', 2, 'Consultoria de imagem', '{}'),
    ('visagismo', 3, 'Coloração pessoal', array['cartela de cores', 'análise de cor']),
    ('visagismo', 4, 'Consultoria de estilo', array['closet', 'guarda-roupa']),
    ('visagismo', 5, 'Personal shopper', '{}'),
    ('visagismo', 6, 'Outro', '{}')
)
insert into public.service_types (niche_id, code, name, synonyms, is_other, position)
select n.id, t.niche_code || '-' || private.slugify(t.name), t.name, t.synonyms, t.name = 'Outro', t.position
from t
join public.niches n on n.code = t.niche_code;

-- ---------------------------------------------------------------------------
-- Admin functions for the taxonomy (contracts/rpc.md, "Admin: taxonomia").
-- No audit: platform data, no personal data, only the admin changes it.
-- ---------------------------------------------------------------------------

create function private.require_platform_admin()
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if (select auth.uid()) is null or not private.is_platform_admin() then
    raise exception 'forbidden' using errcode = '42501';
  end if;
end;
$$;

-- Creates a niche (code from the field or from the name) or changes the
-- name, image and order of one. Returns its id.
create function public.admin_save_niche(p_niche jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid := nullif(p_niche ->> 'id', '')::uuid;
  v_name text := btrim(p_niche ->> 'name');
  v_code text;
  v_position int := (p_niche ->> 'position')::int;
  v_image text := nullif(btrim(p_niche ->> 'image_path'), '');
begin
  perform private.require_platform_admin();
  if v_name is null or char_length(v_name) not between 2 and 60 then
    raise exception 'invalid_name';
  end if;
  if v_image is not null and v_image !~ '^niches/[a-z0-9-]+\.jpg$' then
    raise exception 'invalid_media_path';
  end if;

  if v_id is not null and exists (select 1 from public.niches n where n.id = v_id) then
    update public.niches
    set name = v_name,
      image_path = case when p_niche ? 'image_path' then v_image else image_path end,
      position = coalesce(v_position, position)
    where id = v_id;
    return v_id;
  end if;

  v_code := private.slugify(coalesce(nullif(btrim(p_niche ->> 'code'), ''), v_name));
  if v_code is null or v_code !~ '^[a-z0-9]+(-[a-z0-9]+)*$' then
    raise exception 'invalid_name';
  end if;
  if exists (select 1 from public.niches n where n.code = v_code) then
    raise exception 'already_exists';
  end if;

  insert into public.niches (id, code, name, image_path, position)
  values (
    coalesce(v_id, gen_random_uuid()), v_code, v_name, v_image,
    coalesce(v_position, (select coalesce(max(n.position), 0) + 1 from public.niches n))
  )
  returning id into v_id;
  -- Every niche ends with "Outro" (Q2b).
  insert into public.service_types (niche_id, code, name, is_other, position)
  values (v_id, v_code || '-outro', 'Outro', true, 1000);
  return v_id;
end;
$$;

-- Creates or changes a service type: name, synonyms, order and, when no
-- service uses it, the niche. Returns its id.
create function public.admin_save_service_type(p_type jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid := nullif(p_type ->> 'id', '')::uuid;
  v_name text := btrim(p_type ->> 'name');
  v_niche uuid;
  v_niche_code text;
  v_synonyms text[];
  v_position int := (p_type ->> 'position')::int;
  v_current public.service_types;
begin
  perform private.require_platform_admin();
  if v_name is null or char_length(v_name) not between 2 and 60 then
    raise exception 'invalid_name';
  end if;

  select n.id, n.code into v_niche, v_niche_code
  from public.niches n
  where n.id = nullif(p_type ->> 'niche_id', '')::uuid
    or n.code = nullif(p_type ->> 'niche_code', '');
  select array_agg(btrim(s)) filter (where nullif(btrim(s), '') is not null)
  into v_synonyms
  from jsonb_array_elements_text(coalesce(p_type -> 'synonyms', '[]'::jsonb)) as s;
  v_synonyms := coalesce(v_synonyms, '{}');

  if v_id is not null then
    select * into v_current from public.service_types t where t.id = v_id;
  end if;

  if v_current.id is null then
    if v_niche is null then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
    if exists (
      select 1 from public.service_types t
      where t.niche_id = v_niche and private.search_fold(t.name) = private.search_fold(v_name)
    ) then
      raise exception 'already_exists';
    end if;
    insert into public.service_types (id, niche_id, code, name, synonyms, position)
    values (
      coalesce(v_id, gen_random_uuid()), v_niche, v_niche_code || '-' || private.slugify(v_name),
      v_name, v_synonyms,
      coalesce(v_position, (
        select coalesce(max(t.position), 0) + 1 from public.service_types t
        where t.niche_id = v_niche and not t.is_other
      ))
    )
    returning id into v_id;
    return v_id;
  end if;

  if v_current.is_other and v_name <> v_current.name then
    raise exception 'service_type_required';
  end if;
  if exists (
    select 1 from public.service_types t
    where t.niche_id = coalesce(v_niche, v_current.niche_id)
      and t.id <> v_id
      and private.search_fold(t.name) = private.search_fold(v_name)
  ) then
    raise exception 'already_exists';
  end if;
  begin
    update public.service_types
    set name = v_name,
      synonyms = case when p_type ? 'synonyms' then v_synonyms else synonyms end,
      position = coalesce(v_position, position),
      niche_id = coalesce(v_niche, niche_id)
    where id = v_id;
  exception
    -- Services point at (type, niche): a type in use keeps its niche.
    when foreign_key_violation then
      raise exception 'service_type_in_use';
  end;
  return v_id;
end;
$$;

-- Deactivates or reactivates a type. A deactivated type leaves the lists of
-- choice and blocks new services, keeping the ones that use it (FR-003).
create function public.admin_set_service_type_active(p_service_type_id uuid, p_active boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_type public.service_types;
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  -- The admin first: nobody else learns whether the id exists.
  perform private.require_platform_admin();
  select * into v_type from public.service_types t where t.id = p_service_type_id;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  perform private.require_platform_admin();
  if v_type.is_other and not coalesce(p_active, true) then
    raise exception 'service_type_required';
  end if;
  update public.service_types set active = coalesce(p_active, true) where id = p_service_type_id;
end;
$$;

grant execute on function public.admin_save_niche(jsonb) to authenticated;
grant execute on function public.admin_save_service_type(jsonb) to authenticated;
grant execute on function public.admin_set_service_type_active(uuid, boolean) to authenticated;
