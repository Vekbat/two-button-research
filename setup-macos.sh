#!/bin/bash
# Optional, only for Apple silicon. Stages and verifies the two official archives.
set -euo pipefail
cd "$(dirname "$0")"
if [[ "$(uname -sm)" != "Darwin arm64" ]]; then
  echo "This helper targets Apple silicon. See README.md for other systems." >&2
  exit 1
fi
command -v zstd >/dev/null || { echo "zstd is needed to unpack Lean." >&2; exit 1; }
mkdir -p .tools
work=$(mktemp -d .tools/download.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
fetch_archive() {
  curl --fail --location --silent --show-error --retry 3 "$1" -o "$work/$2"
  printf '%s  %s\n' "$3" "$work/$2" | shasum -a 256 -c -
}
lean_dir=lean-4.24.0-darwin_aarch64
if [[ ! -e ".tools/$lean_dir" ]]; then
  fetch_archive "https://github.com/leanprover/lean4/releases/download/v4.24.0/$lean_dir.tar.zst" \
    lean.tar.zst 17ee554702c199fc03f37b1c3708245671c93f5d932dcff55a03fa6cdb5e5adf
  zstd -dc "$work/lean.tar.zst" | tar -xmf - -C "$work"
  mv "$work/$lean_dir" .tools/
fi
if [[ ! -e .tools/tectonic ]]; then
  fetch_archive 'https://github.com/tectonic-typesetting/tectonic/releases/download/tectonic%400.17.0/tectonic-0.17.0-aarch64-apple-darwin.tar.gz' \
    tectonic.tar.gz a3f1cac7c5678f01661a92212f58480ae3b0634115d880dbc59e2953ded45667
  tar -xzmf "$work/tectonic.tar.gz" -C "$work"
  mv "$work/tectonic" .tools/
fi
".tools/$lean_dir/bin/lean" --version | grep '4.24.0'
.tools/tectonic --version | grep '0.17.0'
