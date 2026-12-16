#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p output/pdf
if [ -x .tools/tectonic ] && [ "$(uname -sm)" = 'Darwin arm64' ]; then
    export PATH="$PWD/.tools:$PATH"
fi
export TECTONIC_CACHE_DIR="$PWD/.tools/tex-cache"
tectonic --version | grep -i tectonic
stage=$(mktemp -d output/pdf/build.XXXXXXXX)
trap 'rm -f "$stage/two-button.pdf"; rmdir "$stage"' EXIT
tectonic --outdir "$stage" manuscript/two-button.tex
test -s "$stage/two-button.pdf"
mv "$stage/two-button.pdf" output/pdf/two-button.pdf
