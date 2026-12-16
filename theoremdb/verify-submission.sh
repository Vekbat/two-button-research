#!/bin/bash
# Run with Lean 4.24.0 on PATH from any directory.
set -euo pipefail
cd "$(dirname "$0")/.."
root="$PWD"
work=$(mktemp -d "${TMPDIR:-/tmp}/two-button-submit.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
cp theoremdb/P2560-submit.lean "$work/Submission.lean"
# The source is a single file here. Select its module and its public root.
sed -e 's/`TwoButton.two_button_reset/`cyclicPairCompressionResetThreshold/g' \
    -e 's/`TwoButton/`Submission/g' lean/Replay.lean > "$work/ReplaySubmission.lean"
cd "$work"
export LEAN_PATH="$work"
lean --version
shasum -a 256 Submission.lean
cmp Submission.lean "$root/theoremdb/P2560-submit.lean"
lean -o Submission.olean Submission.lean
cat > AuditSubmission.lean <<'LEAN'
import Submission
#check cyclicPairCompressionResetThreshold
#print axioms cyclicPairCompressionResetThreshold
#print axioms TwoButton.two_button_reset
#print axioms TwoButton.target_threshold
LEAN
lean AuditSubmission.lean | tee audit.txt
test "$(grep -c 'depends on axioms: \[propext, Classical.choice, Quot.sound\]' audit.txt)" -eq 3
lean --run ReplaySubmission.lean | tee replay.txt
grep -q 'Kernel replay against Std succeeded' replay.txt
