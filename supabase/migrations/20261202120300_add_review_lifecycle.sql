-- Spec 007 (favorites and reviews), migration M4: the review follows the
-- correction of a visit by the salon (spec 005 allows "concluído" to
-- "faltou" and back for 7 days), and the cards of "Anteriores" show her
-- review, whether she can still review and until when (CLI-40). The
-- invitation "Como foi?" is scheduled by M7, not here. US-072; FR-013,
-- FR-020, FR-021; research R5; answer P3 of the owner to the plan.

-- ---------------------------------------------------------------------------
-- The correction of the salon, in the same transaction (FR-013):
-- - completed to no_show: the review (live or taken down) is cancelled by
--   the no show, and the "Como foi?" not delivered yet is cancelled;
-- - no_show to completed: the review comes back as it was: taken down if
--   the admin had taken it down, replaced if she has another live review in
--   the salon, else published (answer P3).
-- The audit trigger of reviews writes each change.
-- ---------------------------------------------------------------------------

create function private.appointments_review_effects()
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
    update public.reviews r
    set status = 'cancelled_no_show'
    where r.appointment_id = new.id and r.status in ('published', 'taken_down');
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
      return null;
    end if;
    select r.id into v_live from public.reviews r
    where r.establishment_id = v_review.establishment_id and r.author_profile_id = v_review.author_profile_id
      and r.status = 'published' and r.id <> v_review.id;
    if v_live is not null then
      update public.reviews r set status = 'replaced', replaced_by_review_id = v_live where r.id = v_review.id;
    else
      update public.reviews r set status = 'published' where r.id = v_review.id;
    end if;
  end if;
  return null;
end;
$$;

create trigger appointments_review_effects
  after update of status on public.appointments
  for each row
  when (old.status is distinct from new.status)
  execute function private.appointments_review_effects();

-- ---------------------------------------------------------------------------
-- The cards of "Anteriores" (contracts/rpc-cliente.md, "Cartões de
-- Anteriores"): the shape of spec 005 moves aside under a new name, out of
-- the API, and the function of the same name and signature replaces its
-- rating (always null until now) with the rating of her live review, and
-- adds can_review and review_deadline (decided here, rule 17) and her review.
-- ---------------------------------------------------------------------------

alter function private.appointment_json(uuid, timestamptz) rename to appointment_json_without_review;

create function private.appointment_json(p_appointment_id uuid, p_now timestamptz)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.appointment_json_without_review(a.id, p_now) || jsonb_build_object(
    'rating', case when r.status = 'published' then r.rating end,
    'can_review', private.review_eligibility(a.id, a.client_profile_id, p_now) = 'ok',
    'review_deadline', private.review_deadline(a),
    'review', case when r.id is null then null else jsonb_build_object(
      'id', r.id,
      'status', r.status,
      'rating', r.rating,
      'published_at', r.published_at,
      'taken_down_reason', case when r.status = 'taken_down' then r.taken_down_reason end,
      'replaced_by_published_at', (select x.published_at from public.reviews x where x.id = r.replaced_by_review_id)
    ) end
  )
  from public.appointments a
  left join public.reviews r on r.appointment_id = a.id
  where a.id = p_appointment_id;
$$;

-- ---------------------------------------------------------------------------
-- Grants (contracts/policies.md)
-- ---------------------------------------------------------------------------

revoke execute on function private.appointments_review_effects() from public, anon, authenticated, service_role;
revoke execute on function private.appointment_json_without_review(uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.appointment_json(uuid, timestamptz) from public, anon, authenticated, service_role;
