namespace LeanTensor.Backend

/--
FFI link to physically set the CPU control register.
-/
@[extern "leantensor_flush_denormals_to_zero"]
opaque flushDenormalsToZeroFFI : IO Unit

/--
Sets the CPU control register to flush denormal numbers to zero.
Physically implemented via MXCSR register manipulation in C.
-/
def flushDenormalsToZero : IO Unit := do
  flushDenormalsToZeroFFI
  IO.println "[Config] Flush-to-zero and Denormals-are-zero modes enabled physically."

end LeanTensor.Backend
