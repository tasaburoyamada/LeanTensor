namespace LeanTensor.Native

@[extern "lean_matmul_native"]
opaque matmulNative (a b : @& FloatArray) (m k n : UInt64) : FloatArray

@[extern "lean_cpu_has_avx512"]
opaque hasAvx512 : Unit → Bool

end LeanTensor.Native
