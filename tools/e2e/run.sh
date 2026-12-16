#!/usr/bin/env bash
# The end-to-end suites, with the Android emulator up (the emulator step of
# .github/workflows/e2e.yml; also by hand, with an emulator, the local stack,
# the bridge and the config/e2e.json of both apps, as e2e.yml writes them):
#
#   1. Patrol: every test of apps/cliente/integration_test but the paired
#      ones (specs 003, 004, 005 and 007: E1 to E11, E26 and E27, E20 to
#      E23, E40 to E43);
#   2. the pairs, one after the other: Negócios in Chrome (`flutter drive`)
#      and the Patrol test of the app at the same time, meeting through the
#      bridge: E24 and E25 (the agenda live, spec 005) and E44 (the reply of
#      the salon to a review, spec 007). With E2E_CROSS=solo in
#      config/e2e.json each side runs alone (research R24 of spec 005, plan
#      B), still side by side;
#   3. Negócios alone in Chrome, one after the other, without the emulator:
#      E50 to E53 (the catalog and the team by the salon, spec 009). They
#      need SALON_SETTINGS_ENABLED=true in apps/negocios/config/e2e.json,
#      as e2e.yml writes it (never in the default of the app);
#   4. spec 008 (booking for the client and the client record): E60 and E61
#      in Chrome alone, then the pairs E62 (the salon books and moves a time
#      of Lívia) and E63 (the request to join her record of paper);
#   5. spec 010 (access and publishing), Negócios alone in Chrome: E70 (the
#      owner invitation up to the review), E71 (the team by e-mail and by
#      link), E72 (the second step and the salon computer; needs the Edge
#      Functions of the stack, for `second-step`), E73 (the new version,
#      built with NEGOCIOS_BUILD=7) and E74 (the browser notices: the
#      bridge allows the notifications in that Chrome and plays the push
#      service). E74 needs WEB_PUSH_VAPID_PUBLIC_KEY in
#      apps/negocios/config/e2e.json (any public key: nothing is sent to a
#      real push service), as e2e.yml writes it.
#
# One scenario that hangs cannot take the run: a watchdog gives each one
# E2E_SCENARIO_MINUTES (8 by default) from the moment Patrol starts it. When
# it runs out, the log says "e2e: TIMEOUT in <scenario>", the run stops, and
# the scenarios that had not started run again (one more build). The build
# before the first scenario gets E2E_BUILD_MINUTES (20).
#
# Every suite runs even when one before failed; the exit code says whether
# all passed. Run from the repository root:
#
#   bash tools/e2e/run.sh                      # everything, as the CI
#   bash tools/e2e/run.sh e4_saved_session     # only the files that match
#   bash tools/e2e/run.sh --build catalog/     # only build what that runs
#
# (a filter runs only Patrol scenarios whose file name contains it, and
# skips each pair and each Chrome scenario unless it matches its name:
# e24_e25, e44, e50_services, e51_team, e52_hours, e53_roles, e60_book,
# e61_fit_in, e62, e63, e70_owner, e71_team, e72_second_step,
# e73_new_version or e74_notices. `e5` runs E50 to E53 and also the Patrol E5
# (e5_back_to_origin); 'e5[0-3]' runs only E50 to E53, without the
# emulator. A scenario number in capitals names scenarios, not text: `E62`
# runs E62 alone, and `E6` the scenarios E60 to E69, never the Patrol E6;
# `E7` runs E70 to E74 in Chrome and the Patrol E75, `E72` only E72.)
#   6. E75 (spec 010, the entry check of the code request), last and alone,
#      with the stack restarted with the CAPTCHA of the Auth on and then
#      off again (run_captcha below).
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
LOGS="${E2E_LOGS:-$ROOT/build/e2e}"
SCENARIO_SECONDS=$((${E2E_SCENARIO_MINUTES:-8} * 60))
BUILD_SECONDS=$((${E2E_BUILD_MINUTES:-20} * 60))
APP_ID="br.com.horelia.cliente.dev"
mkdir -p "$LOGS"
status=0

cd "$ROOT/apps/cliente"
if [ "${1:-}" = "--build" ]; then filter="${2:-}"; else filter="${1:-}"; fi
# `E6` (one digit) is the family E60 to E69; `E62` (two) is that scenario.
# Both match a file or a name at the start of a word ("e62_...", "_e25_").
matches() {
  case "$filter" in
    E[0-9]) grep -E -- "(^|/|_)e${filter#E}[0-9]_" ;;
    E[0-9][0-9]) grep -E -- "(^|/|_)e${filter#E}_" ;;
    *) grep -- "$filter" ;;
  esac
}
all="$(find integration_test -name '*_test.dart' ! -name 'e24_e25_cross_test.dart' \
  ! -name 'e44_reply_cross_test.dart' ! -name 'e62_booked_by_salon_test.dart' \
  ! -name 'e63_merge_request_test.dart' ! -name 'e75_turnstile_test.dart' | sort)"
