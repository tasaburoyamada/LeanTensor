import LSpec
import LeanTensor

open LSpec

namespace LeanTensor.Test

/--
A sequence of tests for element-wise operations using LSpec.
-/
def opsTests :=
  group "Element-wise Operations" $
    test "addition" (
      let t1 : Tensor := { val := #[1.0, 2.0], shape := [2], prop := by native_decide }
      let t2 : Tensor := { val := #[4.0, 5.0], shape := [2], prop := by native_decide }
      (add t1 t2 (by rfl)).val == #[5.0, 7.0]
    ) $
    test "subtraction" (
      let t1 : Tensor := { val := #[5.0, 7.0], shape := [2], prop := by native_decide }
      let t2 : Tensor := { val := #[4.0, 5.0], shape := [2], prop := by native_decide }
      (sub t1 t2 (by rfl)).val == #[1.0, 2.0]
    ) $
    test "multiplication" (
      let t1 : Tensor := { val := #[2.0, 3.0], shape := [2], prop := by native_decide }
      let t2 : Tensor := { val := #[4.0, 5.0], shape := [2], prop := by native_decide }
      (mul t1 t2 (by rfl)).val == #[8.0, 15.0]
    ) $
    test "division" (
      let t1 : Tensor := { val := #[8.0, 15.0], shape := [2], prop := by native_decide }
      let t2 : Tensor := { val := #[4.0, 5.0], shape := [2], prop := by native_decide }
      (div t1 t2 (by rfl)).val == #[2.0, 3.0]
    )

end LeanTensor.Test
