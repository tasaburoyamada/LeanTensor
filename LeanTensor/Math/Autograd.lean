import LeanTensor.Math.Tensor
import LeanTensor.Math.Ops

namespace LeanTensor.Autograd

/--
A computation graph node for Tensors.
-/
inductive Expr (s : Shape) where
  | const (t : Tensor s) : Expr s
  | add (a : Expr s) (b : Expr s) : Expr s
  | mul (a : Expr s) (b : Expr s) : Expr s

/--
Evaluates the expression to get the resulting Tensor.
-/
def eval {s : Shape} : Expr s → Tensor s
  | .const t => t
  | .add a b => add (eval a) (eval b)
  | .mul a b => mul (eval a) (eval b)

/--
Creates a Tensor of shape s filled with zeros.
Formally verified for size integrity.
-/
def zeroTensor {s : Shape} : Tensor s :=
  let res := Array.ofFn (n := s.prod) (fun _ => 0.0)
  { val := res, prop := by rw [Array.size_ofFn] }

/--
Computes the gradient of an expression.
Now uses zeroTensor for formally verified constant gradients.
-/
def grad {s : Shape} (e : Expr s) : Expr s :=
  match e with
  | .const _ => .const zeroTensor
  | .add a b => .add (grad a) (grad b)
  | .mul a b => .add (.mul a (grad b)) (.mul (grad a) b)

end LeanTensor.Autograd
