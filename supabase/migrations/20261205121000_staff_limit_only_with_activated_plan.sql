-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web): the limit of active professionals of the plan holds only once
-- Horélia activates the plan (owner, 07/12/2026, decisions.md, "Respostas do
-- dono em 07/12/2026", item 3: "Salão no teste grátis não tem limite de
-- profissionais ativas; o limite do plano vale quando o plano for
-- ativado"). FR-033: with the trial over and no plan activated, the salon
-- goes on working until Horélia activates the plan. So no limit in any salon
-- without an activated plan (subscriptions.activated_at null, or no
-- subscription at all): the draft, the trial and after the trial. A salon
-- with 7 professionals on trial sees "7"; the summary only says over the
-- limit with the plan activated. The import (staff_limit_reached on its
-- row) follows, as the limit is this trigger.
-- FR-031 to FR-033.

-- Whether Horélia activated the plan of the salon (the limit and "over the
-- limit" hold only then).
create function private.plan_is_activated(p_establishment_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.subscriptions s
    where s.establishment_id = p_establishment_id and s.activated_at is not null
  );
$$;

-- ---------------------------------------------------------------------------
-- private.enforce_staff_limit: recreated from spec 010 (M7).
-- ---------------------------------------------------------------------------

create or replace function private.enforce_staff_limit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_plan public.plans;
begin
  if not new.active or (tg_op = 'UPDATE' and old.active) then
    return new;
  end if;
  perform 1 from public.establishments e where e.id = new.establishment_id for update;
  -- Spec 010 (owner, 07/12/2026): no limit until the plan is activated.
  if not private.plan_is_activated(new.establishment_id) then
    return new;
  end if;
  v_plan := private.establishment_plan(new.establishment_id);
  if v_plan.max_active_staff is not null and (
    select count(*) from public.staff_members s
    where s.establishment_id = new.establishment_id and s.active and s.id <> new.id
  ) >= v_plan.max_active_staff then
    raise exception 'staff_limit_reached' using detail = coalesce(private.next_plan_code(v_plan), '');
  end if;
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- get_salon_summary: recreated from spec 010 (M7); over_limit only with the
-- plan activated.
-- ---------------------------------------------------------------------------

create or replace function public.get_salon_summary(p_establishment_id uuid, p_year int, p_month int)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_plan public.plans;
  v_subscription public.subscriptions;
  v_active int;
  v_today date;
begin
  if not private.is_platform_admin() and private.salon_door(p_establishment_id) is distinct from 'owner' then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if p_month is null or p_month not between 1 and 12 or p_year is null or p_year not between 2000 and 2200 then
    raise exception 'invalid_month';
  end if;
  v_plan := private.establishment_plan(p_establishment_id);
  select * into v_subscription from public.subscriptions s where s.establishment_id = p_establishment_id;
  select count(*)::int into v_active from public.staff_members s where s.establishment_id = p_establishment_id and s.active;
  select private.local_date(now(), e.timezone) into v_today from public.establishments e where e.id = p_establishment_id;
  return jsonb_build_object(
    'plan', jsonb_build_object('code', v_plan.code, 'name', v_plan.name, 'max_active_staff', v_plan.max_active_staff),
    'active_staff', v_active,
    'over_limit', v_subscription.activated_at is not null
      and v_plan.max_active_staff is not null and v_active > v_plan.max_active_staff,
    'trial', jsonb_build_object(
      'starts_on', v_subscription.trial_starts_on,
      'ends_on', v_subscription.trial_ends_on,
      'activated', v_subscription.activated_at is not null,
      'days_left', case when v_subscription.trial_ends_on is not null and v_subscription.activated_at is null
        then greatest(v_subscription.trial_ends_on - v_today, 0) end,
      'ending_soon', v_subscription.trial_ends_on is not null and v_subscription.activated_at is null
        and v_subscription.trial_ends_on - v_today between 0 and 7,
      'ended', v_subscription.trial_ends_on is not null and v_subscription.activated_at is null
        and v_today > v_subscription.trial_ends_on
    ),
    'metrics', private.attendance_metrics(p_establishment_id, p_year, p_month)
  );
end;
$$;

revoke execute on function private.enforce_staff_limit() from public, anon, authenticated, service_role;
revoke execute on function private.plan_is_activated(uuid) from public, anon, authenticated, service_role;
revoke execute on function public.get_salon_summary(uuid, int, int) from public, anon, service_role;
grant execute on function public.get_salon_summary(uuid, int, int) to authenticated;
