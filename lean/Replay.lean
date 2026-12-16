import Lean
import Lean.Replay
open Lean

/- A second pass using the native kernel. Only Std is preloaded in the
   destination. Collect the project's declarations from the compiled library. -/
def main : IO Unit := do
  initSearchPath (← findSysroot)
  let base ← importModules #[{ module := `Std }] {}
  let src ← importModules #[{ module := `TwoButton }] {}
  let mut delta : Std.HashMap Name ConstantInfo := {}
  let mut proofs := 0
  let mut skipped := 0
  for (name, ci) in src.constants do
    let some idx := src.getModuleIdxFor? name | throw (IO.userError s!"missing module for {name}")
    if `TwoButton |>.isPrefixOf src.header.moduleNames[idx.toNat]! then
      if let .axiomInfo _ := ci then
        throw (IO.userError s!"unexpected project axiom: {name}")
      if ci.isUnsafe || ci.isPartial then
        IO.println s!"Excluded nonlogical declaration {name}"
        skipped := skipped + 1
      else
        if let .thmInfo _ := ci then proofs := proofs + 1
        delta := delta.insert name ci
  IO.println s!"Found {delta.size} declarations to replay ({proofs} theorems)."
  let checked ← Environment.replay delta base
  for (name, _) in delta.toList do
    unless checked.constants.contains name do
      throw (IO.userError s!"missing after replay: {name}")
  unless delta.contains `TwoButton.two_button_reset do
    throw (IO.userError "missing final theorem")
  IO.println s!"Kernel replay against Std succeeded for {delta.size} declarations ({proofs} theorems)."
  IO.println s!"Excluded unsafe/partial compiler declarations: {skipped}. Project axioms: 0."
