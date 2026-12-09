#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
HELPER="$ROOT/scripts/preflight-build.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

FAKE_REPO="$TMP/fake-repo"
FAKE_BIN="$TMP/bin"
NITRO="$TMP/nitro"
mkdir -p "$FAKE_REPO/vendor/nsmb-coop" "$FAKE_BIN" "$NITRO/include"
: > "$FAKE_REPO/vendor/nsmb-coop/.git"

# A controlled git shim reports only the disposable fixture paths and the
# pinned source revision. It does not access or modify a real Git repository.
cat > "$FAKE_BIN/git" <<'GIT'
#!/usr/bin/env bash
set -eu
if [[ "$1" == "rev-parse" && "$2" == "--show-toplevel" ]]; then
  printf '%s\n' "$FAKE_REPO"
elif [[ "$1" == "-C" && "$3" == "rev-parse" && "$4" == "HEAD" ]]; then
  printf '%s\n' "92b1a14d396ecfe900727b129a1bfcdb9b4e8fa5"
else
  exit 90
fi
GIT
chmod +x "$FAKE_BIN/git"

# Supply only ordinary host utilities needed to reach each intended gate.
for tool in bash wc tr dirname basename pwd sha256sum sha1sum md5sum truncate chmod rm; do
  source_path="$(command -v "$tool")"
  ln -sf "$source_path" "$FAKE_BIN/$tool"
done

export FAKE_REPO
export PATH="$FAKE_BIN"
export NSMB_NITRO_ROOT="$NITRO"

pass=0
failures=0

expect_failure() {
  local name="$1" expected="$2"
  shift 2
  local output status
  set +e
  output="$(cd "$FAKE_REPO" && bash "$HELPER" "$@" 2>&1)"
  status=$?
  set -e
  if ((status != 0)) && [[ "$output" == *"$expected"* ]]; then
    printf 'PASS: %s\n' "$name"
    ((pass+=1))
  else
    printf 'FAIL: %s (exit=%s, output=%s)\n' "$name" "$status" "$output" >&2
    ((failures+=1))
  fi
}

expect_failure "missing ROM argument" "ROM path is required."
expect_failure "relative ROM path rejected" "Use an absolute ROM path." --rom relative.nds

printf 'fixture' > "$TMP/dummy.nds"
expect_failure "unsupported variant rejected" "Unsupported language variant" --rom "$TMP/dummy.nds" --variant xx

unset NSMB_NITRO_ROOT
expect_failure "missing private SDK root rejected" "NSMB_NITRO_ROOT is not set." --rom "$TMP/dummy.nds"
export NSMB_NITRO_ROOT="$NITRO"

# With only basic utilities on PATH, the first missing cross-tool must stop
# the helper before any ROM hash or build command is attempted.
expect_failure "missing compiler tool rejected" "Required tool missing from PATH: arm-none-eabi-gcc" --rom "$TMP/dummy.nds"

# Add inert command stubs so tests can reach the size and checksum gates.
for tool in arm-none-eabi-gcc arm-none-eabi-g++ arm-none-eabi-as arm-none-eabi-ld nsmbtool ncpatcher; do
  printf '#!/usr/bin/env bash\nexit 0\n' > "$FAKE_BIN/$tool"
  chmod +x "$FAKE_BIN/$tool"
done

expect_failure "wrong ROM size rejected" "ROM size mismatch" --rom "$TMP/dummy.nds"

truncate -s 33554432 "$TMP/wrong-hash.nds"
expect_failure "wrong ROM checksum rejected" "ROM SHA-256 mismatch." --rom "$TMP/wrong-hash.nds"

printf '\nPreflight fixture tests: %s passed, %s failed.\n' "$pass" "$failures"
((failures == 0))
