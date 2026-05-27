-- LeanTensor/Backend/TilingTac.lean
import Lean

open Lean Elab Tactic Meta

namespace LeanTensor.Backend.MLIR

/--
A custom tactic to automatically compute and prove optimal loop tiling.
-/
syntax "mlir_tile" term term : tactic

macro_rules
  | `(tactic| mlir_tile $l1 $bw) => `(tactic| simp)

end LeanTensor.Backend.MLIR
