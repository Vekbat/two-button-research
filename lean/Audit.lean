import Lean
import TwoButton
open TwoButton

#print TwoButton.step
#print TwoButton.run
#print TwoButton.Resets
#print TwoButton.HasThreshold
#check @two_button_reset
#check @target_bounds
#check @target_threshold
#print axioms run_append
#print axioms even_impossible
#print axioms odd_resets
#print axioms odd_length
#print axioms odd_count_A
#print axioms odd_count_B
#print axioms preimage_A
#print axioms preimage_A_cross
#print axioms preimage_B
#print axioms Cert.rotate
#print axioms Cert.cross
#print axioms Cert.compress
#print axioms fiber_certificate
#print axioms full_arc
#print axioms target_bounds
#print axioms letter_bounds
#print axioms count_letters
#print axioms synchronizing_iff
#print axioms lower_bound
#print axioms exact_threshold
#print axioms two_button_reset
#print axioms target_threshold

-- Check transitive dependencies of all project theorems, including generated ones.
open Lean in
run_cmd do
  let env ← getEnv
  let allowed := [`propext, `Classical.choice, `Quot.sound]
  let mut count := 0
  for (name, ci) in env.constants do
    if let .thmInfo _ := ci then
      if let some idx := env.getModuleIdxFor? name then
        if `TwoButton |>.isPrefixOf env.header.moduleNames[idx.toNat]! then
          for ax in ← Lean.collectAxioms name do
            unless allowed.contains ax do
              throwError "Disallowed axiom {ax} used in {name}"
          count := count + 1
  unless count > 0 do throwError "No project theorems found"
  logInfo m!"Transitive axiom allowlist passed for {count} project theorems."
