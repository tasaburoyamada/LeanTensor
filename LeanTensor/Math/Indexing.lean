-- LeanTensor/Math/Indexing.lean
import LeanTensor.Math.Tensor
import Mathlib.Data.List.Basic

namespace LeanTensor

/--
Computes the flat index for a multi-dimensional index given a shape.
`shape`: [s_1, s_2, ..., s_n]
`indices`: [i_1, i_2, ..., i_n]
Flat index k = i_1 * (s_2 * ... * s_n) + i_2 * (s_3 * ... * s_n) + ... + i_n
-/
def computeFlatIndex : List Nat → List Nat → Nat
  | [], [] => 0
  | _ :: ss, i :: is => i * ss.prod + computeFlatIndex ss is
  | _, _ => 0

/--
Theorem: If all indices are within their respective shape bounds, 
the flat index is within the bounds of the flattened array (shape.prod).
-/
theorem flatIndex_lt_prod (shape : List Nat) (indices : List Nat)
  (h_len : shape.length = indices.length)
  (h_bounds : ∀ k (h : k < shape.length), indices[k]'(h_len ▸ h) < shape[k]'h) :
  computeFlatIndex shape indices < shape.prod := by
  induction shape generalizing indices with
  | nil =>
    match indices with
    | [] =>
      simp [computeFlatIndex, List.prod]
    | _ :: _ => contradiction
  | cons s ss ih =>
    match indices with
    | [] => contradiction
    | i :: is =>
      simp [computeFlatIndex, List.prod]
      have i_lt_s : i < s := by
        let b := h_bounds 0 (Nat.zero_lt_succ _)
        simp at b
        exact b
      have h_len_ss : ss.length = is.length := by
        simp at h_len
        exact h_len
      have is_lt_ss : computeFlatIndex ss is < ss.prod := by
        apply ih is h_len_ss
        intro k hk
        have h_k_plus_1 : k + 1 < (s :: ss).length := by simp [hk]
        let b := h_bounds (k + 1) h_k_plus_1
        simp at b
        exact b
      calc
        i * ss.prod + computeFlatIndex ss is < i * ss.prod + ss.prod := Nat.add_lt_add_left is_lt_ss _
        _ = (i + 1) * ss.prod := by rw [Nat.succ_mul]
        _ ≤ s * ss.prod := Nat.mul_le_mul_right ss.prod i_lt_s

/--
Retrieves an element from the Tensor at the given indices.
Requires:
- `h_len`: Number of indices matches tensor rank.
- `h_bounds`: Each index is within its dimension's size.
-/
def get (t : Tensor) (indices : List Nat) 
        (h_len : t.shape.length = indices.length)
        (h_bounds : ∀ k (h : k < t.shape.length), indices[k]'(h_len ▸ h) < t.shape[k]'h) : Float :=
  let flatIdx := computeFlatIndex t.shape indices
  have h_flat_lt : flatIdx < t.val.size := by
    rw [← t.prop]
    apply flatIndex_lt_prod t.shape indices h_len h_bounds
  t.val[flatIdx]'h_flat_lt

end LeanTensor
