-- Spec 008 (Horélia Negócios: book for the client and her record), CLI-47
-- ("Juntar histórico"): the approved board shows the street and number of the
-- salon ("Rua das Acácias, 120 · Centro"), its initials and its color (the
-- ring of the logo, DS-02), and the answer of get_merge_request brought none
-- of them. The establishment of the answer gains three keys, computed as the
-- other answers of the client app already do:
-- - address_line: private.place_address_line, as the place of an
--   appointment, but null for whoever goes to the client, as the profile of
--   the place hides her street (get_place_profile, FR-047 of 004);
-- - initials: the ones the salon chose, or the ones suggested from its name;
-- - accent_color: the color of the salon, or null (the app takes its own).
-- Only private.merge_request_json changes (recreated from
-- 20261204120700); get_merge_request and its grant stay as they are.
-- FR-024 of 008; contracts/rpc-cliente.md, "Pedido de junção".

create or replace function private.merge_request_json(p_request public.client_merge_requests, p_now timestamptz)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', p_request.id,
    'state', private.merge_request_state(p_request, p_now),
    'establishment', jsonb_build_object(
      'id', e.id, 'name', e.name, 'logo_path', e.logo_path, 'district', e.district, 'city', e.city,
      'address_line', case when e.kind = 'home_service' then null else private.place_address_line(e) end,
      'initials', coalesce(e.initials, private.suggest_initials(e.name)),
      'accent_color', e.accent_color
    ),
    'completed_count', k.completed_count,
    'upcoming_count', k.upcoming_count,
    'expires_at', p_request.expires_at,
    'answered_at', p_request.responded_at,
    'timezone', e.timezone
  )
  from public.establishments e
  cross join lateral private.merge_counts(p_request.unlinked_client_id, p_now) as k
  where e.id = p_request.establishment_id;
$$;

revoke execute on function private.merge_request_json(public.client_merge_requests, timestamptz) from public, anon, authenticated, service_role;
