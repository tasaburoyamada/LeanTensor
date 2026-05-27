-- LeanTensor/Math/Tensor.lean
import Mathlib.Algebra.BigOperators.Group.List.Basic
import LeanTensor.Math.Shape

namespace LeanTensor

/--
-/
structure Tensor (s : Shape) where
  val : Array Float
  prop : val.size = s.prod

instance {s : Shape} : Inhabited (Tensor s) where
  default := { val := Array.mkArray s.prod 0.0, prop := Array.size_mkArray s.prod 0.0 }

@[ext]
theorem ext {s : Shape} (a b : Tensor s) (h : a.val = b.val) : a = b := by
  cases a; cases b; simp; assumption


end LeanTensor
