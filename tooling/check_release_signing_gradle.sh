#!/usr/bin/env bash
# Exercise the real Gradle fail-closed guard. Run in an Android CI job with
# Gradle and local.properties available; no production key is used.
set -euo pipefail

ROOT=$(CDPATH= cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
ANDROID="$ROOT/app/android"
KEY="$ANDROID/key.properties"
TMP_KEY=$(mktemp)
cleanup() {
  rm -f "$KEY" "$TMP_KEY"
}
trap cleanup EXIT

run_release() {
  local label=$1
  set +e
  output=$(cd "$ANDROID" && gradle :app:assembleArm64Release -x :app:compileFlutterBuildArm64Release 2>&1)
  status=$?
  set -e
  if [[ $status -eq 0 ]]; then
    printf 'release signing check: %s unexpectedly succeeded\n' "$label" >&2
    exit 1
  fi
  if ! grep -Fq "Release signing is not configured" <<<"$output"; then
    printf 'release signing check: %s did not fail with the expected message\n' "$label" >&2
    printf '%s\n' "$output" | tail -30 >&2
    exit 1
  fi
  printf 'release signing check: %s failed closed\n' "$label"
}

rm -f "$KEY"
run_release "missing key.properties"

cat >"$KEY" <<EOF
storeFile=$TMP_KEY
storePassword=test-only
keyAlias=test-only
keyPassword=test-only
EOF
run_release "missing keystore"

cat >"$KEY" <<EOF
storeFile=$TMP_KEY
keyAlias=test-only
keyPassword=test-only
EOF
run_release "missing password"

cat >"$KEY" <<EOF
storeFile=$TMP_KEY
storePassword=test-only
keyPassword=test-only
EOF
run_release "missing alias"
