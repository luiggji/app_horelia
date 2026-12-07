-- The detail of a time for the salon (contracts/rpc-salao.md,
-- get_salon_appointment): each service item also brings its service_id, so
-- the Remarcar of Horélia Negócios lists only who does each service. One more
-- key; nothing else of the answer changes. Recreated from M3 of this spec
-- (20261204120500), the latest definition.

create or replace function private.salon_appointment_at(p_appointment_id uuid, p_now timestamptz)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_role text := private.assert_staff_action(p_appointment_id, '{owner,manager,professional}');
  v_row public.appointments;
  v_mine uuid;
  v_open boolean;
begin
  select * into v_row from public.appointments a where a.id = p_appointment_id;
  select s.id into v_mine from public.staff_members s
  where s.establishment_id = v_row.establishment_id and s.profile_id = (select auth.uid()) and s.active;
  v_open := v_row.status in ('confirmed', 'attendance_confirmed');

  return jsonb_build_object(
    'appointment', jsonb_build_object(
      'id', v_row.id,
      'establishment_id', v_row.establishment_id,
      'timezone', (select e.timezone from public.establishments e where e.id = v_row.establishment_id),
      'starts_at', v_row.starts_at,
      'ends_at', v_row.ends_at,
      'status', v_row.status,
      'attendance', private.attendance_label(v_row, p_now),
      'note', v_row.note,
      -- The reason the client gave when she cancelled (CLI-42).
      'client_reason', v_row.cancellation_reason,
      'flags', coalesce((
        select jsonb_agg(distinct f)
        from public.appointment_items i, jsonb_array_elements_text(private.appointment_flags(i, p_now)) as f
        where i.appointment_id = v_row.id
      ), '[]'::jsonb),
      'client', (
        select jsonb_build_object('name', k ->> 'name', 'whatsapp_e164', k ->> 'whatsapp_e164',
          'has_app', (k ->> 'has_app')::boolean)
        from private.client_contact(v_row.client_id) as k
      ),
      'client_id', v_row.client_id,
      'source', v_row.source,
      'fit_in', v_row.fit_in,
      'booked_by_name', (select p.full_name from public.profiles p where p.id = v_row.booked_by),
      'staff_note', v_row.staff_note
    ),
    -- The professional sees only her services.
    'items', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', i.id, 'service_id', i.service_id, 'service_name', i.service_name,
        'variant_name', i.variant_name,
        'addon_names', to_jsonb(i.addon_names), 'staff_member_id', i.staff_member_id,
        'staff_display_name', s.display_name, 'starts_at', i.starts_at, 'ends_at', i.ends_at,
        'buffer_minutes', i.buffer_after_minutes
      ) order by i.position)
      from public.appointment_items i
      join public.staff_members s on s.id = i.staff_member_id
      where i.appointment_id = v_row.id and (v_role <> 'professional' or i.staff_member_id = v_mine)
    ), '[]'::jsonb),
    'history', coalesce((
      select jsonb_agg(jsonb_build_object(
        'at', l.created_at,
        'actor_role', l.actor_capacity,
        'actor_name', case when l.actor_capacity in ('owner', 'manager', 'professional') then p.full_name end,
        -- The names the app maps (contracts/rpc-salao.md, notes).
        'action', case
          when l.action = 'appointment.created' and coalesce((l.new_data ->> 'fit_in')::boolean, false) then 'appointment.fit_in'
          when l.action = 'appointment.created' and l.new_data ->> 'source' = 'establishment' then 'appointment.booked_by_establishment'
          when l.action = 'appointment.created' then 'appointment.booked'
          when l.action = 'appointment.status_changed'
            and l.old_data ->> 'status' in ('completed', 'no_show')
            and l.new_data ->> 'status' in ('completed', 'no_show') then 'appointment.corrected'
          when l.action = 'appointment.status_changed' then 'appointment.' || (l.new_data ->> 'status')
          else l.action
        end,
        'from_status', l.old_data ->> 'status',
        'to_status', l.new_data ->> 'status',
        'late', coalesce((l.new_data ->> 'late')::boolean, (l.new_data ->> 'cancelled_late')::boolean, false),
        'reason', l.reason
      ) || case when l.action = 'appointment.rescheduled_by_establishment' then jsonb_build_object(
          'from_staff', l.old_data -> 'staff', 'to_staff', l.new_data -> 'staff') else '{}'::jsonb end
      order by l.created_at, l.action)
      from public.audit_log l
      left join public.profiles p on p.id = l.actor_id
      where l.table_name = 'appointments' and l.record_id = v_row.id
    ), '[]'::jsonb),
    -- Regra 17: the screen shows only what the server allows now.
    'actions', jsonb_build_object(
      'can_cancel', v_open and p_now < v_row.starts_at,
      'can_complete', v_open and p_now >= v_row.starts_at,
      'can_mark_no_show', v_open and p_now >= v_row.starts_at + make_interval(mins => v_row.late_tolerance_minutes),
      'can_correct', v_role in ('owner', 'manager') and v_row.status in ('completed', 'no_show')
        and p_now <= v_row.starts_at + interval '7 days',
      'can_reschedule', v_open and p_now < v_row.starts_at
        and exists (select 1 from public.establishments e where e.id = v_row.establishment_id and e.status = 'approved')
        and (v_role in ('owner', 'manager') or (v_mine is not null and not exists (
          select 1 from public.appointment_items i where i.appointment_id = v_row.id and i.staff_member_id <> v_mine))),
      'can_open_record', exists (
        select 1 from public.clients c
        left join public.profiles p on p.id = c.profile_id
        where c.id = v_row.client_id
          and c.erased_at is null and c.merged_into_client_id is null and p.deleted_at is null
          and (v_role in ('owner', 'manager') or c.id in (select private.my_client_ids_as_staff()))
      )
    )
  );
end;
$$;
