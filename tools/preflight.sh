#!/usr/bin/env bash
# Local readiness check only. This script never opens, copies, patches, or uploads a ROM.
set -u

missing=0
optional_missing=0
rom_path="${1:-}"

check_command() {
  local name="$1"
  local required="$2"
  if command -v "$name" >/dev/null 2>&1; then
    printf '[OK]      %s: %s\n' "$name" "$(command -v "$name")"
  elif [ "$required" = "yes" ]; then
    printf '[MISSING] %s (required)\n' "$name"
    missing=$((missing + 1))
  else
    printf '[OPTIONAL] %s not found\n' "$name"
    optional_missing=$((optional_missing + 1))
  fi
}

echo "NSMB CO-OP / BUILD 003 ENVIRONMENT PREFLIGHT"
echo "This is a local diagnostic. It does not build or modify a game image."
echo

check_command git yes
check_command arm-none-eabi-gcc yes
check_command ncpatcher yes
check_command nsmbtool yes
check_command xdelta3 no

if [ -n "${NSMB_NITRO_ROOT:-}" ] && [ -d "$NSMB_NITRO_ROOT" ]; then
  printf '[OK]      NSMB_NITRO_ROOT directory is set\n'
else
  printf '[MISSING] NSMB_NITRO_ROOT must point to your locally supplied, authorized Nitro SDK headers\n'
  missing=$((missing + 1))
fi

if [ -n "$rom_path" ]; then
  if [ -f "$rom_path" ] && [ -r "$rom_path" ]; then
    printf '[OK]      ROM path exists and is readable (file contents not inspected)\n'
  else
    printf '[MISSING] supplied ROM path is not a readable file\n'
    missing=$((missing + 1))
  fi
else
  echo '[INFO]    No ROM path supplied. Pass a path only on your own trusted local device.'
fi

echo
printf 'Required checks missing: %s\n' "$missing"
printf 'Optional tools missing:  %s\n' "$optional_missing"

if [ "$missing" -eq 0 ]; then
  echo 'PREFLIGHT RESULT: READY FOR A MANUAL BUILD ATTEMPT'
  echo 'This does not prove that the ROM, SDK headers, or final build are valid.'
  exit 0
fi

echo 'PREFLIGHT RESULT: NOT READY'
echo 'Install/configure the missing dependencies locally, then run this check again.'
exit 1
