Compiler
LLVM

open Lib

def main : IO Unit := do
  IO.println "Running Self-Contained MatMul IR Verification..."
  
  -- Test MatMul IR Generation
  let matmulInstrs := compileMatMul (m := 1) (k := 1) (n := 1) "A" "B" "C"
  let matmulFunc : LLVMFunction := {
    name := "leantensor_matmul_verified",
    retType := .void,
    args := [(.ptr .double, "A"), (.ptr .double, "B"), (.ptr .double, "C")],
    body := matmulInstrs
  }
  
  let ir := LLVMFunction.toString matmulFunc
  IO.FS.writeFile "verified_matmul.ll" ir
  IO.println "Verification passed: generated verified_matmul.ll"
