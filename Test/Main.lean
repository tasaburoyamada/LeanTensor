import LSpec
import LeanTensor.Test.OpsTest
import LeanTensor.Test.IndexingTest
import LeanTensor.Test.ShapeTest
import LeanTensor.Test.BackendTest
import LeanTensor.Test.AutogradTest
import LeanTensor.Test.GPUTest

open LSpec LeanTensor.Test

def main (args : List String) : IO UInt32 :=
  lspecIO (.ofList [
    ("Ops", [opsTests]),
    ("Indexing", [indexingTests]),
    ("Shape", [shapeTests]),
    ("Backend", [backendTests]),
    ("Autograd", [autogradTests]),
    ("GPU", [gpuTests])
  ]) args
