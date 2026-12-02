-- Spec 007 (favorites and reviews), migration M6: the reply of the salon,
-- the request of the salon for the platform to look at a review, and the
-- decisions of the admin (contracts/rpc-salao-e-admin.md). The tables have
-- no policy and no grant for the API roles; the team reads its reviews only
-- through list_salon_reviews, which checks the role in the salon of the
-- review. A review of another salon answers not_found, as an id that does
-- not exist (constitution, principle I). The notice "O salão respondeu"
-- comes with M7. US-075, US-076; FR-029 to FR-031, FR-033 to FR-035.

-- ---------------------------------------------------------------------------
-- review_replies: one reply per review (the primary key)
-- ---------------------------------------------------------------------------

create table public.review_replies (
  review_id uuid primary key,
  establishment_id uuid not null,
  body text not null,
  -- Who published or edited last (owner or manager).
  written_by uuid not null references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint review_replies_review_fkey foreign key (establishment_id, review_id)
    references public.reviews (establishment_id, id) on delete cascade,
  constraint review_replies_body_length check (char_length(body) between 1 and 500 and body = btrim(body))
);

create index review_replies_establishment_idx on public.review_replies (establishment_id);
create index review_replies_written_by_idx on public.review_replies (written_by);

create trigger review_replies_set_updated_at
  before update on public.review_replies
  for each row execute function private.set_updated_at();

-- Publish, edit and delete with the old and the new text (a text of the
-- salon, not personal data) and the role (FR-030; US-075, scenario 3).
create function private.review_replies_audit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    perform private.write_audit(new.establishment_id, 'review_reply.published', 'review_replies', new.review_id, null,
      jsonb_build_object('body', new.body));
  elsif tg_op = 'UPDATE' then
    if new.body is distinct from old.body then
      perform private.write_audit(new.establishment_id, 'review_reply.edited', 'review_replies', new.review_id,
        jsonb_build_object('body', old.body), jsonb_build_object('body', new.body));
    end if;
  elsif tg_op = 'DELETE' then
    perform private.write_audit(old.establishment_id, 'review_reply.deleted', 'review_replies', old.review_id,
      jsonb_build_object('body', old.body), null);
  end if;
  return null;
end;
$$;

create trigger review_replies_audit
  after insert or update or delete on public.review_replies
  for each row execute function private.review_replies_audit();

-- ---------------------------------------------------------------------------
-- review_reports: the requests of the salon and the decision of the admin
-- ---------------------------------------------------------------------------

create table public.review_reports (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  -- Null when the author deleted the review: the request stays as the record
  -- of the salon and of Horélia.
  review_id uuid references public.reviews (id) on delete set null,
  reason public.review_report_reason not null,
  note text,
  -- Null for the entry of the system (reason no_show_after_review), which
  -- has no member of the salon as its author and no note.
  requested_by uuid references public.profiles (id),
  status public.review_report_status not null default 'open',
  decided_by uuid references public.profiles (id),
  decided_at timestamptz,
  decision_reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint review_reports_note_length check (char_length(note) between 1 and 300 and note = btrim(note)),
  constraint review_reports_note_other check (reason <> 'other' or char_length(note) >= 10),
  constraint review_reports_decision_reason_length check (char_length(decision_reason) between 10 and 300),
  constraint review_reports_decision_pair check (
    (status = 'open') = (decided_at is null) and (status = 'open') = (decision_reason is null)
  ),
  constraint review_reports_system_pair check (
    (reason = 'no_show_after_review') = (requested_by is null) and (reason <> 'no_show_after_review' or note is null)
  )
);

-- One open request of the salon per review (US-076, scenario 5), and one
-- open entry of the system: the two may be open at once.
create unique index review_reports_one_open on public.review_reports (review_id, (requested_by is null)) where status = 'open';
create index review_reports_establishment_idx on public.review_reports (establishment_id, created_at desc);
create index review_reports_status_idx on public.review_reports (status, created_at);

create trigger review_reports_set_updated_at
  before update on public.review_reports
  for each row execute function private.set_updated_at();

