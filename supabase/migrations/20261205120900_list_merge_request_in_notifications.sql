-- Spec 008 (Horélia Negócios: booking for the client and the client
-- record), T123: the notice "Juntar o seu histórico" in the list of the
-- client carries its request (contracts/rpc-cliente.md, "Avisos novos na
-- lista do app"): `merge_request_id` in the `payload` of
-- `client_merge_request`, so the list opens CLI-47. The other kinds have no
-- `payload` and keep the answer of spec 005.
--
-- A piece of spec 008 numbered after the database of spec 010 on purpose: it
-- goes to `main` together with the database of spec 010, after it.
--
-- private.list_my_notifications_at: recreated from spec 005 (the only
-- definition before this one).

create or replace function private.list_my_notifications_at(p_limit int, p_before timestamptz, p_now timestamptz)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(x.item order by x.delivered_at desc, x.id), '[]'::jsonb)
  from (
    select n.id, n.delivered_at, jsonb_build_object(
      'id', n.id,
      'kind', n.kind,
      'title', n.title,
      'body', n.body,
      'delivered_at', n.delivered_at,
      'timezone', e.timezone,
      'read', n.read_at is not null,
      'place_slug', e.slug,
      'appointment_id', n.appointment_id,
      'has_offer', n.kind = 'waitlist_opening' and exists (
        select 1 from public.waitlist_entries w
        where w.id = n.waitlist_entry_id and w.status = 'active' and not private.waitlist_is_expired(w, p_now)
      )
    )
    -- Spec 008: only the request, never the rest of the payload.
    || case when n.kind = 'client_merge_request' then jsonb_build_object(
         'payload', jsonb_build_object('merge_request_id', n.payload ->> 'merge_request_id')
       ) else '{}'::jsonb end as item
    from public.notifications n
    join public.establishments e on e.id = n.establishment_id
    where n.audience = 'client'
      and n.recipient_profile_id = private.require_signed_in()
      and n.status = 'delivered'
      and (p_before is null or n.delivered_at < p_before)
    order by n.delivered_at desc, n.id
    limit least(greatest(coalesce(p_limit, 50), 1), 100)
  ) as x;
$$;
