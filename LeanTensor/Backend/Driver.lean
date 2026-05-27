-- LeanTensor/Backend/Driver.lean
import LeanTensor.Backend.LLVM
import LeanTensor.Backend.Compiler

namespace LeanTensor.Backend

/--
A physical compiler driver that invokes system clang to generate native binaries.
This bridges the gap between Lean-generated IR and hardware execution.
-/
def compileToBinary (func : LLVMFunction) (outputPath : String) : IO Unit := do
  let irPath := outputPath ++ ".ll"
  IO.FS.writeFile irPath (LLVMFunction.toString func)
  
  -- Invoke system clang to perform physical compilation (Target: x86_64, AVX-512)
  let cmd := "clang"
  let args := #[irPath, "-o", outputPath, "-mavx512f", "-O3", "-shared", "-fPIC"]
  
  let exitCode ← IO.Process.spawn { cmd := cmd, args := args } >>= fun p => p.wait
  if exitCode != 0 then
    throw <| IO.userError "Physical compilation failed."
  else
    IO.println s!"Physical binary generated at: {outputPath}"

end LeanTensor.Backend