create function private.review_reports_audit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  -- The entry of the system (requested_by null, finding 7): the salon never
  -- sees it, so no row of its life carries the salon (the owner reads every
  -- audit row with her establishment_id); only the admin reads them, and
  -- finds them by record_id. Opened and closed by the system: no actor, as
  -- the system; decided by the admin: the admin (recheck of 02/12/2026,
  -- finding 1).
  if new.requested_by is null then
    if tg_op = 'INSERT' then
      insert into public.audit_log (establishment_id, actor_id, actor_capacity, action, table_name, record_id, old_data, new_data)
      values (null, null, 'system', 'review_report.requested', 'review_reports', new.id, null,
        jsonb_strip_nulls(jsonb_build_object('reason', new.reason, 'review_id', new.review_id)));
    elsif new.status is distinct from old.status then
      insert into public.audit_log (establishment_id, actor_id, actor_capacity, action, table_name, record_id, old_data, new_data, reason)
      values (null, new.decided_by, case when new.decided_by is null then 'system' else 'platform_admin' end,
        'review_report.decided', 'review_reports', new.id, jsonb_build_object('status', old.status),
        jsonb_build_object('status', new.status, 'decision_reason', new.decision_reason), new.decision_reason);
    end if;
  elsif tg_op = 'INSERT' then
    -- The ids and the code of the reason only: the free note of the salon may
    -- name the client, and stays in review_reports, which only the admin
    -- reads (security review, finding 6).
    perform private.write_audit(new.establishment_id, 'review_report.requested', 'review_reports', new.id, null,
      jsonb_strip_nulls(jsonb_build_object('reason', new.reason, 'review_id', new.review_id)));
  elsif new.status is distinct from old.status then
    perform private.write_audit(new.establishment_id, 'review_report.decided', 'review_reports', new.id,
      jsonb_build_object('status', old.status),
      jsonb_build_object('status', new.status, 'decision_reason', new.decision_reason), new.decision_reason);
  end if;
  return null;
end;
$$;

create trigger review_reports_audit
  after insert or update on public.review_reports
  for each row execute function private.review_reports_audit();

-- The author deletes a review with an open request: the request closes as
-- dismissed with the reason of the system (delete_my_review was born in M3,
-- before this table).
create function private.reviews_close_open_report()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.review_reports r
  set status = 'dismissed', decided_at = now(), decided_by = null, decision_reason = 'A autora apagou a avaliação'
  where r.review_id = old.id and r.status = 'open';
  return old;
end;
$$;

create trigger reviews_close_open_report
  before delete on public.reviews
  for each row execute function private.reviews_close_open_report();

-- RLS on, no policy and no grant to anon or authenticated (FR-041).
alter table public.review_replies enable row level security;
alter table public.review_reports enable row level security;
revoke all on public.review_replies, public.review_reports from anon, authenticated;

-- ---------------------------------------------------------------------------
-- The shapes, now with the reply and, for the owner and the manager, the
-- request: 'author', 'public', 'salon' (owner and manager) and
-- 'professional' (the team, without the request). 'public', 'salon' and
-- 'professional' never carry author_profile_id.
-- ---------------------------------------------------------------------------

-- The reply leaves the public view when the account of the author is
-- deleted (decision of the owner, 02/12/2026, finding 3, option A): it may
-- name her. The erasure clears reviews.author_profile_id in its own
-- transaction (M8), so the reply is hidden in the same step, and a reply
-- written or edited after it is never public. The author and every public
-- read get no reply; the team still sees it, marked as not public.
create function private.review_reply_json(p_review public.reviews, p_audience text)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select case
    when p_audience in ('author', 'public') then
      case when p_review.author_profile_id is not null then jsonb_build_object(
        'establishment_name', e.name, 'body', x.body, 'updated_at', x.updated_at, 'edited', x.updated_at > x.created_at
      ) end
    else jsonb_build_object(
      'body', x.body, 'updated_at', x.updated_at, 'edited', x.updated_at > x.created_at,
      'public', p_review.author_profile_id is not null,
      'not_public_reason', case when p_review.author_profile_id is null then 'author_account_deleted' end
    ) end
  from public.review_replies x
  join public.establishments e on e.id = x.establishment_id
  where x.review_id = p_review.id;
$$;

-- The request of a review the salon sees: the open one, or else the last
-- decided one. Never the entry of the system (finding 7).
create function private.review_report_json(p_review_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', r.id, 'status', r.status, 'reason', r.reason, 'decision_reason', r.decision_reason, 'decided_at', r.decided_at
  )
  from public.review_reports r
  where r.review_id = p_review_id and r.requested_by is not null
  order by r.status = 'open' desc, r.created_at desc, r.id
  limit 1;
