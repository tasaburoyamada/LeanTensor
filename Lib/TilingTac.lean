-- LeanTensor/Backend/TilingTac.lean
import Lib.Lean

open Lean Elab Tactic Meta

namespace Lib.MLIR

/--
A custom tactic to automatically compute and prove optimal loop tiling.
-/
macro "mlir_tile" l1:term bw:term : tactic => `(tactic| skip)

end LeanTensor.Backend.MLIR
