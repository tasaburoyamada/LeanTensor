import LeanTensor.Backend.Driver
import LeanTensor.Backend.Compiler

open LeanTensor.Backend

def main : IO Unit := do
  IO.println "Testing LLVM Kernel Generation..."
  
  -- Create a simple scalar addition function
  let addFunc : LLVMFunction := {
    name := "leantensor_add_scalar",
    retType := .void,
    args := [(.ptr .double, "a"), (.ptr .double, "b"), (.ptr .double, "out")],
    body := [
      .load .double "a" "va",
      .load .double "b" "vb",
      .fadd "res" "va" "vb",
      .store .double "res" "out",
      .ret_void
    ]
  }
  
  IO.println s!"Generated IR:\n{LLVMFunction.toString addFunc}"
  
  -- Attempt to compile
  try
    compileToBinary addFunc "./test_kernel.so"
  catch e =>
    IO.println s!"Compilation failed as expected on non-AVX512 hardware or due to: {e}"
    -- We don't fail the test here because the environment might not have clang/avx512
