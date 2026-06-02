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
Simplified for a single fixed shape `s` to avoid Sigma type complications in the physical layer.
-/
structure Tape (s : Shape) where
  values : Array (Tensor s)
  ops : List Op

/--
Performs a backward pass on the tape to compute gradients.
-/
def backward {s : Shape} (tape : Tape s) : Array (Tensor s) :=
  let n := tape.values.size
  -- Initialize gradients with 0
  let initial_grads := tape.values.map (fun _ => { 
    val := Array.mk (List.replicate s.prod 0.0), 
    prop := by simp [Array.size, Shape.prod] 
  })
  
  -- Traverse ops in reverse order
  let rec go (ops : List Op) (gs : Array (Tensor s)) : Array (Tensor s) :=
    match ops with
    | [] => gs
    | op :: rest =>
      match op with
      | .add i1 i2 out =>
        if h : out < gs.size ∧ i1 < gs.size ∧ i2 < gs.size then
          let gout := gs[out]'(h.left)
          let g1 := add (gs[i1]'(h.right.left)) gout
          let g2 := add (gs[i2]'(h.right.right)) gout
          go rest (gs.set! i1 g1 |>.set! i2 g2)
        else
          go rest gs
      | .mul i1 i2 out =>
        if h : out < gs.size ∧ i1 < gs.size ∧ i2 < gs.size ∧ i1 < tape.values.size ∧ i2 < tape.values.size then
          let gout := gs[out]'(h.left)
          let x1 := tape.values[i1]'(h.right.right.right.left)
          let x2 := tape.values[i2]'(h.right.right.right.right)
          let g1 := add (gs[i1]'(h.right.left)) (mul gout x2)
          let g2 := add (gs[i2]'(h.right.right.left)) (mul gout x1)
          go rest (gs.set! i1 g1 |>.set! i2 g2)
        else
          go rest gs
  
  go tape.ops.reverse initial_grads

end LeanTensor.Autograd
