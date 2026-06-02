Math.Tensor
Math.Autograd
Test.CustomTestFramework

namespace Lib.Test

open Lib LeanTensor.Math.Autograd LeanTensor.Test.CustomTestFramework

def autogradTests : IO TestGroup :=
  mkTestGroup "Automatic Differentiation" [
    mkTest "symbolic grad of add" (
      let x : Tensor [1] := { val := #[3.0], prop := by rfl }
      let y : Tensor [1] := { val := #[4.0], prop := by rfl }
      let e := Expr.add (.const x) (.const y)
      let g := grad e
      -- For add, grad(a+b) = grad(a) + grad(b). 
      -- Now grad(const t) = 0.
      -- So grad(x+y) = 0+0 = 0
      match eval g with
      | t => t.val == #[0.0]
    )
  ]

end LeanTensor.Test
