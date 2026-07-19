import LeanTensor.Math.Shape

namespace LeanTensor.Logical

/--
Verifies that shape product preserves the total element count,
which is critical for static shape safety.
-/
theorem shape_prod_nonempty (s : Shape) (h : ∀ x ∈ s, x > 0) : s.prod > 0 := by
  induction s with
  | nil => simp [Shape.prod, List.prod]
  | cons x xs ih =>
    simp [Shape.prod, List.prod]
    have hx : x > 0 := h x (by simp)
    have hxs : ∀ y ∈ xs, y > 0 := fun y hy => h y (by simp [hy])
    have ih_val : List.prod xs > 0 := ih hxs
    exact Nat.mul_pos hx ih_val

end LeanTensor.Logical
