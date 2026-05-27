-- LeanTensor/Backend/Allocator.lean
namespace LeanTensor.Backend

/--
A 64-byte aligned memory allocator for AVX-512 SIMD operations.
Uses FFI to call posix_memalign for physical memory alignment.
-/
@[extern "leantensor_aligned_alloc"]
opaque alignedAlloc (size : USize) : IO (Ptr Unit)

/--
Wrapper for alignment-aware buffer allocation.
-/
def allocateTensorBuffer (n : Nat) : IO (Ptr Float) := do
  let ptr ← alignedAlloc (USize.ofNat (n * 8)) -- 8 bytes per double
  return (Ptr.ofRaw ptr)

end LeanTensor.Backend
