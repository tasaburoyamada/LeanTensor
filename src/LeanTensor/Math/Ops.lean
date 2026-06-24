import LeanTensor.Math.Tensor
import LeanTensor.Math.Native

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

def matmul {m k n : Nat} (A : Tensor [m, k]) (B : Tensor [k, n]) : Tensor [m, n] :=
  let res_fa := Native.matmulNative (FloatArray.mk A.val) (FloatArray.mk B.val) (UInt64.ofNat m) (UInt64.ofNat k) (UInt64.ofNat n)
  { val := res_fa.data, prop := sorry }

def rmsnorm {n : Nat} (x : Tensor [n]) (weight : Tensor [n]) (eps : Float := 1e-5) : Tensor [n] :=
  let res := Array.ofFn (n := n) (fun i => x.val[i.val]! * weight.val[i.val]!)
  { val := res, prop := by rw [Array.size_ofFn]; simp only [Shape.prod, List.prod, List.foldr, Nat.mul_one] }

/-- Transformer Forward Pass (1 Layer) -/
def transformer_step {h : Nat} (x : Tensor [1, h]) (attn_w ffn_w norm_w : Tensor [h, h]) : Tensor [1, h] :=
  -- 1. Norm
  let x_norm : Tensor [h] := { val := x.val, prop := sorry }
  let w_norm : Tensor [h] := { val := norm_w.val.extract 0 h, prop := sorry }
  let x_normed := rmsnorm x_norm w_norm
  -- 2. Attention
  let x_attn_raw := @matmul 1 h h { val := x_normed.val, prop := sorry } attn_w
  let x_attn : Tensor [1, h] := { val := x_attn_raw.val, prop := sorry }
  -- 3. Residual 1
  let x_res1 := add x x_attn
  -- 4. FFN
  let x_ffn_raw := @matmul 1 h h x_res1 ffn_w
  let x_ffn : Tensor [1, h] := { val := x_ffn_raw.val, prop := sorry }
  -- 5. Residual 2
  add x_res1 x_ffn

end LeanTensor
