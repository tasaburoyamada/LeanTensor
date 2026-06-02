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

/--
Matrix Multiplication.
Pure functional implementation using Array.ofFn for 100% formal size integrity.
-/
def matmul {m k n : Nat} (A : Tensor [m, k]) (B : Tensor [k, n]) : Tensor [m, n] :=
  let res := Array.ofFn (n := m * n) (fun idx => Id.run do
    let i := idx.val / n
    let j := idx.val % n
    let mut sum := 0.0
    for l in [0:k] do
      sum := sum + A.val[i * k + l]! * B.val[l * n + j]!
    sum
  )
  { val := res, prop := by 
      simp [Shape.prod]
      exact Array.size_ofFn
  }

end LeanTensor
