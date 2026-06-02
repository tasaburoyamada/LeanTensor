import LSpec
import LeanTensor.Backend.Driver
import LeanTensor.Backend.Compiler

open LSpec LeanTensor.Backend

namespace LeanTensor.Test

def compilerTests : IO (TestSeq) := do
  let shape := [8]
  let addFunc : LLVMFunction := {
    name := "test_add",
    retType := .void,
    args := [(.ptr .double, "a"), (.ptr .double, "b"), (.ptr .double, "out")],
    body := compileAdd "a" "b" "out" (s := shape)
  }
  
  let ir := LLVMFunction.toString addFunc
  
  return group "Physical Compiler Pipeline" $
    test "IR generation not empty" (ir.length > 0) $
    test "contains intrinsic declaration" (ir.contains "declare <8 x double> @llvm.x86.avx512.add.pd.512") $
    test "contains gep instruction" (ir.contains "getelementptr inbounds double") $
    test "contains bitcast instruction" (ir.contains "bitcast double*")

end LeanTensor.Test
