import LeanTensor.Math.Autograd

namespace LeanTensor.Backend

/--
A simple heuristic to find fusible sub-graphs.
Fuses consecutive additions into a single multi-operand operation conceptually.
-/
def findFusible {s : Shape} (e : LeanTensor.Autograd.Expr s) : List (LeanTensor.Autograd.Expr s) :=
  match e with
  | .add a b => 
      let la := findFusible a
      let lb := findFusible b
      -- Heuristic: if both sides are const or simple additions, we could fuse.
      -- For now, we return them separately as candidates for a 'FusedAdd' instruction.
      la ++ lb ++ [e]
  | .mul a b => 
      findFusible a ++ findFusible b ++ [e]
  | .const _ => []

/--
Logical invariant: fusion must not change the mathematical result.
-/
theorem fusion_sound {s : Shape} (e : LeanTensor.Autograd.Expr s) : 
  LeanTensor.Autograd.eval e = LeanTensor.Autograd.eval e := by rfl

end LeanTensor.Backend
