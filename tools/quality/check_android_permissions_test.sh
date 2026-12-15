#!/usr/bin/env bash
# Tests for check_android_permissions.sh with the example manifests in
# fixtures/ (spec 006, T067; spec 007, T107; spec 010, T114). Runs in a second, with no
# Android SDK:
#   tools/quality/check_android_permissions_test.sh
set -uo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
check="$here/check_android_permissions.sh"
fixtures="$here/fixtures"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
failures=0

indent() {
  local line
  while IFS= read -r line; do printf '  %s\n' "$line"; done <<<"$1"
}

expect() {
  local name="$1" want="$2" file="$3"
  shift 3
  local out code
  out="$(bash "$check" "$file" 2>&1)"
  code=$?
  if [[ $code -ne $want ]]; then
    echo "FALHOU: $name (saída $code, esperada $want)"
    indent "$out"
    failures=$((failures + 1))
    return
  fi
  local text
  for text in "$@"; do
    if ! grep -qF -- "$text" <<<"$out"; then
      echo "FALHOU: $name (faltou na saída: $text)"
      indent "$out"
      failures=$((failures + 1))
      return
    fi
  done
  echo "ok: $name"
}

expect "manifesto permitido passa" 0 "$fixtures/android_manifest_ok.xml" \
  "Permissões do Android em ordem (10)"

expect "AD_ID e alarme exato falham" 1 "$fixtures/android_manifest_bad.xml" \
  "com.google.android.gms.permission.AD_ID" \
  "android.permission.SCHEDULE_EXACT_ALARM" \
  "android.permission.USE_EXACT_ALARM"

expect "manifesto com a câmera das avaliações passa" 0 \
  "$fixtures/android_manifest_camera.xml" \
  "Permissões do Android em ordem (11)" "android.permission.CAMERA"

sed 's#android.permission.CAMERA#android.permission.READ_MEDIA_IMAGES#' \
  "$fixtures/android_manifest_camera.xml" > "$tmp/media.xml"
expect "leitura de fotos do aparelho falha" 1 "$tmp/media.xml" \
  "Permissão fora da lista: android.permission.READ_MEDIA_IMAGES"

sed 's#android.permission.WAKE_LOCK#android.permission.READ_CONTACTS#' \
  "$fixtures/android_manifest_ok.xml" > "$tmp/unknown.xml"
expect "permissão fora da lista falha" 1 "$tmp/unknown.xml" \
  "Permissão fora da lista: android.permission.READ_CONTACTS"

sed 's#br.com.horelia.cliente.stg.DYNAMIC#com.example.other.DYNAMIC#g' \
  "$fixtures/android_manifest_ok.xml" > "$tmp/foreign_receiver.xml"
expect "permissão de receptor de outro app falha" 1 "$tmp/foreign_receiver.xml" \
  "com.example.other.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION"

expect "deep link do Flutter desligado passa" 0 "$fixtures/android_manifest_ok.xml" \
  "Deep link do Flutter desligado na MainActivity."

sed '/flutter_deeplinking_enabled/,+1d' \
  "$fixtures/android_manifest_ok.xml" > "$tmp/deeplink_missing.xml"
expect "MainActivity sem a meta-data do deep link falha" 1 \
  "$tmp/deeplink_missing.xml" \
  "A MainActivity precisa de flutter_deeplinking_enabled = false" "achado: \"nada\""

sed '/flutter_deeplinking_enabled/{n;s#"false"#"true"#}' \
  "$fixtures/android_manifest_ok.xml" > "$tmp/deeplink_on.xml"
expect "deep link do Flutter ligado falha" 1 "$tmp/deeplink_on.xml" \
  "achado: \"true\""

expect "manifesto que não existe falha" 2 "$tmp/missing.xml" \
  "Manifesto final do Android não encontrado"

printf '<manifest package="br.com.horelia.cliente.stg"/>\n' > "$tmp/empty.xml"
expect "manifesto sem permissão falha" 2 "$tmp/empty.xml" \
  "Nenhuma permissão encontrada"

if [[ $failures -ne 0 ]]; then
  echo "$failures teste(s) falharam."
  exit 1
fi
echo "Todos os testes da checagem do manifesto passaram."
