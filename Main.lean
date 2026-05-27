import LeanTensor.Examples.Simple
import LeanTensor.Examples.Training
import LeanTensor.Examples.Masterpiece

def main : IO Unit := do
  LeanTensor.Examples.main
  IO.println ""
  LeanTensor.Examples.train_step
  IO.println ""
  LeanTensor.Examples.masterpiece
