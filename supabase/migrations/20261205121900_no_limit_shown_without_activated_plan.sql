-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web): with no plan activated there is no limit to show (orchestrator, on
-- the rule of the owner of 07/12/2026: "o limite do plano vale quando o
-- plano for ativado"). The plan of the screen of the team (spec 009,
-- plan_usage) and the summary answer the limit null, as they do for Jardim
-- (no limit), and plan_usage no next plan either; the screen shows only the
-- active ones ("7"). Changing the plan without activating it keeps the
-- limit off.
-- FR-031 to FR-033; spec 009, FR-019.

-- The plan of the salon with the active professionals it counts and the
-- next plan with more room. Recreated from spec 009.
create or replace function private.plan_usage(p_establishment_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_plan public.plans := private.establishment_plan(p_establishment_id);
  v_activated boolean := private.plan_is_activated(p_establishment_id);
  v_next public.plans;
begin
  if v_activated then
    select * into v_next from public.plans p where p.code = private.next_plan_code(v_plan);
  end if;
  return jsonb_build_object(
    'code', v_plan.code,
    'name', v_plan.name,
    'max_active_staff', case when v_activated then v_plan.max_active_staff end,
    'active_staff', (
      select count(*)::int from public.staff_members s
      where s.establishment_id = p_establishment_id and s.active
    ),
    'next', case when v_next.id is null then null else jsonb_build_object(
      'code', v_next.code, 'name', v_next.name, 'max_active_staff', v_next.max_active_staff
    ) end
  );
end;
$$;

-- The summary (recreated from 20261205121000): the limit null until the
-- plan is activated.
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
    -- No limit to show until the plan is activated (owner, 07/12/2026).
    'plan', jsonb_build_object('code', v_plan.code, 'name', v_plan.name,
      'max_active_staff', case when v_subscription.activated_at is not null then v_plan.max_active_staff end),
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

revoke execute on function private.plan_usage(uuid) from public, anon, authenticated, service_role;
revoke execute on function public.get_salon_summary(uuid, int, int) from public, anon, service_role;
grant execute on function public.get_salon_summary(uuid, int, int) to authenticated;
