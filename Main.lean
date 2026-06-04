import LeanTensor.Math.Compiler

#compile_native matmul 128 128 128

def main : IO Unit := IO.println "LeanTensor Native Compiler Ready."
