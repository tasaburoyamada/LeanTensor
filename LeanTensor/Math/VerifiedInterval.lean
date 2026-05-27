-- LeanTensor/Math/VerifiedInterval.lean
import Lean

namespace LeanTensor

/--
A numerical interval [low, high] used to bound floating-point values
and their associated rounding errors.
-/
structure Interval where
  low  : Float
  high : Float
  -- Invariant: low must always be less than or equal to high
  h_valid : low ≤ high

namespace Interval

/--
Interval Addition.
[a, b] + [c, d] = [a + c, b + d]
Note: In a strict model, we'd adjust for directed rounding (up/down).
-/
def add (i1 i2 : Interval) : Interval :=
  let l := i1.low + i2.low
  let h := i1.high + i2.high
  have h_valid : l ≤ h := by
    apply add_le_add i1.h_valid i2.h_valid
  { low := l, high := h, h_valid := h_valid }

/--
Theorem: Interval addition is commutative.
-/
theorem add_comm (i1 i2 : Interval) : add i1 i2 = add i2 i1 := by
  apply Interval.ext
  · simp [add]
    apply add_comm
  · simp [add]
    apply add_comm
  · simp [add]
    apply Subsingleton.elim

end Interval

end LeanTensor
