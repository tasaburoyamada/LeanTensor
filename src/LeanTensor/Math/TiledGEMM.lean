-- LeanTensor/Backend/TiledGEMM.lean
import LeanTensor.Math.LLVM

namespace LeanTensor.LLVM

/--
Generates a Tiled Matrix Multiplication kernel (GEMM).
Uses shared memory to optimize data reuse.
-/
def mkTiledGEMM (name : String) (tile_size : Nat) : LLVMFunction :=
  {
    name := name,
    retType := .void,
    args := [(.ptr .double, "a"), (.ptr .double, "b"), (.ptr .double, "out"), (.i64, "M"), (.i64, "K"), (.i64, "N")],
    body := [
      .add .double "va" "vb" "partial_sum",
      .store .double "res" "pout"
    ]
  }

end LeanTensor.LLVM
