Math.Tensor
Math.Indexing
Test.CustomTestFramework

namespace Lib.Test

open Lib LeanTensor.Math.Indexing LeanTensor.Test.CustomTestFramework

def indexingTests : IO TestGroup :=
  mkTestGroup "Indexing Operations" [
    mkTest "get 1D" (
      let t : Tensor [3] := { val := #[1.0, 2.0, 3.0], prop := by rfl }
      let val := get t [1] (by rfl) (by
        intro k hk
        match k with
        | 0 => simp
        | _ + 1 => contradiction
      )
      val == 2.0
    ),
    mkTest "get 2D" (
      let t : Tensor [2, 3] := { val := #[1.0, 2.0, 3.0, 4.0, 5.0, 6.0], prop := by rfl }
      -- Get element at [1, 1] which is 5.0
      let val := get t [1, 1] (by rfl) (by
        intro k hk
        match k with
        | 0 => simp
        | 1 => simp
        | _ + 2 => contradiction
      )
      val == 5.0
    )
  ]

end LeanTensor.Test