if [ -n "$filter" ]; then all="$(matches <<<"$all" || true)"; fi
suite="$(paste -sd, - <<<"$all")"

# `run.sh --build`: only build the app and the test bundle of the suite
# below, before the emulator boots (e2e.yml), so `patrol test` then finds
# the Gradle build up to date instead of building it again.
if [ "${1:-}" = "--build" ]; then
  if [ -z "$suite" ]; then
    echo "e2e: no Patrol scenario matches \"$filter\"; nothing to build"
    exit 0
  fi
  echo "e2e: building the Patrol suite: $suite"
  exec patrol build android --flavor dev --dart-define-from-file=config/e2e.json --target "$suite"
fi

# The name Patrol prints for a test file ("🧪 agenda.e20_book_test E20: …").
patrol_name() {
  local path="${1#integration_test/}"
  path="${path%.dart}"
  echo "${path//\//.}"
}

# Stops a Patrol run and what it left on the emulator.
stop_patrol() {
  kill -TERM -- "-$1" 2>/dev/null || true
  sleep 5
  kill -KILL -- "-$1" 2>/dev/null || true
  adb shell am force-stop "$APP_ID" >/dev/null 2>&1 || true
  adb shell am force-stop "$APP_ID.test" >/dev/null 2>&1 || true
  adb shell am force-stop androidx.test.orchestrator >/dev/null 2>&1 || true
}

# Runs `patrol test` on the comma list $1 under the watchdog, appending the
# output to $2. Returns 0 when Patrol passed, 1 when it failed, 2 when a
# scenario ran out of time (its file is then in $LOGS/timed_out).
watch_patrol() {
  local targets="$1" out="$2" started=0 seen=0 count last pid code
  : >"$LOGS/attempt.log"
  setsid patrol test --flavor dev --dart-define-from-file=config/e2e.json \
    --target "$targets" >"$LOGS/attempt.log" 2>&1 &
  pid=$!
  tail -n +1 -f "$LOGS/attempt.log" --pid="$pid" &
  started=$(date +%s)
  while kill -0 "$pid" 2>/dev/null; do
    sleep 10
    count=$(grep -c '^🧪 ' "$LOGS/attempt.log" || true)
    if [ "$count" != "$seen" ]; then
      seen=$count
      started=$(date +%s)
    fi
    local budget=$SCENARIO_SECONDS
    if [ "$seen" = 0 ]; then budget=$BUILD_SECONDS; fi
    if [ $(($(date +%s) - started)) -gt "$budget" ]; then
      last="$(grep '^🧪 ' "$LOGS/attempt.log" | tail -n 1 | cut -d' ' -f2-)"
      echo "e2e: TIMEOUT in ${last:-the build} after $((budget / 60)) minutes; stopping Patrol"
      echo "::error::e2e: TIMEOUT in ${last:-the build}"
      stop_patrol "$pid"
      wait "$pid" 2>/dev/null
      cat "$LOGS/attempt.log" >>"$out"
      echo "${last:-build}" >>"$LOGS/timed_out"
      return 2
    fi
  done
  wait "$pid"
  code=$?
  cat "$LOGS/attempt.log" >>"$out"
  [ "$code" = 0 ] && return 0
  return 1
}

# The whole logcat of the run goes to the artifact; the errors of the app
# (Flutter and the Dart side) are printed at the end, so a failure that the
# screen alone does not explain can be read in the job log.
adb logcat -c 2>/dev/null || true
adb logcat -v time >"$LOGS/logcat.txt" 2>&1 &
logcat=$!
: >"$LOGS/timed_out"
: >"$LOGS/patrol.log"

# E26 and E27 (spec 004) search the example sheet of the catalog: the
# bridge imports it once (a minute or two), here, out of the time of each
# scenario. A failure only warns: the scenario asks again and says why.
if grep -q 'catalog/' <<<"$suite"; then
  echo "e2e: importing the example sheet of the catalog"
  if answer="$(curl -sS -f -X POST --max-time 600 http://127.0.0.1:54399/catalog/sample)"; then
    echo "e2e: example sheet: $(jq -r '.state // "?"' <<<"$answer") ($(jq -r '.slugs | join(", ")' <<<"$answer"))"
  else
    echo "::warning::e2e: the example sheet did not import; see bridge.log"
  fi
fi

