# Spec 010 (FR-023, FR-025; ADR-0038; finding M2 of the audit F105): one
# code of the authenticator app, accepted by Auth for ten sessions at the
# same instant, opens only one. Each call of the function second-step
# records the time step of the code (public.use_second_step_code, as the
# service role) in one statement: exactly one passes, the other nine are
# refused, and one step is recorded. Uses the owner of salon A of the
# fixture; her factor and its row go with cleanup.psql (user_id, profile_id).
DIR="$WORK/37"
WHO37="$(ref owner:a)"
FACTOR37="$(sql -c "select gen_random_uuid()")"
sql -c "insert into auth.mfa_factors (id, user_id, friendly_name, factor_type, status, created_at, updated_at, secret)
        values ('$FACTOR37', '$WHO37', 'app', 'totp', 'verified', now(), now(), 'segredo')" >/dev/null
for n in $(seq 1 10); do
  job "$DIR/same" "$n" "$WHO37" "reset role;
set role service_role;
select 'used=' || public.use_second_step_code('$WHO37', '$FACTOR37');"
done
race "$DIR/same"
check "one code in ten sessions at once: only one passes" "$(count "$DIR/same" 'used=true')" 1
check "one code in ten sessions at once: nine refused" "$(count "$DIR/same" 'used=false')" 9
check "one code in ten sessions at once: one step recorded" \
  "$(sql -c "select count(*) from private.second_step_used_codes where profile_id = '$WHO37' and factor_id = '$FACTOR37'")" 1