$$;

create or replace function private.review_json(p_review public.reviews, p_audience text)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if p_review.id is null then
    return null;
  end if;
  if p_audience = 'author' then
    return jsonb_build_object(
      'id', p_review.id,
      'appointment_id', p_review.appointment_id,
      'status', p_review.status,
      'rating', p_review.rating,
      'highlights', to_jsonb(p_review.highlights),
      'body', p_review.body,
      'author_name', p_review.author_name,
      'service_names', to_jsonb(p_review.service_names),
      'photos', private.review_photos_json(p_review.id, false),
      'published_at', p_review.published_at,
      'replaced_review_id', (
        select r.id from public.reviews r where r.replaced_by_review_id = p_review.id
        order by r.published_at desc, r.id limit 1
      ),
      'taken_down_reason', case when p_review.status = 'taken_down' then p_review.taken_down_reason end,
      'replaced_by_published_at', (
        select r.published_at from public.reviews r where r.id = p_review.replaced_by_review_id
      ),
      'reply', private.review_reply_json(p_review, 'author')
    );
  elsif p_audience = 'public' then
    return jsonb_build_object(
      'id', p_review.id,
      'author_name', p_review.author_name,
      'initials', private.review_initials(p_review.author_name),
      'published_at', p_review.published_at,
      'service_names', to_jsonb(p_review.service_names),
      'rating', p_review.rating,
      'highlights', to_jsonb(p_review.highlights),
      'body', p_review.body,
      'photos', private.review_photos_json(p_review.id, true),
      'reply', private.review_reply_json(p_review, 'public')
    );
  elsif p_audience in ('salon', 'professional') then
    return jsonb_build_object(
      'id', p_review.id,
      'author_name', p_review.author_name,
      'initials', private.review_initials(p_review.author_name),
      'published_at', p_review.published_at,
      'service_names', to_jsonb(p_review.service_names),
      'rating', p_review.rating,
      'highlights', to_jsonb(p_review.highlights),
      'body', p_review.body,
      'photos', private.review_photos_json(p_review.id, false),
      'status', p_review.status,
      'taken_down_reason', case when p_review.status = 'taken_down' then p_review.taken_down_reason end,
      'reply', private.review_reply_json(p_review, 'salon')
    ) || case when p_audience = 'salon'
      then jsonb_build_object('report', private.review_report_json(p_review.id)) else '{}'::jsonb end;
  end if;
  raise exception 'invalid_audience';
end;
$$;

-- ---------------------------------------------------------------------------
-- Who acts on a review of the salon: an active member of the salon of the
-- review with one of the roles. Someone who is not a member of that salon
-- gets not_found (the same as an id that does not exist); a member without
-- the role gets forbidden. Locks the review and returns the role.
-- ---------------------------------------------------------------------------

create function private.require_review_member(p_review_id uuid, p_roles public.membership_role[])
returns public.membership_role
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_establishment uuid;
  v_role public.membership_role;
begin
  -- Who calls first, the lock after (security review, note 10): nobody
  -- outside the salon locks one of its reviews.
  select r.establishment_id into v_establishment from public.reviews r where r.id = p_review_id;
  if v_establishment is not null then
    select m.role into v_role from public.memberships m
    where m.establishment_id = v_establishment and m.profile_id = v_uid and m.status = 'active';
  end if;
  if v_role is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not v_role = any (p_roles) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  perform 1 from public.reviews r where r.id = p_review_id for update;
  return v_role;
end;
$$;

-- ---------------------------------------------------------------------------
-- For the team of the salon (Horélia Negócios)
-- ---------------------------------------------------------------------------