# The scenarios of the comma list $1 that never started in the last
# attempt (no "🧪 <name>" line).
not_started() {
  local file next=""
  for file in ${1//,/ }; do
    if ! grep -q "^🧪 $(patrol_name "$file") " "$LOGS/attempt.log"; then
      next="${next:+$next,}$file"
    fi
  done
  echo "$next"
}

# The suite, again without what already ran each time a scenario hangs.
# Once, also when Patrol failed with no scenario failing but some never
# started: the run of one scenario can vanish on the emulator (E10 in one
# round, E8 in another, each green alone), and Gradle then exits 1 while
# the summary counts only the others.
remaining="$suite"
vanished_once=0
while [ -n "$remaining" ]; do
  echo "e2e: Patrol suite: $remaining"
  watch_patrol "$remaining" "$LOGS/patrol.log"
  result=$?
  [ "$result" = 0 ] && break
  next="$(not_started "$remaining")"
  if [ "$result" = 1 ]; then
    if [ "$vanished_once" = 0 ] && [ -n "$next" ] && [ "$next" != "$remaining" ] &&
      ! grep -E '^❌ ' "$LOGS/attempt.log" | grep -qv '^❌ Failed:'; then
      vanished_once=1
      echo "::warning::e2e: Patrol failed with no scenario failing; never started: $next. Running them again."
      remaining="$next"
      continue
    fi
    status=1
    break
  fi
  status=1
  if [ "$next" = "$remaining" ]; then break; fi
  remaining="$next"
done

# A pair: $1 its name (for the filter and the logs), $2 the Patrol test of
# the app, $3 the test of Negócios in Chrome.
run_pair() {
  local name="$1" app="$2" web_target="$3" driver web
  if [ -n "$filter" ] && ! matches <<<"${name}_" >/dev/null; then return; fi
  echo "e2e: $name (Chrome and the emulator)"
  chromedriver="${CHROMEWEBDRIVER:+$CHROMEWEBDRIVER/}chromedriver"
  "$chromedriver" --port=4444 >"$LOGS/chromedriver-$name.log" 2>&1 &
  driver=$!
  # The web build takes a few minutes; the tests wait at most 10 minutes
  # (E24, E25) or 20 (E44, E62, E63) for each signal of the other side. CanvasKit
  # comes from the Flutter SDK, not from the CDN (gstatic), so a browser
  # without that host still draws the app.
  (
    cd "$ROOT/apps/negocios" &&
      timeout --kill-after=30s 30m flutter drive --no-pub --no-web-resources-cdn \
        --driver=test_driver/integration_test.dart \
        --target="$web_target" \
        -d web-server --browser-name=chrome \
        --dart-define-from-file=config/e2e.json
  ) >"$LOGS/negocios-web-$name.log" 2>&1 &
  web=$!
  watch_patrol "$app" "$LOGS/patrol.log" || status=1
  if ! wait "$web"; then
    status=1
  fi
  echo "e2e: web side of $name (last lines; the whole log is in the artifact):"
  tail -n 60 "$LOGS/negocios-web-$name.log"
  kill "$driver" 2>/dev/null || true
  wait "$driver" 2>/dev/null || true
}

# A scenario of Negócios alone in Chrome: $1 its name (for the filter and
# the logs), $2 the test, and what follows more options of `flutter drive`
# (E73: its build number). The time off, the times and the hours it needs
# are written by the test itself through the bridge.
run_web() {
  local name="$1" web_target="$2" driver
  shift 2
  if [ -n "$filter" ] && ! matches <<<"${name}_" >/dev/null; then return; fi
  echo "e2e: $name (Chrome)"
  chromedriver="${CHROMEWEBDRIVER:+$CHROMEWEBDRIVER/}chromedriver"
  "$chromedriver" --port=4444 >"$LOGS/chromedriver-$name.log" 2>&1 &
  driver=$!
  if ! (
    cd "$ROOT/apps/negocios" &&
      timeout --kill-after=30s 20m flutter drive --no-pub --no-web-resources-cdn \
        --driver=test_driver/integration_test.dart \
        --target="$web_target" \
        -d web-server --browser-name=chrome \
        --dart-define-from-file=config/e2e.json "$@"
  ) >"$LOGS/negocios-web-$name.log" 2>&1; then
    status=1
    echo "::error::e2e: $name failed in Chrome"
  fi
  echo "e2e: $name (last lines; the whole log is in the artifact):"
  tail -n 60 "$LOGS/negocios-web-$name.log"
  kill "$driver" 2>/dev/null || true
  wait "$driver" 2>/dev/null || true
}

run_pair e24_e25 integration_test/agenda/e24_e25_cross_test.dart \
  integration_test/e24_e25_agenda_live_test.dart
run_pair e44 integration_test/reviews/e44_reply_cross_test.dart \
  integration_test/e44_review_reply_test.dart
run_web e50_services integration_test/e50_services_test.dart
run_web e51_team integration_test/e51_team_test.dart
run_web e52_hours integration_test/e52_hours_test.dart
run_web e53_roles integration_test/e53_roles_test.dart
run_web e60_book integration_test/e60_book_for_client_test.dart
run_web e61_fit_in integration_test/e61_fit_in_new_client_test.dart
run_pair e62 integration_test/agenda/e62_booked_by_salon_test.dart \
  integration_test/e62_book_and_move_test.dart
run_pair e63 integration_test/agenda/e63_merge_request_test.dart \
  integration_test/e63_merge_request_test.dart
run_web e70_owner integration_test/e70_owner_invitation_test.dart
run_web e71_team integration_test/e71_team_access_test.dart
run_web e72_second_step integration_test/e72_second_step_test.dart
run_web e73_new_version integration_test/e73_new_version_test.dart \
  --dart-define=NEGOCIOS_BUILD=7
run_web e74_notices integration_test/e74_browser_notices_test.dart

# Restarts the local stack with the CAPTCHA of the Auth on ($1 = true) or
# off (false), from the repository root. The data stays: `supabase stop`
# keeps the volume and `start` does not seed it again. The services left
# out are the same as in e2e.yml.
restart_stack() {
  (
    cd "$ROOT" &&
      npx --no -- supabase stop >>"$LOGS/stack-restart.log" 2>&1 &&
      SUPABASE_AUTH_CAPTCHA_ENABLED="$1" npx --no -- supabase start \
        -x "${E2E_STACK_EXCLUDE:-studio,postgres-meta,imgproxy,logflare,vector,supavisor}" \
        >>"$LOGS/stack-restart.log" 2>&1
  )
}

# E75 (spec 010, T112): the entry check of the code request, with the
# CAPTCHA of the local Auth on and the test secret key of config.toml (the
# one that always passes; never a real key). Every other scenario asks for
# the code without a token, so E75 runs last and alone: the stack restarts
# with SUPABASE_AUTH_CAPTCHA_ENABLED=true, turnstile.html of Negócios is
# served at 127.0.0.1:54398 (the emulator reaches it as localhost:54398
# through adb reverse, TURNSTILE_PAGE_URL of config/e2e.json), and then the stack comes back
# without the CAPTCHA. The widget loads from challenges.cloudflare.com, and
# the Auth asks Cloudflare whether the token is good.
run_captcha() {
  local target="integration_test/e75_turnstile_test.dart" page
  if [ -n "$filter" ] && ! matches <<<"$target" >/dev/null; then return; fi
  echo "e2e: e75_turnstile (the CAPTCHA of the local Auth on)"
  if ! restart_stack true; then
    status=1
    echo "::error::e2e: the stack did not start with the CAPTCHA; see stack-restart.log"
    tail -n 40 "$LOGS/stack-restart.log"
    return
  fi
  python3 -m http.server 54398 --bind 127.0.0.1 \
    --directory "$ROOT/apps/negocios/web" >"$LOGS/turnstile-page.log" 2>&1 &
  page=$!
  # The phone opens the page as http://localhost:54398 (TURNSTILE_PAGE_URL
  # of config/e2e.json): localhost is a secure context for the web view,
  # which 10.0.2.2 over plain http is not.
  adb reverse tcp:54398 tcp:54398 >/dev/null 2>&1 ||
    echo "::warning::e2e: adb reverse of the turnstile page failed"
  watch_patrol "$target" "$LOGS/patrol.log" || status=1
  adb reverse --remove tcp:54398 >/dev/null 2>&1 || true
  kill "$page" 2>/dev/null || true
  wait "$page" 2>/dev/null || true
  # What the page and the Auth saw, for a failure to say where it stopped:
  # whether the phone loaded the page and its script, and what the Auth
  # answered about the token.
  echo "e2e: requests to the turnstile page (last 20):"
  tail -n 20 "$LOGS/turnstile-page.log" || true
  echo "e2e: what the Auth said about the captcha (last 20):"
  docker logs "$(docker ps --format '{{.Names}}' | grep '^supabase_auth_' | head -n 1)" 2>&1 |
    grep -iE 'captcha' | tail -n 20 || true
  if ! restart_stack false; then
    status=1
    echo "::error::e2e: the stack did not come back without the CAPTCHA; see stack-restart.log"
  fi
}
run_captcha
kill "$logcat" 2>/dev/null || true

if [ -s "$LOGS/timed_out" ]; then
  echo "e2e: scenarios that ran out of time:"
  sed 's/^/  - /' "$LOGS/timed_out"
fi
echo "e2e: summary of the Patrol runs:"
grep -E '^(✅|❌|⏩) ' "$LOGS/patrol.log" || true

echo "e2e: errors in the logcat of the app (last 200; the whole logcat is in the artifact):"
grep -E ' [EW]/flutter|AppFailure|Exception|PostgrestException|AuthException' "$LOGS/logcat.txt" |
  grep -vE 'WaitUntilVisibleTimeoutException|patrol_finders|flutter_test/src' | tail -n 200 || true

exit "$status"
