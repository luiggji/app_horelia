# Spec 010 (T047, SC-012, FR-060): one invitation accepted at once. Ten
# sessions of the invitee accept the same invitation by e-mail; ten people
# accept the same link; then ten sessions of the owner confirm it. Exactly
# one membership each time, and each record linked to one account, the
# others refused. Self-contained: its own salon and people (labels
# *:s33-N), removed by cleanup.psql.
DIR="$WORK/33"
setup8 s33-1
for n in $(seq 1 10); do account8 "s33-$n" "330$n"; done
OWNER="$(ref owner:s33-1)"
SALON="$(ref salon:s33-1)"
EMAIL="s33-1-$RUN@corrida.test"

# as_owner <statement>: one statement as the owner, answering one value.
as_owner() {
  psql "$DB_URL" -X -q -t -A <<SQL | tail -1
select set_config('request.jwt.claims', json_build_object('sub', '$OWNER', 'role', 'authenticated')::text, false) \g /dev/null
select set_config('request.jwt.claim.sub', '$OWNER', false) \g /dev/null
set role authenticated;
$1
SQL
}

# By e-mail: the invitation of Ana for the account of client s33-1.
INV="$(as_owner "select invitation_id from public.create_invitation('$SALON', 'professional', '$EMAIL', '$(rec ana s33-1)');")"
for n in $(seq 1 10); do
  job "$DIR/email" "$n" "$(ref client:s33-1)" "select public.accept_invitation('$INV');"
done
race "$DIR/email"
check "ten acceptances of one invitation by e-mail: one membership" \
  "$(sql -c "select count(*) from public.memberships where establishment_id = '$SALON' and profile_id = '$(ref client:s33-1)'")" 1
check "ten acceptances of one invitation by e-mail: the record has her account" \
  "$(sql -c "select count(*) from public.staff_members where id = '$(rec ana s33-1)' and profile_id = '$(ref client:s33-1)'")" 1
check "ten acceptances of one invitation by e-mail: nine refused" \
  "$(cat "$DIR/email"/*.out | grep -c -E 'invitation_not_pending|already_member' || true)" 9

# By link: the invitation of Juliana; ten people accept it, then ten
# sessions of the owner confirm it.
TOKEN="$(as_owner "select token from public.create_invitation('$SALON', 'professional', null, '$(rec juliana s33-1)');")"
for n in $(seq 2 10); do
  job "$DIR/link" "$n" "$(ref "client:s33-$n")" "select public.accept_invitation_link('$TOKEN');"
done
race "$DIR/link"
check "nine people on one link: one waits for the owner" \
  "$(sql -c "select count(*) from public.invitations where establishment_id = '$SALON' and status = 'awaiting_confirmation'")" 1
check "nine people on one link: eight refused" "$(count "$DIR/link" 'invitation_not_pending')" 8
LINK_INV="$(sql -c "select id from public.invitations where establishment_id = '$SALON' and status = 'awaiting_confirmation'")"
WHO="$(sql -c "select accepted_by from public.invitations where id = '$LINK_INV'")"
for n in $(seq 1 10); do
  job "$DIR/confirm" "$n" "$OWNER" "select public.confirm_invitation('$LINK_INV');"
done
race "$DIR/confirm"
check "ten confirmations of the owner: one membership" \
  "$(sql -c "select count(*) from public.memberships where establishment_id = '$SALON' and profile_id = '$WHO'")" 1
check "ten confirmations of the owner: the record has that account only" \
  "$(sql -c "select count(*) from public.staff_members where establishment_id = '$SALON' and profile_id = '$WHO'")" 1
check "ten confirmations of the owner: nine refused" "$(count "$DIR/confirm" 'invitation_not_pending')" 9
