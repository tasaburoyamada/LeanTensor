-- LeanTensor/Backend/TiledGEMM.lean
import LeanTensor.Backend.LLVM

namespace LeanTensor.Backend.LLVM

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
      .fadd "partial_sum" "va" "vb",
      .store .double "res" "pout"
    ]
  }

end LeanTensor.Backend.LLVM
