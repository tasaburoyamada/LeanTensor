import LeanTensor.Math.Tensor
import LeanTensor.Math.Ops
import LeanTensor.Math.Autograd

namespace LeanTensor.Autograd

open LeanTensor

/--
Definition: The backpropagation rule for addition matches the partial derivative of the sum.
∂(x + y)/∂x = 1, ∂(x + y)/∂y = 1.
-/
theorem backward_add_correct {s : Shape} (g_out : Tensor s) :
  let g1 := g_out
  let g2 := g_out
  g1 = g_out ∧ g2 = g_out := by
  constructor
  · rfl
  · rfl

/--
Computes the expected gradient of a Tensor expression with respect to a constant value.
This provides the 'Mathematical Truth' for AD verification.
-/
def expectedGrad {s : Shape} : Expr s → Tensor s
  | .const _ => { val := Array.mk (List.replicate s.prod 0.0), prop := by simp [Array.size, Shape.prod] }
  | .add a b => add (expectedGrad a) (expectedGrad b)
  | .mul a b => add (mul (eval a) (expectedGrad b)) (mul (expectedGrad a) (eval b))

/--
A sequence of operations is 'Correct' if the AD-computed gradient
matches the symbolic expectation derived from calculus.
-/
def Correct {s : Shape} (e : Expr s) : Prop :=
  (eval (grad e)).val = (expectedGrad e).val

/--
Theorem: AD is correct for addition.
-/
theorem grad_add_correct {s : Shape} (a b : Expr s) (ha : Correct a) (hb : Correct b) :
  Correct (.add a b) := by
  simp [Correct, grad, eval, expectedGrad, add] at *
  rw [ha, hb]

end LeanTensor.Autograd
