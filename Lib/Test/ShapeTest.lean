import Lib.LSpec
import Lib.LeanTensor

open LSpec

namespace Lib.Test

def shapeTests :=
  group "Shape Operations" $
    test "reshape" (
      let t : Tensor := { val := #[1.0, 2.0, 3.0, 4.0], shape := [4], prop := by native_decide }
      let t2 := reshape t [2, 2] (by rfl)
      t2.shape == [2, 2] && t2.val == #[1.0, 2.0, 3.0, 4.0]
    ) $
    test "slice0" (
      let t : Tensor := { val := #[1.0, 2.0, 3.0, 4.0, 5.0, 6.0], shape := [2, 3], prop := by native_decide }
      -- Slice first row
      let t_row0 := slice0 t 0 1 (by decide)
      -- Slice second row
      let t_row1 := slice0 t 1 1 (by decide)
      t_row0.shape == [1, 3] && t_row0.val == #[1.0, 2.0, 3.0] &&
      t_row1.shape == [1, 3] && t_row1.val == #[4.0, 5.0, 6.0]
    )

end LeanTensor.Test
