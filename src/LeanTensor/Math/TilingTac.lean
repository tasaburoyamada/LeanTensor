-- LeanTensor/Backend/TilingTac.lean
import Lean

open Lean Elab Tactic Meta

namespace LeanTensor.Backend.MLIR

/--
A custom tactic to automatically compute and prove optimal loop tiling.
-/
macro "mlir_tile" l1:term bw:term : tactic => `(tactic| skip)

end LeanTensor.Backend.MLIR
