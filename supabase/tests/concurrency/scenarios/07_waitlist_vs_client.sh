# The client told by the waitlist confirms "Quero a vaga" while nine others
# book the same time: one appointment (FR-041, whoever confirms first).
DIR="$WORK/07"
START="$(at 7 '10:00')"
LINES="$(lines escova juliana a)"
TOLD="$(ref client:10)"
ENTRY="$(sql -c "insert into public.waitlist_entries (establishment_id, client_profile_id, local_date, periods, lines)
                 values ('$(ref salon:a)', '$TOLD', tests.agenda_day(7), '{morning}', $LINES) returning id" | head -1)"
job "$DIR" 0 "$TOLD" "select public.book_appointment(p_establishment_id => '$(ref salon:a)', p_lines => $LINES,
  p_starts_at => '$START', p_request_id => gen_random_uuid(), p_waitlist_entry_id => '$ENTRY');"
for n in $(seq 1 9); do
  job "$DIR" "$n" "$(ref "client:$n")" "$(book a "$LINES" "$START" "$(sql -c 'select gen_random_uuid()')")"
done
race "$DIR"
check "the waitlist against nine clients: one booked" "$(count "$DIR" '"display_status"')" 1
check "the waitlist against nine clients: one appointment of Juliana at 10h" \
  "$(sql -c "select count(*) from public.appointments a join public.appointment_items i on i.appointment_id = a.id
             where i.staff_member_id = '$(rec juliana a)' and a.starts_at = '$START' and a.status = 'confirmed'")" 1
