import Lib.Driver
import Lib.Compiler
Test.CustomTestFramework
Math.Shape

namespace Lib.Test

open Lib LeanTensor.Test.CustomTestFramework LeanTensor.Shape

def compilerTests : IO TestGroup := do
  let shape := [8]
  let addFunc : LLVMFunction := {
    name := "test_add",
    retType := .void,
    args := [(.ptr .double, "a"), (.ptr .double, "b"), (.ptr .double, "out")],
    body := compileAdd "a" "b" "out" (s := shape)
  }
  
  let ir := LLVMFunction.toString addFunc
  
  mkTestGroup "Physical Compiler Pipeline" [
    mkTest "IR generation not empty" (ir.length > 0),
    mkTest "contains intrinsic declaration" (ir.contains "declare <8 x double> @llvm.x86.avx512.add.pd.512"),
    mkTest "contains gep instruction" (ir.contains "getelementptr inbounds double"),
    mkTest "contains bitcast instruction" (ir.contains "bitcast double*")
  ]

end LeanTensor.Test
