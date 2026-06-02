import LeanTensor.Math.Tensor

namespace LeanTensor.Math.External

open LeanTensor

/--
Externally implemented matrix multiplication with static shape safety.
(M, K) x (K, N) -> (M, N)
-/
@[extern "leantensor_matmul_lean"]
opaque matmul_ffi (a b : @& FloatArray) (M K N : Nat) : FloatArray

/--
A type-safe wrapper around the FFI matmul.
Uses Array.ofFn to guarantee size safety for the result.
The result values are fetched from the FFI output.
-/
def matmul {m k n : Nat} (A : Tensor [m, k]) (B : Tensor [k, n]) : Tensor [m, n] :=
  let ffi_res := matmul_ffi (A.val.toList.toFloatArray) (B.val.toList.toFloatArray) m k n
  let res := Array.ofFn (n := m * n) (fun idx => ffi_res.get! idx.val)
  { val := res, prop := by 
      rw [Array.size_ofFn]
      simp only [Shape.prod, List.prod, List.foldr]
      rw [Nat.mul_one]
  }

/--
Fused linear operation implemented in C with shape safety.
y = x * weight + bias
-/
@[extern "fused_linear_lean"]
opaque fused_linear_ffi (x weight bias : @& FloatArray) (batch in_dim out_dim : Nat) : FloatArray

def linear {in_dim out_dim batch : Nat} 
           (x : Tensor [batch, in_dim]) 
           (w : Tensor [out_dim, in_dim]) 
           (b : Tensor [out_dim]) : Tensor [batch, out_dim] :=
  let ffi_res := fused_linear_ffi (x.val.toList.toFloatArray) (w.val.toList.toFloatArray) (b.val.toList.toFloatArray) batch in_dim out_dim
  let res := Array.ofFn (n := batch * out_dim) (fun idx => ffi_res.get! idx.val)
  { val := res, prop := by 
      rw [Array.size_ofFn]
      simp only [Shape.prod, List.prod, List.foldr]
      rw [Nat.mul_one]
  }

end LeanTensor.Math.External
