import LSpec
import LeanTensor.Math.ExternalOps

open LSpec LeanTensor.Math.External

namespace LeanTensor.Test

def backendTests :=
  group "Backend Operations" $
    test "external add" (
      let a := FloatArray.mk #[1.0, 2.0, 3.0]
      let b := FloatArray.mk #[4.0, 5.0, 6.0]
      let res := add a b
      res.toList == [5.0, 7.0, 9.0]
    ) $
    test "external matmul" (
      -- [1, 2]   [5, 6]   [19, 22]
      -- [3, 4] x [7, 8] = [43, 50]
      let a := FloatArray.mk #[1.0, 2.0, 3.0, 4.0]
      let b := FloatArray.mk #[5.0, 6.0, 7.0, 8.0]
      let res := matmul a b 2 2 2
      res.toList == [19.0, 22.0, 43.0, 50.0]
    ) $
    test "fused linear" (
      let x := FloatArray.mk #[1.0, 2.0]
      let w := FloatArray.mk #[0.5, 0.5]
      let b := FloatArray.mk #[0.1, 0.1]
      -- y = x * w + b = [1*0.5+0.1, 2*0.5+0.1] = [0.6, 1.1]
      let res := fused_linear x w b
      res.toList == [0.6, 1.1]
    )

end LeanTensor.Test
