-- LeanTensor/Math/Tape.lean
import LeanTensor.Math.Tensor
import LeanTensor.Math.Ops

namespace LeanTensor.Autograd

/--
A primitive operation recorded on the tape.
-/
inductive Op where
  | add (i1 i2 out : Nat)
  | mul (i1 i2 out : Nat)

/--
A computation tape (Wengert List) for reverse-mode AD.
-/
structure Tape where
  values : Array (Σ s : Shape, Tensor s)
  grads : Array (Σ s : Shape, Tensor s)
  ops : List Op

/--
Performs a backward pass on the tape to compute gradients.
Starting from a scalar loss (assumed to be the last value on the tape).
-/
def backward (tape : Tape) : Array Tensor :=
  let n := tape.values.size
  -- Initialize gradients with 0, except the last one (loss gradient = 1)
  let initial_grads := tape.values.map (fun t => { 
    val := (List.replicate t.val.size 0.0).toArray, 
    shape := t.shape, 
    prop := by simp; rw [t.prop] 
  })
  let initial_grads := initial_grads.set! (n - 1) { val := #[1.0], shape := [1], prop := by native_decide }
  
  -- Traverse ops in reverse order
  let rec go (ops : List Op) (gs : Array Tensor) : Array Tensor :=
    match ops with
    | [] => gs
    | op :: rest =>
      match op with
      | .add i1 i2 out =>
        -- dL/dx1 += dL/dout, dL/dx2 += dL/dout
        let gout := gs[out]!
        let h_shape := by 
          rw [gs[i1]!.prop, gout.prop]
        let g1 := add gs[i1]! gout h_shape
        let g2 := add gs[i2]! gout h_shape
        go rest (gs.set! i1 g1 |>.set! i2 g2)
      | .mul i1 i2 out =>
        let gout := gs[out]!
        let x1 := tape.values[i1]!
        let x2 := tape.values[i2]!
        let h_mul := by rw [gout.prop, x2.prop]
        let h_add := by rw [gs[i1]!.prop, gout.prop]
        let g1 := add gs[i1]! (mul gout x2 h_mul) h_add
        let g2 := add gs[i2]! (mul gout x1 h_mul) h_add
        go rest (gs.set! i1 g1 |>.set! i2 g2)
  
  go tape.ops initial_grads

end LeanTensor.Autograd
