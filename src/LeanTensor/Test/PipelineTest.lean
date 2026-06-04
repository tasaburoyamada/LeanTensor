-- LeanTensor/Test/PipelineTest.lean
import LeanTensor.Math.LLVM
import Compiler
import Driver

namespace Lib.Test

open Lib

def testPipeline : IO Unit := do
  let s : Shape := .cons 8 .nil
  let ir := compileAdd "srcA" "srcB" "dst"
  let func : LLVMFunction := {
    name := "tensor_add_test",
    retType := .void,
    args := [(.ptr .double, "srcA"), (.ptr .double, "srcB"), (.ptr .double, "dst")],
    body := ir
  }
  
  IO.println "Attempting physical compilation via clang..."
  compileToBinary func "tensor_add_test.so"
  IO.println "Physical binary generation successful."

end LeanTensor.Test
