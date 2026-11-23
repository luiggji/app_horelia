-- Spec 001 (tenancy), migration 2: pure validators (research R10).
-- They back the validation triggers of the next migrations. None is granted
-- to an API role: triggers and functions call them as their owner.

-- CPF: 11 digits, both check digits, no single repeated digit. Same rule as
-- `Cpf` in horelia_core.
create function private.is_valid_cpf(p_value text)
returns boolean
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_digits int[];
  v_sum int;
  v_check int;
begin
  if p_value is null or p_value !~ '^[0-9]{11}$' or p_value ~ '^(.)\1{10}$' then
    return false;
  end if;
  v_digits := array(select substr(p_value, i, 1)::int from generate_series(1, 11) as i);

  v_sum := 0;
  for i in 1..9 loop
    v_sum := v_sum + v_digits[i] * (11 - i);
  end loop;
  v_check := v_sum * 10 % 11;
  if v_check = 10 then
    v_check := 0;
  end if;
  if v_check <> v_digits[10] then
    return false;
  end if;

  v_sum := 0;
  for i in 1..10 loop
    v_sum := v_sum + v_digits[i] * (12 - i);
  end loop;
  v_check := v_sum * 10 % 11;
  if v_check = 10 then
    v_check := 0;
  end if;
  return v_check = v_digits[11];
end;
$$;

-- CNPJ, numeric or alphanumeric (Receita Federal, July 2026): 12 characters
-- from [0-9A-Z] and two check digits; each character counts as its ASCII code
-- minus 48. Same rule as `Cnpj` in horelia_core.
create function private.is_valid_cnpj(p_value text)
returns boolean
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_values int[];
  v_first constant int[] := array[5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
  v_second constant int[] := array[6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
  v_sum int;
  v_check int;
begin
  if p_value is null
    or p_value !~ '^[0-9A-Z]{12}[0-9]{2}$'
    or p_value ~ '^(.)\1{13}$' then
    return false;
  end if;
  v_values := array(
    select ascii(substr(p_value, i, 1)) - 48 from generate_series(1, 14) as i
  );

  v_sum := 0;
  for i in 1..12 loop
    v_sum := v_sum + v_values[i] * v_first[i];
  end loop;
  v_check := case when v_sum % 11 < 2 then 0 else 11 - v_sum % 11 end;
  if v_check <> v_values[13] then
    return false;
  end if;

  v_sum := 0;
  for i in 1..13 loop
    v_sum := v_sum + v_values[i] * v_second[i];
  end loop;
  v_check := case when v_sum % 11 < 2 then 0 else 11 - v_sum % 11 end;
  return v_check = v_values[14];
end;
$$;

-- Documents are stored without punctuation and in upper case.
create function private.normalize_document(p_value text)
returns text
language sql
immutable
set search_path = ''
as $$
  select nullif(upper(regexp_replace(coalesce(p_value, ''), '[\s./-]', '', 'g')), '');
$$;

-- The web address (slug) suggested from a name: lower case, no accents,
-- words joined by single hyphens, at most 60 characters.
create function private.slugify(p_value text)
returns text
language sql
stable
set search_path = ''
as $$
  select btrim(
    left(
      btrim(
        regexp_replace(
          lower(extensions.unaccent('extensions.unaccent'::regdictionary, coalesce(p_value, ''))),
          '[^a-z0-9]+', '-', 'g'
        ),
        '-'
      ),
      60
    ),
    '-'
  );
$$;

-- Lower case letters, digits and single hyphens, never at the ends; 3 to 60
-- characters.
create function private.is_valid_slug(p_value text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select p_value is not null
    and p_value ~ '^[a-z0-9]+(-[a-z0-9]+)*$'
    and char_length(p_value) between 3 and 60;
$$;

-- Words the platform keeps for its own pages (specs/001-tenancy/data-model.md).
create function private.is_reserved_slug(p_value text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select coalesce(p_value = any (array[
    'admin', 'api', 'app', 'ajuda', 'entrar', 'sair', 'login', 'cadastro',
    'conta', 'perfil', 'inicio', 'descobrir', 'busca', 'buscar', 'favoritos',
    'agendar', 'agendamento', 'agendamentos', 'convite', 'convites',
    'negocios', 'cliente', 'clientes', 'salao', 'saloes', 'planos', 'precos',
    'suporte', 'contato', 'sobre', 'termos', 'privacidade', 'blog', 'horelia',
    'www', 'static', 'assets', 'public'
  ]), false);
$$;

-- WCAG relative luminance of a `#RRGGBB` color, as Flutter's
-- `Color.computeLuminance` (the base of `HoreliaColors.contrastRatio`).
create function private.relative_luminance(p_hex text)
returns double precision
language sql
immutable
set search_path = ''
as $$
  select 0.2126 * c[1] + 0.7152 * c[2] + 0.0722 * c[3]
  from (
    select array(
      select case
        when v <= 0.03928 then v / 12.92
        else power((v + 0.055) / 1.055, 2.4)
      end
      from (
        select (('x' || substr(p_hex, i, 2))::bit(8)::int) / 255.0::double precision as v,
          i
        from unnest(array[2, 4, 6]) as i
      ) as channel
      order by i
    ) as c
  ) as linear;
$$;

-- WCAG contrast ratio between two `#RRGGBB` colors, from 1 to 21.
create function private.contrast_ratio(p_foreground text, p_background text)
returns double precision
language sql
immutable
set search_path = ''
as $$
  select (greatest(a, b) + 0.05) / (least(a, b) + 0.05)
  from (
    select private.relative_luminance(p_foreground) as a,
      private.relative_luminance(p_background) as b
  ) as luminance;
$$;

-- The establishment's color: `#RRGGBB` in upper case with at least 4.5:1
-- against the off-white background `#F8F5F2` (AA for text, DS-02).
create function private.is_valid_accent_color(p_value text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select p_value is not null
    and p_value ~ '^#[0-9A-F]{6}$'
    and private.contrast_ratio(p_value, '#F8F5F2') >= 4.5;
$$;

-- An IANA time zone the database knows.
create function private.is_valid_timezone(p_value text)
returns boolean
language sql
stable
set search_path = ''
as $$
  select exists (select 1 from pg_catalog.pg_timezone_names where name = p_value);
$$;

-- A Brazilian phone in E.164: +55, area code and 8 or 9 digits. A mobile
-- (the profile's phone) needs the 9 and 8 more digits.
create function private.is_valid_br_phone(p_value text, p_mobile boolean default false)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select p_value is not null
    and case
      when p_mobile then p_value ~ '^\+55[1-9]{2}9[0-9]{8}$'
      else p_value ~ '^\+55[1-9]{2}[0-9]{8,9}$'
    end;
$$;

-- An e-mail address in lower case, with one @ and a dot in the domain.
create function private.is_valid_email(p_value text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select p_value is not null
    and char_length(p_value) <= 254
    and p_value = lower(p_value)
    and p_value ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$';
$$;

-- CEP: 8 digits.
create function private.is_valid_postal_code(p_value text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select p_value is not null and p_value ~ '^[0-9]{8}$';
$$;

-- One of the 27 Brazilian states (UF).
create function private.is_valid_state(p_value text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select coalesce(p_value = any (array[
    'AC', 'AL', 'AP', 'AM', 'BA', 'CE', 'DF', 'ES', 'GO', 'MA', 'MT', 'MS',
    'MG', 'PA', 'PB', 'PR', 'PE', 'PI', 'RJ', 'RN', 'RS', 'RO', 'RR', 'SC',
    'SP', 'SE', 'TO'
  ]), false);
$$;
