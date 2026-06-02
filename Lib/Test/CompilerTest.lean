import Lib.Compiler

open Lib

def main : IO Unit := do
  IO.println "Testing MatMul Kernel Generation..."
  
  -- Test MatMul IR Generation with placeholder shapes
  let matmulInstrs := compileMatMul (m := 1) (k := 1) (n := 1) "A" "B" "C"
  let matmulFunc : LLVMFunction := {
    name := "leantensor_matmul_test",
    retType := .void,
    args := [(.ptr .double, "A"), (.ptr .double, "B"), (.ptr .double, "C")],
    body := matmulInstrs
  }
  
  let ir := LLVMFunction.toString matmulFunc
  IO.println s!"Generated MatMul IR:\n{ir}"
  
  -- Output to file for physical verification
  IO.FS.writeFile "matmul_test.ll" ir
  IO.println "Successfully generated matmul_test.ll for physical verification."
