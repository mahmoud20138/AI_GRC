#!/usr/bin/env sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SUMS="$ROOT/release/SHA256SUMS"

if [ ! -f "$SUMS" ]; then
  echo "FAIL: checksum file not found: $SUMS" >&2
  exit 1
fi

EXPECTED=$(awk 'NR == 1 { print $1 }' "$SUMS")
ASSET=$(awk 'NR == 1 { $1=""; sub(/^[[:space:]]+/, ""); print }' "$SUMS")
ARCHIVE=${1:-"$ROOT/$ASSET"}

if [ ! -f "$ARCHIVE" ]; then
  echo "FAIL: release archive not found: $ARCHIVE" >&2
  exit 1
fi

if command -v sha256sum >/dev/null 2>&1; then
  ACTUAL=$(sha256sum "$ARCHIVE" | awk '{ print $1 }')
elif command -v shasum >/dev/null 2>&1; then
  ACTUAL=$(shasum -a 256 "$ARCHIVE" | awk '{ print $1 }')
else
  echo "FAIL: install sha256sum or shasum to verify the release." >&2
  exit 1
fi

EXPECTED_LOWER=$(printf '%s' "$EXPECTED" | tr '[:upper:]' '[:lower:]')
ACTUAL_LOWER=$(printf '%s' "$ACTUAL" | tr '[:upper:]' '[:lower:]')

if [ "$EXPECTED_LOWER" != "$ACTUAL_LOWER" ]; then
  echo "FAIL: SHA-256 mismatch." >&2
  echo "Expected: $EXPECTED" >&2
  echo "Received: $ACTUAL" >&2
  exit 1
fi

echo "PASS: release integrity verified."
echo "Archive: $ARCHIVE"
echo "SHA-256: $ACTUAL"
