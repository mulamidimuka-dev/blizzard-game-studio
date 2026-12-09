#!/usr/bin/env bash
set -Eeuo pipefail
readonly UPSTREAM_PIN="92b1a14d396ecfe900727b129a1bfcdb9b4e8fa5"
readonly EXPECTED_SIZE="33554432"
readonly EXPECTED_MD5="a2ddba012e5c3c2096d0be57cc273be5"
readonly EXPECTED_SHA1="a22713711b5cd58dfbafc9688dadea66c59888ce"
readonly EXPECTED_SHA256="9f67fef1b4c73e966767f6153431ada3751dc1b0da2c70f386c14a5e3017f354"
usage() { printf '%s\n' 'Usage: scripts/preflight-build.sh --rom /absolute/path/to/clean.nds [--variant fr] [--build]' 'Default: preflight only. --build runs reference sync and NCPatcher after all checks.'; }
fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
note() { printf '%s\n' "$*"; }
rom=""
variant="fr"
do_build=0
while (($#)); do
  case "$1" in
    --rom) (($# >= 2)) || fail "--rom needs a path"; rom="$2"; shift 2 ;;
    --variant) (($# >= 2)) || fail "--variant needs a value"; variant="$2"; shift 2 ;;
    --build) do_build=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) fail "Unknown argument: $1" ;;
  esac
done
[[ -n "$rom" ]] || { usage >&2; fail "ROM path is required."; }
[[ "$rom" = /* ]] || fail "Use an absolute ROM path."
[[ -f "$rom" && -r "$rom" ]] || fail "ROM file is missing or unreadable."
case "$variant" in en|fr|de|it|es|ja|ko|zh|pt) ;; *) fail "Unsupported language variant: $variant" ;; esac
command -v git >/dev/null 2>&1 || fail "git is missing."
repo_root="$(git rev-parse --show-toplevel 2>/dev/null)" || fail "Run from inside the BGS Git worktree."
upstream_dir="$repo_root/vendor/nsmb-coop"
[[ -d "$upstream_dir/.git" || -f "$upstream_dir/.git" ]] || fail "Upstream submodule is not initialized."
rom_real="$(cd "$(dirname "$rom")" && pwd -P)/$(basename "$rom")"
case "$rom_real" in "$repo_root"/*) fail "Keep the ROM outside the Git worktree." ;; esac
nitro_root="\${NSMB_NITRO_ROOT:-}"
[[ -n "$nitro_root" ]] || fail "NSMB_NITRO_ROOT is not set."
[[ -d "$nitro_root/include" ]] || fail "NSMB_NITRO_ROOT must contain include/."
nitro_real="$(cd "$nitro_root" && pwd -P)"
case "$nitro_real" in "$repo_root"/*) fail "Keep private Nitro headers outside the Git worktree." ;; esac
for tool in arm-none-eabi-gcc arm-none-eabi-g++ arm-none-eabi-as arm-none-eabi-ld nsmbtool ncpatcher; do
  command -v "$tool" >/dev/null 2>&1 || fail "Required tool missing from PATH: $tool"
done
actual_upstream="$(git -C "$upstream_dir" rev-parse HEAD)"
[[ "$actual_upstream" = "$UPSTREAM_PIN" ]] || fail "Upstream commit mismatch: expected $UPSTREAM_PIN, got $actual_upstream."
actual_size="$(wc -c < "$rom" | tr -d '[:space:]')"
[[ "$actual_size" = "$EXPECTED_SIZE" ]] || fail "ROM size mismatch: expected $EXPECTED_SIZE bytes, got $actual_size."
hash_line="$(sha256sum "$rom")"; actual_sha256="\${hash_line%% *}"
[[ "$actual_sha256" = "$EXPECTED_SHA256" ]] || fail "ROM SHA-256 mismatch."
hash_line="$(sha1sum "$rom")"; actual_sha1="\${hash_line%% *}"
[[ "$actual_sha1" = "$EXPECTED_SHA1" ]] || fail "ROM SHA-1 mismatch."
hash_line="$(md5sum "$rom")"; actual_md5="\${hash_line%% *}"
[[ "$actual_md5" = "$EXPECTED_MD5" ]] || fail "ROM MD5 mismatch."
if command -v crc32 >/dev/null 2>&1; then
  actual_crc="$(crc32 "$rom" | tr '[:upper:]' '[:lower:]')"
  [[ "$actual_crc" = "0197576a" ]] || fail "ROM CRC32 mismatch."
else
  note "NOTICE: crc32 utility not installed; optional CRC32 check skipped."
fi
note "PASS: source pin, tool presence, local Nitro path and ROM identity."
note "ROM path is not printed. Upstream commit: $actual_upstream"
note "Variant: $variant"
if ((do_build)); then
  cd "$upstream_dir"
  nsmbtool reference sync
  ncpatcher build --variant "$variant" --rom "$rom"
  note "NCPatcher returned success. Inspect build/nds/rom_\${variant}.nds locally."
else
  note "Preflight complete. No compilation started; use --build to compile."
fi
