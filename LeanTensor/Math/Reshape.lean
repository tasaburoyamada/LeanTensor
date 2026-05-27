-- LeanTensor/Math/Reshape.lean
import LeanTensor.Math.Tensor

namespace LeanTensor

/--
Zero-copy reshape.
-/
def reshape {s1 s2 : Shape} (h : s1.prod = s2.prod) (t : Tensor s1) : Tensor s2 :=
  { val := t.val, prop := by rw [← t.prop, h] }

end LeanTensor
