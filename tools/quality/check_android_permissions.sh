#!/usr/bin/env bash
# Fails when the merged Android manifest of the client app asks for a
# permission outside the allowed list, or when its main activity lets Flutter
# open a route from an outside intent (spec 010, T114) (spec 006, FR-012 and SC-008; research
# R16; ADR-0033). Google libraries can add permissions to the final manifest
# without notice in an update; the main.yml stg build runs this check right
# after `flutter build apk --flavor stg`.
#
# Usage:
#   tools/quality/check_android_permissions.sh [merged AndroidManifest.xml]
# Without an argument, it reads the manifest Gradle merged for the stg release
# build under apps/cliente/build/app/intermediates/merged_manifests/stgRelease/.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# Never allowed, even if someone adds them to the list below: no exact alarms
# (the tray uses timeoutAfter, research R18) and no advertising id.
forbidden=(
  android.permission.SCHEDULE_EXACT_ALARM
  android.permission.USE_EXACT_ALARM
  com.google.android.gms.permission.AD_ID
)

# What the app may ask for. Anything else fails the build: adding a permission
# is a decision recorded in a spec or ADR, then a line here. The Firebase lines
# come from research R16 and are checked against the real stg build once the
# push manifest (T039 of spec 006) is in main.
allowed=(
  # Supabase, Sentry, PostHog and Firebase.
  android.permission.INTERNET
  android.permission.ACCESS_NETWORK_STATE
  # Places near the client, only while the app is in use (spec 004, ADR-0028).
  android.permission.ACCESS_COARSE_LOCATION
  android.permission.ACCESS_FINE_LOCATION
  # Push on Android 13+ (spec 006, ADR-0033).
  android.permission.POST_NOTIFICATIONS
  # Normal permissions firebase_messaging adds to receive a message.
  android.permission.WAKE_LOCK
  com.google.android.c2dm.permission.RECEIVE
  # Declared by androidx.biometric through flutter_secure_storage (session
  # storage). Normal-level, no prompt; the app does not use biometrics.
  android.permission.USE_BIOMETRIC
  android.permission.USE_FINGERPRINT
  # Taking a review photo, asked only on the "Tirar foto" tap (spec 007,
  # ADR-0035). The system photo picker needs no storage permission.
  android.permission.CAMERA
)

manifest="${1:-}"
if [[ -z "$manifest" ]]; then
  dir="$root/apps/cliente/build/app/intermediates/merged_manifests/stgRelease"
  if [[ -d "$dir" ]]; then
    manifest="$(find "$dir" -name AndroidManifest.xml -print | sort | head -n 1)"
  fi
fi
if [[ -z "$manifest" || ! -f "$manifest" ]]; then
  echo "Manifesto final do Android não encontrado. Rode antes: flutter build apk --release --flavor stg (em apps/cliente)." >&2
  exit 2
fi

# One line per element, so attributes split over several lines still match.
flat="$(tr '\n\r\t' '   ' < "$manifest")"

package="$(grep -oE '<manifest[^>]*>' <<<"$flat" | grep -oE ' package="[^"]+"' | head -n 1 | cut -d'"' -f2 || true)"

# <uses-permission> and <uses-permission-sdk-23>; the name may come in any
# attribute position.
mapfile -t permissions < <(
  grep -oE '<uses-permission(-sdk-23)?[[:space:]][^>]*>' <<<"$flat" |
    grep -oE 'android:name="[^"]+"' | cut -d'"' -f2 | sort -u
)

if [[ ${#permissions[@]} -eq 0 ]]; then
  echo "Nenhuma permissão encontrada em $manifest: o arquivo não parece um manifesto final do app." >&2
  exit 2
fi

contains() {
  local needle="$1"
  shift
  local item
  for item in "$@"; do
    [[ "$item" == "$needle" ]] && return 0
  done
  return 1
}

failed=0
for permission in "${permissions[@]}"; do
  if contains "$permission" "${forbidden[@]}"; then
    echo "Permissão proibida no manifesto: $permission (spec 006, FR-012; ADR-0033)." >&2
    failed=1
  elif contains "$permission" "${allowed[@]}"; then
    continue
  elif [[ -n "$package" && "$permission" == "$package.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION" ]]; then
    # Declared by androidx.core for the app's own receivers; scoped to the
    # app id, it grants nothing to anyone else.
    continue
  else
    echo "Permissão fora da lista: $permission. Se ela é necessária, registre o motivo numa spec ou ADR e some à lista em tools/quality/check_android_permissions.sh." >&2
    failed=1
  fi
done

# The main activity is exported: Flutter must not turn the data of an outside
# intent into a route (spec 010, T114). A real link comes with its own
# intent-filter and a review of the router.
activity="$(grep -oP '<activity\b[^>]*android:name="[^"]*\.MainActivity"[^>]*>.*?</activity>' <<<"$flat" | head -n 1 || true)"
deeplinking="$(grep -oP '<meta-data\b[^>]*android:name="flutter_deeplinking_enabled"[^>]*>' <<<"$activity" |
  grep -oP 'android:value="[^"]*"' | cut -d'"' -f2 | head -n 1 || true)"
if [[ "$deeplinking" != "false" ]]; then
  echo "A MainActivity precisa de flutter_deeplinking_enabled = false (spec 010, T114); achado: \"${deeplinking:-nada}\"." >&2
  failed=1
fi

if [[ $failed -ne 0 ]]; then
  echo "Manifesto lido: $manifest" >&2
  exit 1
fi
echo "Permissões do Android em ordem (${#permissions[@]}): ${permissions[*]}"
echo "Deep link do Flutter desligado na MainActivity."
