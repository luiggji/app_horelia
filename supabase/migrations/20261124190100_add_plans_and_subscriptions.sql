-- Spec 004 (catalog and team), migration C2: the plans with the limit of
-- active professionals, and the plan of each establishment (Q4). FR-019;
-- research R10. Price, WhatsApp allowance and the Stripe ids come with the
-- subscription spec, which extends both tables.

create table public.plans (
  id uuid primary key default gen_random_uuid(),
  code text not null,
  name text not null,
  -- Null: no limit (Jardim).
  max_active_staff int,
  position int not null,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint plans_code_key unique (code),
  constraint plans_code_format check (code ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  constraint plans_name_length check (char_length(name) between 2 and 60),
  constraint plans_max_active_staff_positive check (max_active_staff >= 1),
  constraint plans_position_key unique (position)
);

comment on table public.plans is
  'Horélia plans (spec 004, Q4; docs/product/planos.md). Platform data.';

insert into public.plans (code, name, max_active_staff, position)
values
  ('botao', 'Botão', 1, 1),
  ('flor', 'Flor', 3, 2),
  ('buque', 'Buquê', 5, 3),
  ('jardim', 'Jardim', null, 4);

-- The plan of an establishment. No row: the Botão limit applies (Q4).
create table public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  plan_id uuid not null references public.plans (id),
  assigned_by uuid not null references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint subscriptions_establishment_key unique (establishment_id)
);

create index subscriptions_plan_id_idx on public.subscriptions (plan_id);

create trigger plans_set_updated_at
  before update on public.plans
  for each row execute function private.set_updated_at();

create trigger subscriptions_guard_open
  before insert or update on public.subscriptions
  for each row execute function private.guard_establishment_open();

create trigger subscriptions_set_updated_at
  before update on public.subscriptions
  for each row execute function private.set_updated_at();

-- subscription.plan_set on every change of plan (FR-056).
create function private.audit_subscriptions()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' or new.plan_id is distinct from old.plan_id then
    perform private.write_audit(
      new.establishment_id, 'subscription.plan_set', 'subscriptions', new.id,
      case when tg_op = 'UPDATE' then
        jsonb_build_object('plan', (select p.code from public.plans p where p.id = old.plan_id))
      end,
      jsonb_build_object('plan', (select p.code from public.plans p where p.id = new.plan_id))
    );
  end if;
  return null;
end;
$$;

create trigger subscriptions_audit
  after insert or update on public.subscriptions
  for each row execute function private.audit_subscriptions();

alter table public.plans enable row level security;

create policy plans_select_signed_in on public.plans
  for select to authenticated
  using (true);

grant select on public.plans to authenticated;

alter table public.subscriptions enable row level security;

create policy subscriptions_select_owner on public.subscriptions
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner}')));

create policy subscriptions_select_admin on public.subscriptions
  for select to authenticated
  using ((select private.is_platform_admin()));

create policy subscriptions_select_support on public.subscriptions
  for select to authenticated
  using (private.has_support_access(establishment_id));

grant select on public.subscriptions to authenticated;

-- ---------------------------------------------------------------------------
-- Internal helpers
-- ---------------------------------------------------------------------------

-- The plan that applies to an establishment: its subscription, or Botão.
create function private.establishment_plan(p_establishment_id uuid)
returns public.plans
language sql
stable
security definer
set search_path = ''
as $$
  select p.*
  from public.plans p
  where p.id = coalesce(
    (select s.plan_id from public.subscriptions s where s.establishment_id = p_establishment_id),
    (select b.id from public.plans b where b.code = 'botao')
  );
$$;

-- The code of the next active plan with a larger limit, or null (Jardim).
create function private.next_plan_code(p_plan public.plans)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select p.code
  from public.plans p
  where p.active
    and p.position > p_plan.position
    and (p.max_active_staff is null or p.max_active_staff > p_plan.max_active_staff)
  order by p.position
  limit 1;
$$;

-- ---------------------------------------------------------------------------
-- Admin functions (contracts/rpc.md, "Admin: planos")
-- ---------------------------------------------------------------------------

-- Changes the name and the limit of a plan. Nobody is deactivated: nothing
-- runs on the professionals when a limit changes (FR-018).
create function public.admin_update_plan(p_code text, p_name text, p_max_active_staff int)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_name text := btrim(p_name);
begin
  perform private.require_platform_admin();
  if not exists (select 1 from public.plans p where p.code = p_code) then
    raise exception 'plan_not_found';
  end if;
  if v_name is null or char_length(v_name) not between 2 and 60 then
    raise exception 'invalid_name';
  end if;
  if p_max_active_staff is not null and p_max_active_staff < 1 then
    raise exception 'invalid_limit';
  end if;
  update public.plans set name = v_name, max_active_staff = p_max_active_staff where code = p_code;
end;
$$;

-- Sets or changes the plan of an establishment (NEG-06). Nobody is
-- deactivated when the new limit is smaller (US-022, scenario 4).
create function public.admin_set_establishment_plan(p_establishment_id uuid, p_plan_code text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_status public.establishment_status;
  v_plan uuid;
begin
  if v_uid is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  -- The admin first: nobody else learns whether the id exists.
  perform private.require_platform_admin();
  select e.status into v_status from public.establishments e where e.id = p_establishment_id;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  perform private.require_platform_admin();
  if v_status = 'closed' then
    raise exception 'establishment_closed';
  end if;
  select p.id into v_plan from public.plans p where p.code = p_plan_code and p.active;
  if v_plan is null then
    raise exception 'plan_not_found';
  end if;

  perform private.set_audit_context('platform_admin');
  insert into public.subscriptions (establishment_id, plan_id, assigned_by)
  values (p_establishment_id, v_plan, v_uid)
  on conflict (establishment_id) do update
    set plan_id = excluded.plan_id, assigned_by = excluded.assigned_by
    where public.subscriptions.plan_id is distinct from excluded.plan_id;
  perform private.clear_audit_context();
end;
$$;

grant execute on function public.admin_update_plan(text, text, int) to authenticated;
grant execute on function public.admin_set_establishment_plan(uuid, text) to authenticated;
