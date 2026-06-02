-- LeanTensor/Math/Ops.lean
import LeanTensor.Math.Tensor

namespace LeanTensor

def add {s : Shape} (a b : Tensor s) : Tensor s :=
  { val := Array.zipWith (· + ·) a.val b.val,
    prop := by rw [Array.size_zipWith, a.prop, b.prop, Nat.min_self] }

def sub {s : Shape} (a b : Tensor s) : Tensor s :=
  { val := Array.zipWith (· - ·) a.val b.val,
    prop := by rw [Array.size_zipWith, a.prop, b.prop, Nat.min_self] }

def mul {s : Shape} (a b : Tensor s) : Tensor s :=
  { val := Array.zipWith (· * ·) a.val b.val,
    prop := by rw [Array.size_zipWith, a.prop, b.prop, Nat.min_self] }

def div {s : Shape} (a b : Tensor s) : Tensor s :=
  { val := Array.zipWith (· / ·) a.val b.val,
    prop := by rw [Array.size_zipWith, a.prop, b.prop, Nat.min_self] }

-- Float operations are not strictly commutative/associative due to IEEE 754 precision.
-- In a fully verified setting, we would define a custom equivalence relation (~).

end LeanTensor
