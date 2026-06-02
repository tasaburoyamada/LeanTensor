-- LeanTensor/Math/Slicing.lean
import LeanTensor.Math.Tensor
import Mathlib.Data.List.Basic

namespace LeanTensor

/--
Extracts a slice of a Tensor along the first dimension (dimension 0).
The resulting Tensor contains `len` sub-tensors starting from `start`.
-/
def slice0 {s : Shape} (t : Tensor s) (start len : Nat) (h : start + len ≤ s.getD 0 0) : Tensor (len :: s.tail) :=
  let innerSize := Shape.prod s.tail
  let flatStart := start * innerSize
  let flatLen := len * innerSize
  let newVal := t.val.extract flatStart (flatStart + flatLen)
  have newProp : newVal.size = (len :: s.tail).prod := by
    rw [Array.size_extract]
    have h_flat_lt : flatStart + flatLen ≤ t.val.size := by
      rw [t.prop]
      simp [flatStart, flatLen, innerSize, ← Nat.add_mul]
      match h_s : s with
      | [] => 
        simp [List.getD] at h
        simp [Shape.prod]
        omega
      | d :: ds =>
        simp [Shape.prod, List.getD] at h ⊢
        exact Nat.mul_le_mul_right (Shape.prod ds) h
    rw [Nat.min_eq_left h_flat_lt, Nat.add_sub_cancel_left]
    simp [Shape.prod, flatLen, innerSize]
  {
    val := newVal,
    prop := newProp
  }

end LeanTensor