-- The reviews of the salon, the newest first (FR-029): live and taken down
-- (with the decision); not the replaced ones nor the ones cancelled by a no
-- show. Owner, manager and professional (US-075, scenario 4); only the owner
-- and the manager reply and see the requests.
create function public.list_salon_reviews(
  p_establishment_id uuid,
  p_filter text default 'all',
  p_cursor text default null,
  p_limit int default 20
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_ctx record;
  v_filter text := coalesce(nullif(btrim(p_filter), ''), 'all');
  v_after_at timestamptz;
  v_after_id uuid;
  v_rows public.reviews[];
  v_audience text;
begin
  v_ctx := private.require_salon_member(p_establishment_id, array['owner', 'manager', 'professional']::public.membership_role[]);
  if v_filter not in ('all', 'unanswered') or coalesce(p_limit, 0) not between 1 and 50
    or (p_cursor is not null and p_cursor !~ '^[0-9]{1,18}\.[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$') then
    raise exception 'invalid_filter';
  end if;
  if p_cursor is not null then
    v_after_at := to_timestamp(split_part(p_cursor, '.', 1)::numeric / 1000000);
    v_after_id := split_part(p_cursor, '.', 2)::uuid;
  end if;
  v_audience := case when v_ctx.role in ('owner', 'manager') then 'salon' else 'professional' end;

  select array(
    select r from public.reviews r
    where r.establishment_id = p_establishment_id and r.status in ('published', 'taken_down')
      and (v_filter = 'all' or (r.status = 'published' and not exists (
        select 1 from public.review_replies x where x.review_id = r.id)))
      and (v_after_at is null or (r.published_at, r.id) < (v_after_at, v_after_id))
    order by r.published_at desc, r.id desc
    limit p_limit + 1
  ) into v_rows;

  return jsonb_build_object(
    'role', v_ctx.role,
    'can_reply', v_ctx.role in ('owner', 'manager'),
    'summary', jsonb_build_object(
      'average', private.public_rating(p_establishment_id) -> 'average',
      'count', (select count(*)::int from public.reviews r where r.establishment_id = p_establishment_id and r.status = 'published'),
      'unanswered', (
        select count(*)::int from public.reviews r
        where r.establishment_id = p_establishment_id and r.status = 'published'
          and not exists (select 1 from public.review_replies x where x.review_id = r.id)
      ),
      'public_threshold', 3
    ),
    'reviews', coalesce((
      select jsonb_agg(private.review_json(v_rows[i], v_audience) order by i)
      from generate_subscripts(v_rows, 1) as i
      where i <= p_limit
    ), '[]'::jsonb),
    'next_cursor', case when cardinality(v_rows) > p_limit then
      (floor(extract(epoch from (v_rows[p_limit]).published_at) * 1000000))::bigint::text || '.' || (v_rows[p_limit]).id::text end
  );
end;
$$;

-- Publishes or edits the reply (FR-030). The same text again changes
-- nothing (double tap, rule 13). The notice to the author comes with M7.
create function public.save_review_reply(p_review_id uuid, p_body text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_review public.reviews;
  v_role public.membership_role;
  v_body text := nullif(btrim(p_body), '');
begin
  v_role := private.require_review_member(p_review_id, array['owner', 'manager']::public.membership_role[]);
  select * into v_review from public.reviews r where r.id = p_review_id;
  perform private.assert_profile_active((select auth.uid()));
  if v_review.status <> 'published' then
    raise exception 'review_not_published';
  end if;
  if v_body is null or char_length(v_body) > 500 then
    raise exception 'invalid_request';
  end if;
  perform private.set_audit_context(v_role::text);
  insert into public.review_replies as x (review_id, establishment_id, body, written_by)
  values (v_review.id, v_review.establishment_id, v_body, (select auth.uid()))
  on conflict (review_id) do update
  set body = excluded.body, written_by = excluded.written_by
  where x.body is distinct from excluded.body;
  return private.review_json(v_review, 'salon');
end;
$$;

-- Deletes the reply; the history keeps it (US-075, scenario 3). Without a
-- reply, nothing happens and the answer is the same.
create function public.delete_review_reply(p_review_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_review public.reviews;
  v_role public.membership_role;
begin
  v_role := private.require_review_member(p_review_id, array['owner', 'manager']::public.membership_role[]);
  select * into v_review from public.reviews r where r.id = p_review_id;
  perform private.assert_profile_active((select auth.uid()));
  perform private.set_audit_context(v_role::text);
  delete from public.review_replies x where x.review_id = v_review.id;
  return private.review_json(v_review, 'salon');
end;
$$;

-- Asks the platform to look at a review (FR-033). With one open, answers
-- the open one (US-076, scenario 5); after a dismissal, refuses with
-- report_already_decided. The review stays live.
create function public.request_review_analysis(
  p_review_id uuid,
  p_reason public.review_report_reason,
  p_note text default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_review public.reviews;
  v_role public.membership_role;
  v_note text := nullif(btrim(p_note), '');
  v_report public.review_reports;
begin
  v_role := private.require_review_member(p_review_id, array['owner', 'manager']::public.membership_role[]);
  select * into v_review from public.reviews r where r.id = p_review_id;
  perform private.assert_profile_active((select auth.uid()));
  if v_review.status <> 'published' then
    raise exception 'review_not_published';
  end if;
  if p_reason is null or p_reason = 'no_show_after_review' or char_length(v_note) > 300
    or (p_reason = 'other' and coalesce(char_length(v_note), 0) < 10) then
    raise exception 'invalid_request';
  end if;
  -- The review row is locked (require_review_member): two requests at once
  -- go one after the other, and the second gets the first.
  select * into v_report from public.review_reports r
  where r.review_id = v_review.id and r.status = 'open' and r.requested_by is not null;
  -- Once the platform dismissed a request of the salon about this review,
  -- the salon does not ask again about it in the beta (decision of the
  -- owner, 02/12/2026, option A). A newer review that replaced it is
  -- another review and may be reported.
  if v_report.id is null and exists (
    select 1 from public.review_reports r
    where r.review_id = v_review.id and r.status = 'dismissed' and r.requested_by is not null
  ) then
    raise exception 'report_already_decided';
  end if;
  if v_report.id is null then
    perform private.set_audit_context(v_role::text);
    insert into public.review_reports (establishment_id, review_id, reason, note, requested_by)
    values (v_review.establishment_id, v_review.id, p_reason, v_note, (select auth.uid()))
    returning * into v_report;
  end if;
  return jsonb_build_object('report', jsonb_build_object(
    'id', v_report.id, 'status', v_report.status, 'reason', v_report.reason, 'created_at', v_report.created_at
  ));
end;
$$;

-- ---------------------------------------------------------------------------
-- For the admin of Horélia (the catalog tool, by command line in the beta).
-- The admin is checked first: nobody else learns whether an id exists. Every
-- reason goes through private.moderation_reason (10 to 300 characters).
-- ---------------------------------------------------------------------------

create function public.admin_list_review_reports(p_status public.review_report_status default 'open')
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_platform_admin();
  return coalesce((
    select jsonb_agg(jsonb_build_object(
      'id', x.id,
      'establishment', jsonb_build_object('id', e.id, 'slug', e.slug, 'name', e.name),
      'reason', x.reason,
      'source', case when x.requested_by is null then 'system' else 'salon' end,
      'note', x.note,
      'status', x.status,
      'created_at', x.created_at,
      'decided_at', x.decided_at,
      'decision_reason', x.decision_reason,
      'review', case when r.id is null then null else jsonb_build_object(
        'id', r.id, 'status', r.status, 'rating', r.rating, 'body', r.body, 'author_name', r.author_name,
        'published_at', r.published_at, 'photos', private.review_photos_json(r.id, false)
      ) end
    ) order by x.created_at, x.id)
    from public.review_reports x
    join public.establishments e on e.id = x.establishment_id
    left join public.reviews r on r.id = x.review_id
    where x.status = coalesce(p_status, 'open')
  ), '[]'::jsonb);
end;
$$;

-- Closes the open request of the salon about a review as upheld, with the
-- reason of the decision. The entry of the system is decided apart.
create function private.uphold_open_report(p_review_id uuid, p_reason text)
returns void
language sql
security definer
set search_path = ''
as $$
  update public.review_reports r
  set status = 'upheld', decided_by = (select auth.uid()), decided_at = now(), decision_reason = p_reason
  where r.review_id = p_review_id and r.status = 'open' and r.requested_by is not null;
$$;

create function public.admin_take_down_review(p_review_id uuid, p_reason text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_review public.reviews;
  v_reason text;
begin
  perform private.require_platform_admin();
  v_reason := private.moderation_reason(p_reason);
  select * into v_review from public.reviews r where r.id = p_review_id for update;
  if v_review.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_review.status <> 'published' then
    raise exception 'review_not_published';
  end if;
  perform private.set_audit_context('platform_admin', v_reason);
  update public.reviews r
  set status = 'taken_down', taken_down_reason = v_reason, taken_down_by = (select auth.uid())
  where r.id = v_review.id
  returning * into v_review;
  perform private.uphold_open_report(v_review.id, v_reason);
  return private.review_json(v_review, 'salon');
end;
$$;

-- Back to the air, or replaced when the author already has another live
-- review in the salon. The decision of the request stays.
create function public.admin_restore_review(p_review_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_review public.reviews;
  v_live uuid;
begin
  perform private.require_platform_admin();
  select * into v_review from public.reviews r where r.id = p_review_id for update;
  if v_review.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_review.status <> 'taken_down' then
    raise exception 'review_not_taken_down';
  end if;
  select r.id into v_live from public.reviews r
  where r.establishment_id = v_review.establishment_id and r.author_profile_id = v_review.author_profile_id
    and r.status = 'published' and r.id <> v_review.id;
  perform private.set_audit_context('platform_admin');
  update public.reviews r
  set status = case when v_live is null then 'published' else 'replaced' end::public.review_status,
    replaced_by_review_id = v_live, taken_down_reason = null, taken_down_by = null
  where r.id = v_review.id
  returning * into v_review;
  return private.review_json(v_review, 'salon');
end;
$$;

-- A photo alone (FR-034): the read policy of review-media closes its two
-- files at once; nothing is moved.
create function public.admin_take_down_review_photo(p_photo_id uuid, p_reason text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_photo public.review_photos;
  v_reason text;
begin
  perform private.require_platform_admin();
  v_reason := private.moderation_reason(p_reason);
  select * into v_photo from public.review_photos p where p.id = p_photo_id for update;
  if v_photo.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_photo.taken_down_at is null then
    update public.review_photos p set taken_down_at = now(), taken_down_reason = v_reason where p.id = v_photo.id;
    perform private.set_audit_context('platform_admin', v_reason);
    perform private.write_audit(v_photo.establishment_id, 'review_photo.taken_down', 'review_photos', v_photo.id, null,
      jsonb_build_object('review_id', v_photo.review_id), v_reason);
  end if;
  perform private.uphold_open_report(v_photo.review_id, v_reason);
  return jsonb_build_object('id', v_photo.id, 'path', v_photo.path, 'small_path', private.small_path(v_photo.path),
    'taken_down', true);
end;
$$;

create function public.admin_restore_review_photo(p_photo_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_photo public.review_photos;
begin
  perform private.require_platform_admin();
  select * into v_photo from public.review_photos p where p.id = p_photo_id for update;
  if v_photo.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_photo.taken_down_at is not null then
    update public.review_photos p set taken_down_at = null, taken_down_reason = null where p.id = v_photo.id;
    perform private.set_audit_context('platform_admin');
    perform private.write_audit(v_photo.establishment_id, 'review_photo.restored', 'review_photos', v_photo.id, null,
      jsonb_build_object('review_id', v_photo.review_id));
  end if;
  return jsonb_build_object('id', v_photo.id, 'path', v_photo.path, 'small_path', private.small_path(v_photo.path),
    'taken_down', false);
end;
$$;

-- The request is refused: the review stays live (US-076, scenario 4).
create function public.admin_dismiss_review_report(p_report_id uuid, p_reason text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_report public.review_reports;
  v_reason text;
begin
  perform private.require_platform_admin();
  v_reason := private.moderation_reason(p_reason);
  select * into v_report from public.review_reports r where r.id = p_report_id for update;
  if v_report.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_report.status <> 'open' then
    raise exception 'report_not_open';
  end if;
  perform private.set_audit_context('platform_admin', v_reason);
  update public.review_reports r
  set status = 'dismissed', decided_by = (select auth.uid()), decided_at = now(), decision_reason = v_reason
  where r.id = v_report.id
  returning * into v_report;
  return jsonb_build_object('report', jsonb_build_object(
    'id', v_report.id, 'status', v_report.status, 'reason', v_report.reason,
    'decision_reason', v_report.decision_reason, 'decided_at', v_report.decided_at
  ));
end;
$$;

-- ---------------------------------------------------------------------------
-- "Faltou" after a published review (decision of the owner, 02/12/2026,
-- finding 7, option A). The trigger of M4, now with the list of the admin:
-- - completed to no_show: when the review was published, the system opens
--   an entry (reason no_show_after_review, no note, no author), so Horélia
--   looks at a salon that would take a bad review down this way. No notice,
--   nothing for the client nor for another salon;
-- - no_show to completed: the review comes back as before, and the open
--   entry of the system closes with a decision of the system.
-- ---------------------------------------------------------------------------

create or replace function private.appointments_review_effects()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_review public.reviews;
  v_live uuid;
begin
  if old.status = 'completed' and new.status = 'no_show' then
    select * into v_review from public.reviews r
    where r.appointment_id = new.id and r.status in ('published', 'taken_down')
    for update;
    if v_review.id is not null then
      update public.reviews r set status = 'cancelled_no_show' where r.id = v_review.id;
      if v_review.status = 'published' then
        insert into public.review_reports (establishment_id, review_id, reason)
        values (v_review.establishment_id, v_review.id, 'no_show_after_review')
        on conflict do nothing;
      end if;
    end if;
    update public.notifications n
    set status = 'cancelled'
    where n.appointment_id = new.id and n.kind = 'review_invitation' and n.status = 'scheduled';
  elsif old.status = 'no_show' and new.status = 'completed' then
    select * into v_review from public.reviews r
    where r.appointment_id = new.id and r.status = 'cancelled_no_show'
    for update;
    if v_review.id is null then
      return null;
    end if;
    if v_review.taken_down_reason is not null then
      update public.reviews r set status = 'taken_down' where r.id = v_review.id;
    else
      select r.id into v_live from public.reviews r
      where r.establishment_id = v_review.establishment_id and r.author_profile_id = v_review.author_profile_id
        and r.status = 'published' and r.id <> v_review.id;
      if v_live is not null then
        update public.reviews r set status = 'replaced', replaced_by_review_id = v_live where r.id = v_review.id;
      else
        update public.reviews r set status = 'published' where r.id = v_review.id;
      end if;
    end if;
    update public.review_reports x
    set status = 'dismissed', decided_by = null, decided_at = now(),
      decision_reason = 'O salão desfez a falta e a avaliação voltou ' || (
        select case r.status when 'published' then 'ao ar' when 'replaced' then 'como substituída por outra mais nova'
          else 'como tirada do ar' end
        from public.reviews r where r.id = v_review.id)
    where x.review_id = v_review.id and x.status = 'open' and x.requested_by is null;
  end if;
  return null;
end;
$$;

-- ---------------------------------------------------------------------------
-- Grants (contracts/policies.md)
-- ---------------------------------------------------------------------------

revoke execute on function private.review_replies_audit() from public, anon, authenticated, service_role;
revoke execute on function private.review_reports_audit() from public, anon, authenticated, service_role;
revoke execute on function private.reviews_close_open_report() from public, anon, authenticated, service_role;
revoke execute on function private.review_reply_json(public.reviews, text) from public, anon, authenticated, service_role;
revoke execute on function private.review_report_json(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.review_json(public.reviews, text) from public, anon, authenticated, service_role;
revoke execute on function private.require_review_member(uuid, public.membership_role[]) from public, anon, authenticated, service_role;
revoke execute on function private.uphold_open_report(uuid, text) from public, anon, authenticated, service_role;
revoke execute on function private.appointments_review_effects() from public, anon, authenticated, service_role;
revoke execute on function public.list_salon_reviews(uuid, text, text, int) from public, anon, service_role;
revoke execute on function public.save_review_reply(uuid, text) from public, anon, service_role;
revoke execute on function public.delete_review_reply(uuid) from public, anon, service_role;
revoke execute on function public.request_review_analysis(uuid, public.review_report_reason, text) from public, anon, service_role;
revoke execute on function public.admin_list_review_reports(public.review_report_status) from public, anon, service_role;
revoke execute on function public.admin_take_down_review(uuid, text) from public, anon, service_role;
revoke execute on function public.admin_restore_review(uuid) from public, anon, service_role;
revoke execute on function public.admin_take_down_review_photo(uuid, text) from public, anon, service_role;
revoke execute on function public.admin_restore_review_photo(uuid) from public, anon, service_role;
revoke execute on function public.admin_dismiss_review_report(uuid, text) from public, anon, service_role;

grant execute on function public.list_salon_reviews(uuid, text, text, int) to authenticated;
grant execute on function public.save_review_reply(uuid, text) to authenticated;
grant execute on function public.delete_review_reply(uuid) to authenticated;
grant execute on function public.request_review_analysis(uuid, public.review_report_reason, text) to authenticated;
grant execute on function public.admin_list_review_reports(public.review_report_status) to authenticated;
grant execute on function public.admin_take_down_review(uuid, text) to authenticated;
grant execute on function public.admin_restore_review(uuid) to authenticated;
grant execute on function public.admin_take_down_review_photo(uuid, text) to authenticated;
grant execute on function public.admin_restore_review_photo(uuid) to authenticated;
grant execute on function public.admin_dismiss_review_report(uuid, text) to authenticated;
