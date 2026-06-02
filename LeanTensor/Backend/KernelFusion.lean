import LeanTensor.Math.Autograd

namespace LeanTensor.Backend

/--
Identifies sub-graphs that can be fused into a single kernel.
-/
def findFusible {s : Shape} (e : LeanTensor.Autograd.Expr s) : List (LeanTensor.Autograd.Expr s) :=
  match e with
  | .add a b => [e] 
  | .mul a b => [e]
  | .const _ => []

end LeanTensor.Backend
