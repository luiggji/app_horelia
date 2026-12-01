#!/usr/bin/env bash
# The end-to-end suites, with the Android emulator up (the emulator step of
# .github/workflows/e2e.yml; also by hand, with an emulator, the local stack,
# the bridge and the config/e2e.json of both apps, as e2e.yml writes them):
#
#   1. Patrol: every test of apps/cliente/integration_test but the paired one
#      (specs 003 and 005: E1 to E11, E20 to E23);
#   2. E24 and E25: Negócios in Chrome (`flutter drive`) and the Patrol test
#      of the app at the same time; they meet through the bridge. With
#      E2E_CROSS=solo in config/e2e.json each side runs alone (research R24,
#      plan B), still side by side.
#
# Every suite runs even when one before failed; the exit code says whether
# all passed. Run from the repository root: bash tools/e2e/run.sh
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
LOGS="${E2E_LOGS:-$ROOT/build/e2e}"
mkdir -p "$LOGS"
status=0

cd "$ROOT/apps/cliente"
suite="$(find integration_test -name '*_test.dart' ! -name 'e24_e25_cross_test.dart' | sort | paste -sd, -)"

# `run.sh --build`: only build the app and the test bundle of the suite
# below, before the emulator boots (e2e.yml), so `patrol test` then finds
# the Gradle build up to date instead of building it again.
if [ "${1:-}" = "--build" ]; then
  echo "e2e: building the Patrol suite: $suite"
  exec patrol build android --flavor dev --dart-define-from-file=config/e2e.json --target "$suite"
fi

# The whole logcat of the run goes to the artifact; the errors of the app
# (Flutter and the Dart side) are printed at the end, so a failure that the
# screen alone does not explain can be read in the job log.
adb logcat -c 2>/dev/null || true
adb logcat -v time >"$LOGS/logcat.txt" 2>&1 &
logcat=$!

echo "e2e: Patrol suite: $suite"
patrol test --flavor dev --dart-define-from-file=config/e2e.json --target "$suite" || status=1

echo "e2e: E24 and E25 (Chrome and the emulator)"
chromedriver="${CHROMEWEBDRIVER:+$CHROMEWEBDRIVER/}chromedriver"
"$chromedriver" --port=4444 >"$LOGS/chromedriver.log" 2>&1 &
driver=$!
(
  cd "$ROOT/apps/negocios" &&
    flutter drive --no-pub \
      --driver=test_driver/integration_test.dart \
      --target=integration_test/e24_e25_agenda_live_test.dart \
      -d web-server --browser-name=chrome \
      --dart-define-from-file=config/e2e.json
) >"$LOGS/negocios-web.log" 2>&1 &
web=$!
patrol test --flavor dev --dart-define-from-file=config/e2e.json \
  --target integration_test/agenda/e24_e25_cross_test.dart || status=1
if ! wait "$web"; then
  status=1
fi
echo "e2e: web side (last lines; the whole log is in the artifact):"
tail -n 40 "$LOGS/negocios-web.log"
kill "$driver" 2>/dev/null || true
kill "$logcat" 2>/dev/null || true

echo "e2e: errors in the logcat of the app (last 200; the whole logcat is in the artifact):"
grep -E ' [EW]/flutter|AppFailure|Exception|PostgrestException|AuthException' "$LOGS/logcat.txt" |
  grep -vE 'WaitUntilVisibleTimeoutException|patrol_finders|flutter_test/src' | tail -n 200 || true

exit "$status"
