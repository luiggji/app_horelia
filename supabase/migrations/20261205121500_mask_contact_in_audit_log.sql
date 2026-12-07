-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), security review F94, M4: the old trigger of establishments_private
-- (spec 001) wrote the e-mail of contact of the salon in clear in the
-- history (establishment_private.updated), next to the masked one of
-- save_establishment_registration. For the professional on her own, that
-- e-mail is often the personal one. From now on the trigger keeps the
-- e-mail masked as save_establishment_registration does (a***@domain) and
-- the phone with its last two digits; the lines already written are masked
-- once, as spec 003 did with the e-mail of the invitations (the log is
-- immutable to everyone else: the guard is off only inside this function).
-- Constitution, rule 10 ("não logam dados pessoais").

-- What the history keeps of the private data of a salon. Recreated from
-- spec 001.
create or replace function private.mask_establishment_private(p_row public.establishments_private)
returns jsonb
language sql
immutable
set search_path = ''
as $$
  select jsonb_build_object(
    'document_type', p_row.document_type,
    'document_number', case when p_row.document_number is null then null else '***' || right(p_row.document_number, 2) end,
    'contact_email', private.mask_email(p_row.contact_email),
    'contact_phone_e164', case when p_row.contact_phone_e164 is null then null else '***' || right(p_row.contact_phone_e164, 2) end
  );
$$;

-- The lines already written, once.
create function private.mask_contact_in_audit_log()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_count integer;
begin
  alter table public.audit_log disable trigger audit_log_refuse_update_delete;
  update public.audit_log a
  set old_data = private.mask_contact_json(a.old_data),
    new_data = private.mask_contact_json(a.new_data)
  where a.table_name = 'establishments_private'
    and (a.old_data ->> 'contact_email' like '%@%' and a.old_data ->> 'contact_email' not like '%***@%'
      or a.new_data ->> 'contact_email' like '%@%' and a.new_data ->> 'contact_email' not like '%***@%'
      or a.old_data ->> 'contact_phone_e164' ~ '^\+[0-9]{6,}$'
      or a.new_data ->> 'contact_phone_e164' ~ '^\+[0-9]{6,}$');
  get diagnostics v_count = row_count;
  alter table public.audit_log enable trigger audit_log_refuse_update_delete;
  return v_count;
end;
$$;

create function private.mask_contact_json(p_data jsonb)
returns jsonb
language sql
immutable
set search_path = ''
as $$
  select case when p_data is null then null else
    p_data
    || case when p_data ->> 'contact_email' like '%@%' and p_data ->> 'contact_email' not like '%***@%'
         then jsonb_build_object('contact_email', private.mask_email(p_data ->> 'contact_email')) else '{}'::jsonb end
    || case when p_data ->> 'contact_phone_e164' ~ '^\+[0-9]{6,}$'
         then jsonb_build_object('contact_phone_e164', '***' || right(p_data ->> 'contact_phone_e164', 2)) else '{}'::jsonb end
  end;
$$;

select private.mask_contact_in_audit_log();

revoke execute on function private.mask_establishment_private(public.establishments_private) from public, anon, authenticated, service_role;
revoke execute on function private.mask_contact_in_audit_log() from public, anon, authenticated, service_role;
revoke execute on function private.mask_contact_json(jsonb) from public, anon, authenticated, service_role;
