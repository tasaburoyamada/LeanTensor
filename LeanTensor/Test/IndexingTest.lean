import LSpec
import LeanTensor

open LSpec

namespace LeanTensor.Test

def indexingTests :=
  group "Indexing Operations" $
    test "get 1D" (
      let t : Tensor := { val := #[1.0, 2.0, 3.0], shape := [3], prop := by native_decide }
      let val := get t [1] (by rfl) (by
        intro k hk
        match k with
        | 0 => simp [t]
        | _ + 1 => contradiction
      )
      val == 2.0
    ) $
    test "get 2D" (
      let t : Tensor := { val := #[1.0, 2.0, 3.0, 4.0, 5.0, 6.0], shape := [2, 3], prop := by native_decide }
      -- Get element at [1, 1] which is 5.0
      let val := get t [1, 1] (by rfl) (by
        intro k hk
        match k with
        | 0 => simp [t]
        | 1 => simp [t]
        | _ + 2 => contradiction
      )
      val == 5.0
    )

end LeanTensor.Test
