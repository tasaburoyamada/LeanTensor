import LSpec
import LeanTensor

open LSpec LeanTensor.Autograd

namespace LeanTensor.Test

def autogradTests :=
  group "Automatic Differentiation" $
    test "d/dx (x * x)" (
      -- f(x) = x * x. df/dx = 2x.
      -- Let x = 3.0. df/dx = 6.0.
      let x_val : Tensor := { val := #[3.0], shape := [1], prop := by native_decide }
      let x_expr := Expr.param "x" x_val
      let f := Expr.mul x_expr x_expr
      let df_dx := grad "x" f
      -- Evaluate gradient
      let res := eval df_dx
      res.val == #[6.0]
    )

end LeanTensor.Test
