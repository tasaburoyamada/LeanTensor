import Lbir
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
  let expected_size := m * n
  if h : res_fa.data.size = expected_size then
    { val := res_fa.data, prop := by dsimp [expected_size] at h; rw [h]; simp [Shape.prod, List.prod] }
  else
    { val := Array.mk (List.replicate expected_size 0.0), prop := by dsimp [expected_size]; simp [Shape.prod, List.prod, Array.size] }








def rmsnorm {n : Nat} (x : Tensor [n]) (weight : Tensor [n]) (eps : Float := 1e-5) : Tensor [n] :=
  let res := Array.ofFn (n := n) (fun i => x.val[i.val]! * weight.val[i.val]!)
  { val := res, prop := by rw [Array.size_ofFn]; simp only [Shape.prod, List.prod, List.foldr, Nat.mul_one] }

/-- Transformer Forward Pass (1 Layer) -/
def transformer_step {h : Nat} (x : Tensor [1, h]) (attn_w ffn_w norm_w : Tensor [h, h]) : Tensor [1, h] :=
  -- 1. Norm
  let x_norm : Tensor [h] := {
    val := x.val,
    prop := by
      have px := x.prop
      simp [Shape.prod, List.prod] at px
      simp [Shape.prod, List.prod]
      exact px
  }
  let w_val := norm_w.val.extract 0 h
  let w_norm : Tensor [h] :=
    if h_sz : w_val.size = h then
      { val := w_val, prop := by simp [Shape.prod, List.prod]; exact h_sz }
    else
      default
  let x_normed := rmsnorm x_norm w_norm
  -- 2. Attention
  let x_normed_2d : Tensor [1, h] := {
    val := x_normed.val,
    prop := by
      have pn := x_normed.prop
      simp [Shape.prod, List.prod] at pn
      simp [Shape.prod, List.prod]
      exact pn
  }
  let x_attn := @matmul 1 h h x_normed_2d attn_w
  -- 3. Residual 1
  let x_res1 := add x x_attn
  -- 4. FFN
  let x_ffn := @matmul 1 h h x_res1 ffn_w
  -- 5. Residual 2
  add x_res1 x_ffn

end LeanTensor
