Math.Tensor
Math.Ops
Test.CustomTestFramework

namespace Lib.Test

open Lib LeanTensor.Math.Ops LeanTensor.Test.CustomTestFramework

/--
A sequence of tests for element-wise operations using the custom test framework.
-/
def opsTests : IO TestGroup :=
  mkTestGroup "Element-wise Operations" [
    mkTest "addition" (
      let t1 : Tensor [2] := { val := #[1.0, 2.0], prop := by rfl }
      let t2 : Tensor [2] := { val := #[4.0, 5.0], prop := by rfl }
      (add t1 t2).val == #[5.0, 7.0]
    ),
    mkTest "subtraction" (
      let t1 : Tensor [2] := { val := #[5.0, 7.0], prop := by rfl }
      let t2 : Tensor [2] := { val := #[4.0, 5.0], prop := by rfl }
      (sub t1 t2).val == #[1.0, 2.0]
    ),
    mkTest "multiplication" (
      let t1 : Tensor [2] := { val := #[2.0, 3.0], prop := by rfl }
      let t2 : Tensor [2] := { val := #[4.0, 5.0], prop := by rfl }
      (mul t1 t2).val == #[8.0, 15.0]
    ),
    mkTest "division" (
      let t1 : Tensor [2] := { val := #[8.0, 15.0], prop := by rfl }
      let t2 : Tensor [2] := { val := #[4.0, 5.0], prop := by rfl }
      (div t1 t2).val == #[2.0, 3.0]
    )
  ]

end LeanTensor.Test
