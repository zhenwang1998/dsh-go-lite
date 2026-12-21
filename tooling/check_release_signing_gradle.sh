#!/usr/bin/env bash
# Exercise the real Gradle fail-closed guard. Run in an Android CI job with
# Gradle and local.properties available; no production key is used.
set -euo pipefail

ROOT=$(CDPATH= cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
ANDROID="$ROOT/app/android"
KEY="$ANDROID/key.properties"
TMP_KEY=$(mktemp)
TMP_MISSING=$(mktemp)
rm -f "$TMP_MISSING"
TMP_JKS=$(mktemp --suffix=.jks)
TMP_SIGN_LOG=$(mktemp)
rm -f "$TMP_JKS"
cleanup() {
  rm -f "$KEY" "$TMP_KEY" "$TMP_MISSING" "$TMP_JKS" "$TMP_SIGN_LOG"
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
storeFile=$TMP_MISSING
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

# Complete configuration with a disposable test keystore. This is not a
# production key and is deleted by the trap.
keytool -genkeypair -keystore "$TMP_JKS" -storepass test-only -keypass test-only \
  -alias test-only -keyalg RSA -keysize 2048 -validity 1 -dname "CN=DSH Go Lite test" >/dev/null 2>&1
cat >"$KEY" <<EOF
storeFile=$TMP_JKS
storePassword=test-only
keyAlias=test-only
keyPassword=test-only
EOF
signing_task=$(cd "$ANDROID" && gradle --console=plain :app:tasks --all 2>/dev/null | awk '$1 ~ /^validateSigning.*Release$/ {print $1; exit}')
if [[ -z "$signing_task" ]]; then
  echo "release signing check: no validateSigning*Release task found" >&2
  exit 1
fi
if ! (cd "$ANDROID" && gradle --console=plain ":app:$signing_task" >"$TMP_SIGN_LOG" 2>&1); then
  echo "release signing check: complete test configuration failed $signing_task" >&2
  tail -40 "$TMP_SIGN_LOG" >&2
  exit 1
fi
printf 'release signing check: complete test configuration validated (%s)\n' "$signing_task"
