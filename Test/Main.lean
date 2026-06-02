import LSpec
import LeanTensor.Test.OpsTest
import LeanTensor.Test.IndexingTest
import LeanTensor.Test.AutogradTest
import LeanTensor.Test.GgufSuite
import LeanTensor.Test.CompilerEndToEnd

open LSpec LeanTensor.Test

def main (args : List String) : IO UInt32 := do
  let ggufSpec ← ggufTests
  let compilerSpec ← compilerTests
  
  lspecIO (.ofList [
    ("Mathematical Operations", [opsTests]),
    ("Indexing & Bounds", [indexingTests]),
    ("Automatic Differentiation", [autogradTests]),
    ("GGUF Suite", [ggufSpec]),
    ("Compiler Suite", [compilerSpec])
  ]) args
