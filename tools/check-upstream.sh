#!/usr/bin/env bash
set -euo pipefail

EXPECTED_UPSTREAM="92b1a14d396ecfe900727b129a1bfcdb9b4e8fa5"
SUBMODULE_PATH="vendor/nsmb-coop"

echo "[NSMB] Checking workspace files..."
test -f README.md
test -f docs/NSMB_COOP_BUILD_GUIDE.md
test -f .gitmodules

echo "[NSMB] Checking submodule registration..."
git config -f .gitmodules --get-regexp '^submodule\..*\.path$' | grep -F "$SUBMODULE_PATH" >/dev/null

echo "[NSMB] Checking submodule checkout..."
if [ ! -d "$SUBMODULE_PATH/.git" ] && [ ! -f "$SUBMODULE_PATH/.git" ]; then
  echo "ERROR: submodule is not initialized. Run: git submodule update --init --recursive" >&2
  exit 1
fi

ACTUAL_UPSTREAM="$(git -C "$SUBMODULE_PATH" rev-parse HEAD)"
if [ "$ACTUAL_UPSTREAM" != "$EXPECTED_UPSTREAM" ]; then
  echo "ERROR: upstream revision mismatch." >&2
  echo "Expected: $EXPECTED_UPSTREAM" >&2
  echo "Actual:   $ACTUAL_UPSTREAM" >&2
  exit 1
fi

echo "[NSMB] PASS: workspace structure and pinned upstream revision are valid."
echo "[NSMB] NOTE: this check does not compile or validate a Nintendo DS ROM."
