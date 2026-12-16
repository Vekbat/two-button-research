#!/bin/sh
# Run from any directory. Only the build cache for this package is cleaned.
set -eu
cd "$(dirname "$0")"
local_bin="$PWD/../.tools/lean-4.24.0-darwin_aarch64/bin"
if [ -x "$local_bin/lean" ] && [ "$(uname -sm)" = 'Darwin arm64' ]; then
    export PATH="$local_bin:$PATH"
fi
lean --version
lake --version
lake clean
lake build
lake env lean Audit.lean
# Reject diagnostics even if a runtime panic happens to return exit status zero.
out=$(mktemp .lake/replay.XXXXXXXX)
trap 'rm -f "$out"' EXIT
lake env lean --run Replay.lean > "$out" 2>&1 || { cat "$out"; exit 1; }
cat "$out"
if grep -Eq 'PANIC|error:|uncaught exception' "$out"; then exit 1; fi
grep -q '^Kernel replay against Std succeeded' "$out"
