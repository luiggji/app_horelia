-- Spec 004 (catalog and team), migration C10: sending for review also needs
-- the catalog (FR-060, Q9a): a service done by an active professional, the
-- hours of the salon, a cover and a color. Same signature as spec 001, so
-- establishment_missing_requirements, submit_establishment_for_review and
-- approve_establishment check the eleven keys without changing shape. The
-- app translates each key through the ARB.

create or replace function private.missing_requirements(p_establishment_id uuid)
returns text[]
language sql
stable
set search_path = ''
as $$
  select array_remove(
    array[
      case when char_length(coalesce(e.name, '')) < 2 then 'name' end,
      case when p.document_type is null or p.document_number is null then 'document' end,
      case
        when e.postal_code is null or e.street is null or e.street_number is null
          or e.district is null or e.city is null or e.state is null then 'address'
      end,
      case when e.latitude is null or e.longitude is null then 'location' end,
      case when e.whatsapp_e164 is null then 'whatsapp' end,
      case when p.contact_email is null then 'contact_email' end,
      case when e.timezone is null then 'timezone' end,
      -- Spec 004.
      case when not exists (
        select 1 from public.services s
        where s.establishment_id = e.id and s.status = 'active' and s.deleted_at is null and s.taken_down_at is null
          and exists (
            select 1 from public.staff_services ss
            join public.staff_members m on m.id = ss.staff_member_id
            where ss.service_id = s.id and m.active
          )
      ) then 'service' end,
      case when not exists (select 1 from public.business_hours b where b.establishment_id = e.id)
        then 'business_hours' end,
      case when not exists (
        select 1 from public.catalog_photos c
        where c.establishment_id = e.id and c.kind = 'cover' and c.deleted_at is null and c.taken_down_at is null
      ) then 'cover' end,
      case when e.accent_color is null then 'accent_color' end
    ],
    null
  )
  from public.establishments e
  join public.establishments_private p on p.establishment_id = e.id
  where e.id = p_establishment_id;
$$;
