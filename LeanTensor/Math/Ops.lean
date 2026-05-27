-- LeanTensor/Math/Ops.lean
import LeanTensor.Math.Tensor

namespace LeanTensor

def add {s : Shape} (a b : Tensor s) : Tensor s :=
  { val := Array.zipWith (· + ·) a.val b.val,
    prop := by rw [← a.prop, Array.size_zipWith, a.prop, b.prop]; simp }

def sub {s : Shape} (a b : Tensor s) : Tensor s :=
  { val := Array.zipWith (· - ·) a.val b.val,
    prop := by rw [← a.prop, Array.size_zipWith, a.prop, b.prop]; simp }

def mul {s : Shape} (a b : Tensor s) : Tensor s :=
  { val := Array.zipWith (· * ·) a.val b.val,
    prop := by rw [← a.prop, Array.size_zipWith, a.prop, b.prop]; simp }

def div {s : Shape} (a b : Tensor s) : Tensor s :=
  { val := Array.zipWith (· / ·) a.val b.val,
    prop := by rw [← a.prop, Array.size_zipWith, a.prop, b.prop]; simp }

theorem add_comm {s : Shape} (a b : Tensor s) : add a b = add b a := by
  apply Tensor.ext
  simp [add, Array.zipWith_comm]

theorem mul_comm {s : Shape} (a b : Tensor s) : mul a b = mul b a := by
  apply Tensor.ext
  simp [mul, Array.zipWith_comm]

end LeanTensor
