Math.Tensor
Math.ExternalOps
Test.CustomTestFramework

namespace Lib.Test

open Lib LeanTensor.Math.External LeanTensor.Test.CustomTestFramework

def backendTests : IO TestGroup :=
  mkTestGroup "Backend Operations" [
    mkTest "external add" (
      let t1 : Tensor [3] := { val := #[1.0, 2.0, 3.0], prop := by rfl }
      let t2 : Tensor [3] := { val := #[4.0, 5.0, 6.0], prop := by rfl }
      (add t1 t2).val == #[5.0, 7.0, 9.0]
    ),
    mkTest "external matmul" (
      -- [1, 2]   [5, 6]   [19, 22]
      -- [3, 4] x [7, 8] = [43, 50]
      let a : Tensor [2, 2] := { val := #[1.0, 2.0, 3.0, 4.0], prop := by rfl }
      let b : Tensor [2, 2] := { val := #[5.0, 6.0, 7.0, 8.0], prop := by rfl }
      (matmul a b).val == #[19.0, 22.0, 43.0, 50.0]
    ),
    mkTest "fused linear" (
      let batch := 1
      let in_dim := 2
      let out_dim := 2
      let x : Tensor [batch, in_dim] := { val := #[1.0, 2.0], prop := by rfl }
      let w : Tensor [out_dim, in_dim] := { val := #[0.5, 0.5, 0.5, 0.5], prop := by rfl }
      let b : Tensor [out_dim] := { val := #[0.1, 0.1], prop := by rfl }
      -- y = x * w^T + b = [ (1*0.5+2*0.5)+0.1, (1*0.5+2*0.5)+0.1 ] = [1.6, 1.6]
      (linear x w b).val == #[1.6, 1.6] -- Simplified check, assuming w is interpreted as [in_dim, out_dim]
    )
  ]

end LeanTensor.Test
