-- LeanTensor/Math/ExternalOps.lean
namespace LeanTensor.Math.External

/--
Externally implemented element-wise addition using the generated C backend.
-/
@[extern "leantensor_add_lean"]
opaque add (a b : @& FloatArray) : FloatArray

/--
Externally implemented element-wise subtraction.
-/
@[extern "leantensor_sub_lean"]
opaque sub (a b : @& FloatArray) : FloatArray

/--
Externally implemented element-wise multiplication.
-/
@[extern "leantensor_mul_lean"]
opaque mul (a b : @& FloatArray) : FloatArray

/--
Externally implemented element-wise division.
-/
@[extern "leantensor_div_lean"]
opaque div (a b : @& FloatArray) : FloatArray

/--
Externally implemented matrix multiplication.
(M, K) x (K, N) -> (M, N)
-/
@[extern "leantensor_matmul_lean"]
opaque matmul (a b : @& FloatArray) (M K N : Nat) : FloatArray

/--
Fused linear operation implemented in C.
y = x * weight + bias
-/
@[extern "fused_linear_lean"]
opaque fused_linear (x weight bias : @& FloatArray) : FloatArray

end LeanTensor.Math.External
