-- LeanTensor/Math/Autograd.lean
import LeanTensor.Math.Tensor
import LeanTensor.Math.Ops

namespace LeanTensor.Autograd

/--
A computation graph node for Tensors.
-/
inductive Expr (s : Shape) where
  | const (t : Tensor s) : Expr s
  | add {s1 s2 : Shape} (a : Expr s1) (b : Expr s2) : Expr s
  | mul {s1 s2 : Shape} (a : Expr s1) (b : Expr s2) : Expr s

/--
Evaluates the expression to get the resulting Tensor.
-/
def eval {s : Shape} : Expr s → Tensor s
  | .const t => t
  | .add a b => add (eval a) (eval b)
  | .mul a b => mul (eval a) (eval b)

/--
Computes the gradient of an expression.
Note: Simplified for the current static shape architecture.
-/
def grad {s : Shape} (e : Expr s) : Expr s :=
  match e with
  | .const t => .const t -- Placeholder
  | .add a b => .add (grad a) (grad b)
  | .mul a b => .add (.mul a (grad b)) (.mul (grad a) b)

end LeanTensor.Autograd
