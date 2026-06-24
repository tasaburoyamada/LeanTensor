-- LeanTensor/Math/IndexProof.lean
import LeanTensor.Math.Tensor
import LeanTensor.Math.GPUModel

namespace LeanTensor.GPU

open LeanTensor

/--
Predicate: A ThreadID is valid for a given Tensor if its global index
is within the bounds of the tensor's underlying array.
-/
def InBounds {s : Shape} (tid : ThreadID) (t : Tensor s) : Prop :=
  globalIdx1D tid < t.val.size

/--
Theorem: If we configure the grid such that (gridDim.x * blockDim.x) equals
the tensor size, every thread with a valid blockIdx is guaranteed to be InBounds.
-/
theorem safe_access {s : Shape} (tid : ThreadID) (t : Tensor s)
  (h_config : tid.gridDim.x * tid.blockDim.x = t.val.size)
  (h_bx : tid.blockIdx.x < tid.gridDim.x) :
  InBounds tid t := by
  simp [InBounds]
  rw [← h_config]
  apply globalIdx_lt_total tid h_bx

/--
A 'Kernel' execution contract.
Guarantees that for a given tensor and configuration, all accesses are safe.
-/
structure KernelConfig {s : Shape} (t : Tensor s) where
  blockDim : Dim3
  gridDim : Dim3
  h_size : gridDim.x * blockDim.x = t.val.size

/--
A verified accessor for a single thread in a kernel.
Returns the element only if it can be proven to be in-bounds.
-/
def getThreadElem {s : Shape} (t : Tensor s) (config : KernelConfig t) (tid : ThreadID) 
                  (h_match_config : tid.blockDim = config.blockDim ∧ tid.gridDim = config.gridDim)
                  (h_bx : tid.blockIdx.x < tid.gridDim.x) : Float :=
  have h_in : InBounds tid t := by
    apply safe_access tid t
    · rw [h_match_config.left, h_match_config.right, config.h_size]
    · exact h_bx
  t.val[globalIdx1D tid]'h_in

end LeanTensor.GPU
