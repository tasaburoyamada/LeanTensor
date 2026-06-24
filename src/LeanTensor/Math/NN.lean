import LeanTensor.Math.Tensor
import LeanTensor.Math.Ops

namespace LeanTensor.NN

/--
Matrix Multiplication (internal helper).
-/
def matmul_impl {m k n : Nat} (A : Tensor [m, k]) (B : Tensor [k, n]) : Tensor [m, n] :=
  matmul A B

/--
Linear (Dense) Layer.
y = xW^T + b
Physical implementation using ofFn for formal integrity.
-/
def linear {in_dim out_dim batch : Nat} 
           (x : Tensor [batch, in_dim]) 
           (w : Tensor [out_dim, in_dim]) 
           (b : Tensor [out_dim]) : Tensor [batch, out_dim] :=
  let res := Array.ofFn (n := batch * out_dim) (fun idx => Id.run do
    let i := idx.val / out_dim
    let j := idx.val % out_dim
    let mut sum := 0.0
    for l in [0:in_dim] do
      sum := sum + x.val[i * in_dim + l]! * w.val[j * in_dim + l]!
    sum + b.val[j]!
  )
  have h_res : res.size = Shape.prod [batch, out_dim] := by
    rw [Array.size_ofFn]
    simp only [Shape.prod, List.prod, List.foldr]
    rw [Nat.mul_one]
  { val := res, prop := h_res }

/--
Softmax activation along the last dimension.
Implementation: y_i = exp(x_i) / sum(exp(x_j))
Using ofFn for 100% size safety.
-/
def softmax {batch dim : Nat} (t : Tensor [batch, dim]) : Tensor [batch, dim] :=
  let res := Array.ofFn (n := batch * dim) (fun idx => Id.run do
    let i := idx.val / dim
    let j := idx.val % dim
    let mut sum_exp := 0.0
    for k in [0:dim] do
      sum_exp := sum_exp + Float.exp (t.val[i * dim + k]!)
    Float.exp (t.val[i * dim + j]!) / sum_exp
  )
  have h_res : res.size = Shape.prod [batch, dim] := by
    rw [Array.size_ofFn]
    simp only [Shape.prod, List.prod, List.foldr]
    rw [Nat.mul_one]
  { val := res, prop := h_res }

end LeanTensor.NN
