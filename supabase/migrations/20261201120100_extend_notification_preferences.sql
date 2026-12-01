-- Spec 006 (push on Android and preferences), migration M2: the choices of
-- CLI-62 that this slice turns real (Q3): "Vagas da lista de espera",
-- "Notificação do app" and "E-mail", all on by default. "Confirmações e
-- lembretes" have no column: they never turn off (FR-032). One key per call,
-- so two devices changing different keys never undo each other (FR-034).
-- US-064; FR-029, FR-031, FR-032, FR-033, FR-034; research R8.

alter table public.profile_notification_preferences
  add column waitlist_opening boolean not null default true,
  add column push_enabled boolean not null default true,
  add column email_enabled boolean not null default true;

-- ---------------------------------------------------------------------------
-- The four choices of an account, with the defaults when there is no row.
-- Used by the delivery, the claim and the read (M3).
-- ---------------------------------------------------------------------------

create function private.notification_preferences_of(p_profile_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'reminder_lead', coalesce(p.reminder_lead, 'hours_24'::public.reminder_lead),
    'waitlist_opening', coalesce(p.waitlist_opening, true),
    'push', coalesce(p.push_enabled, true),
    'email', coalesce(p.email_enabled, true)
  )
  from (select 1) as one
  left join public.profile_notification_preferences p on p.profile_id = p_profile_id;
$$;

-- ---------------------------------------------------------------------------
-- For the app of the client (authenticated)
-- ---------------------------------------------------------------------------

-- Recreated with the four choices. The key reminder_lead stays the same, so
-- the app already on main keeps working.
create or replace function public.get_notification_preferences()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.notification_preferences_of(private.require_signed_in());
$$;

-- One key per call: waitlist_opening, push or email. The same value twice
-- gives the same answer (a double tap is safe).
create function public.set_notification_preference(p_key text, p_value boolean)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
begin
  perform private.assert_profile_active(v_uid);
  if p_key is null or p_key not in ('waitlist_opening', 'push', 'email') then
    raise exception 'invalid_preference_key';
  end if;
  if p_value is null then
    raise exception 'invalid_preference_value';
  end if;

  case p_key
    when 'waitlist_opening' then
      insert into public.profile_notification_preferences as x (profile_id, waitlist_opening)
      values (v_uid, p_value)
      on conflict (profile_id) do update set waitlist_opening = excluded.waitlist_opening;
    when 'push' then
      insert into public.profile_notification_preferences as x (profile_id, push_enabled)
      values (v_uid, p_value)
      on conflict (profile_id) do update set push_enabled = excluded.push_enabled;
    when 'email' then
      insert into public.profile_notification_preferences as x (profile_id, email_enabled)
      values (v_uid, p_value)
      on conflict (profile_id) do update set email_enabled = excluded.email_enabled;
  end case;

  return private.notification_preferences_of(v_uid);
end;
$$;

-- ---------------------------------------------------------------------------
-- Grants (contracts/policies.md)
-- ---------------------------------------------------------------------------

revoke execute on function private.notification_preferences_of(uuid) from public, anon, authenticated, service_role;
revoke execute on function public.get_notification_preferences() from public, anon;
revoke execute on function public.set_notification_preference(text, boolean) from public, anon;

grant execute on function public.get_notification_preferences() to authenticated;
grant execute on function public.set_notification_preference(text, boolean) to authenticated;
