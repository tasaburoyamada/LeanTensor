-- LeanTensor/Math/Slicing.lean
import LeanTensor.Math.Tensor
import Mathlib.Data.List.Basic

namespace LeanTensor

/--
Extracts a slice of a Tensor along the first dimension (dimension 0).
The resulting Tensor contains `len` sub-tensors starting from `start`.
-/
def slice0 (t : Tensor) (start len : Nat) (h : start + len ≤ t.shape.getD 0 0) : Tensor :=
  let innerSize := t.shape.tail.prod
  let flatStart := start * innerSize
  let flatLen := len * innerSize
  let newVal := t.val.extract flatStart (flatStart + flatLen)
  have newProp : (len :: t.shape.tail).prod = newVal.size := by
    rw [Array.size_extract]
    have h_flat_lt : flatStart + flatLen ≤ t.val.size := by
      rw [← t.prop]
      simp [flatStart, flatLen, innerSize, ← Nat.add_mul]
      match h_s : t.shape with
      | [] => 
        simp [h_s, List.prod, List.getD] at h
        simp [List.prod, h_s]
        omega
      | s :: ss =>
        simp [h_s, List.prod, List.getD] at h ⊢
        exact Nat.mul_le_mul_right ss.prod h
    rw [Nat.min_eq_left h_flat_lt, Nat.add_sub_cancel_left]
    simp [List.prod, flatLen, innerSize]
  {
    val := newVal,
    shape := len :: t.shape.tail,
    prop := newProp
  }

end LeanTensor
