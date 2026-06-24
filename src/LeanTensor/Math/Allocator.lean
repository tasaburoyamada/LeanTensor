-- LeanTensor/Backend/Allocator.lean
namespace LeanTensor.Backend

/--
A 64-byte aligned memory allocator for AVX-512 SIMD operations.
Uses FFI to call posix_memalign for physical memory alignment.
Returns the raw memory address as a USize.
-/
@[extern "leantensor_aligned_alloc"]
opaque alignedAlloc (size : USize) : IO USize

/--
Wrapper for alignment-aware buffer allocation.
Returns the raw memory address.
-/
def allocateTensorBuffer (n : Nat) : IO USize := do
  let addr ← alignedAlloc (USize.ofNat (n * 8)) -- 8 bytes per double
  return addr

end LeanTensor.Backend
