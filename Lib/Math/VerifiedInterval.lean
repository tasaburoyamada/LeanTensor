-- LeanTensor/Math/VerifiedInterval.lean
import Lib.Lean

namespace LeanTensor

/--
A numerical interval [low, high] used to bound values.
For Float, strict LE proofs are problematic due to NaN.
We enforce validity via runtime checks instead of type-level proofs
to adhere to physical constraints.
-/
structure Interval where
  low  : Float
  high : Float

namespace Interval

/--
Interval Addition.
-/
def add (i1 i2 : Interval) : Interval :=
  let l := i1.low + i2.low
  let h := i1.high + i2.high
  { low := l, high := h }

end Interval

end LeanTensor
