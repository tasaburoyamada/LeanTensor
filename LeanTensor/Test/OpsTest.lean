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
      let t1 : Tensor [2] := { val := #[1.0, 2.0], prop := by rfl }
      let t2 : Tensor [2] := { val := #[4.0, 5.0], prop := by rfl }
      (add t1 t2).val == #[5.0, 7.0]
    ) $
    test "subtraction" (
      let t1 : Tensor [2] := { val := #[5.0, 7.0], prop := by rfl }
      let t2 : Tensor [2] := { val := #[4.0, 5.0], prop := by rfl }
      (sub t1 t2).val == #[1.0, 2.0]
    ) $
    test "multiplication" (
      let t1 : Tensor [2] := { val := #[2.0, 3.0], prop := by rfl }
      let t2 : Tensor [2] := { val := #[4.0, 5.0], prop := by rfl }
      (mul t1 t2).val == #[8.0, 15.0]
    ) $
    test "division" (
      let t1 : Tensor [2] := { val := #[8.0, 15.0], prop := by rfl }
      let t2 : Tensor [2] := { val := #[4.0, 5.0], prop := by rfl }
      (div t1 t2).val == #[2.0, 3.0]
    )

end LeanTensor.Test
