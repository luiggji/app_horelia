-- Validators of spec 001 (research R10). Each check lists the cases whose
-- result differs from the expected one, so a failure names the case.
begin;

select plan(13);

-- The CPF examples of horelia_core's cpf_test.dart.
select is_empty(
  $$
    select v from (values
      ('52998224725', true),
      ('10000000108', true),
      ('10000002810', true),
      ('52998224715', false),
      ('52998224726', false),
      ('11111111111', false),
      ('00000000000', false),
      ('5299822472', false),
      ('5299822472A', false),
      (null, false)
    ) as t(v, expected)
    where private.is_valid_cpf(v) is distinct from expected
  $$,
  'cpf: check digits, length and repeated digits'
);

-- The CNPJ examples of horelia_core's cnpj_test.dart, numeric and alphanumeric.
select is_empty(
  $$
    select v from (values
      ('11222333000181', true),
      ('12ABC34501DE35', true),
      ('10000008000101', true),
      ('11222333000182', false),
      ('11222333000191', false),
      ('00000000000000', false),
      ('12ABC34501DE36', false),
      ('12ABC34501DE3A', false),
      ('12abc34501de35', false),
      ('1122233300018', false),
      (null, false)
    ) as t(v, expected)
    where private.is_valid_cnpj(v) is distinct from expected
  $$,
  'cnpj: numeric and alphanumeric, check digits and shape'
);

select is_empty(
  $$
    select v from (values
      ('11.222.333/0001-81', '11222333000181'),
      ('12.abc.345/01de-35', '12ABC34501DE35'),
      ('529.982.247-25', '52998224725'),
      (' ../- ', null)
    ) as t(v, expected)
    where private.normalize_document(v) is distinct from expected
  $$,
  'documents are stored without punctuation, in upper case'
);

select is_empty(
  $$
    select v from (values
      ('Studio Bela Flor', 'studio-bela-flor'),
      ('  Salão da Ana & Cia!  ', 'salao-da-ana-cia'),
      ('Espaço Ébano', 'espaco-ebano'),
      ('***', ''),
      (repeat('a', 70), repeat('a', 60))
    ) as t(v, expected)
    where private.slugify(v) is distinct from expected
  $$,
  'slugify drops accents, symbols and extra hyphens'
);

select is_empty(
  $$
    select v from (values
      ('studio-bela-flor', true),
      ('abc', true),
      ('salao2', true),
      (repeat('a', 60), true),
      ('ab', false),
      (repeat('a', 61), false),
      ('-bela', false),
      ('bela-', false),
      ('bela--flor', false),
      ('Bela', false),
      ('bela flor', false),
      ('salão', false),
      (null, false)
    ) as t(v, expected)
    where private.is_valid_slug(v) is distinct from expected
  $$,
  'slug format: 3 to 60 lower case letters, digits and single hyphens'
);

select is_empty(
  $$
    select v from (values
      ('admin', true), ('api', true), ('app', true), ('entrar', true),
      ('ajuda', true), ('horelia', true), ('bela-flor', false), ('admins', false),
      (null, false)
    ) as t(v, expected)
    where private.is_reserved_slug(v) is distinct from expected
  $$,
  'reserved words of the platform'
);

-- Raspberry and plum read on off-white; lilac, taupe and baby pink do not.
select is_empty(
  $$
    select v from (values
      ('#B63B64', true),
      ('#6B3B52', true),
      ('#000000', true),
      ('#C9A1D9', false),
      ('#C9A7A3', false),
      ('#FAD8E2', false),
      ('#b63b64', false),
      ('B63B64', false),
      ('#B63B6', false),
      (null, false)
    ) as t(v, expected)
    where private.is_valid_accent_color(v) is distinct from expected
  $$,
  'accent color: #RRGGBB in upper case with AA contrast on off-white'
);

select ok(
  abs(private.contrast_ratio('#000000', '#FFFFFF') - 21) < 0.001
    and abs(private.contrast_ratio('#FFFFFF', '#FFFFFF') - 1) < 0.001,
  'contrast ratio follows the WCAG formula'
);

select is_empty(
  $$
    select v from (values
      ('America/Sao_Paulo', true),
      ('America/Manaus', true),
      ('America/Sao Paulo', false),
      ('Mars/Olympus', false),
      (null, false)
    ) as t(v, expected)
    where private.is_valid_timezone(v) is distinct from expected
  $$,
  'time zones must exist'
);

select is_empty(
  $$
    select v, mobile from (values
      ('+5543900000001', true, true),
      ('+5543900000001', false, true),
      ('+554300000001', false, true),
      ('+554300000001', true, false),
      ('+5543800000001', true, false),
      ('+5503900000001', false, false),
      ('5543900000001', false, false),
      ('+55 43 90000-0001', false, false),
      ('+1415555123', false, false),
      (null, false, false)
    ) as t(v, mobile, expected)
    where private.is_valid_br_phone(v, mobile) is distinct from expected
  $$,
  'brazilian phones in E.164; a mobile needs the 9'
);

select is_empty(
  $$
    select v from (values
      ('ana@example.test', true),
      ('a.b+c@d.test', true),
      ('Ana@example.com', false),
      ('ana@example', false),
      ('ana example@x.test', false),
      ('@x.test', false),
      (null, false)
    ) as t(v, expected)
    where private.is_valid_email(v) is distinct from expected
  $$,
  'e-mail addresses'
);

select is_empty(
  $$
    select v from (values
      ('86400000', true), ('8640000', false), ('86400-000', false), (null, false)
    ) as t(v, expected)
    where private.is_valid_postal_code(v) is distinct from expected
  $$,
  'postal codes have 8 digits'
);

select is_empty(
  $$
    select v from (values
      ('PR', true), ('SP', true), ('DF', true), ('pr', false), ('XX', false), (null, false)
    ) as t(v, expected)
    where private.is_valid_state(v) is distinct from expected
  $$,
  'states are the 27 Brazilian UFs'
);

select * from finish();
rollback;
