import Lean

namespace LeanTensor.GPU

structure Dim3 where
  x : Nat
  y : Nat
  z : Nat
deriving Inhabited, BEq

structure ThreadID where
  blockIdx : Dim3
  threadIdx : Dim3
  gridDim : Dim3
  blockDim : Dim3
  h_tx : threadIdx.x < blockDim.x
  h_ty : threadIdx.y < blockDim.y
  h_tz : threadIdx.z < blockDim.z

def globalIdx1D (tid : ThreadID) : Nat :=
  tid.blockIdx.x * tid.blockDim.x + tid.threadIdx.x

theorem globalIdx_lt_total (tid : ThreadID) (h_bx : tid.blockIdx.x < tid.gridDim.x) :
  globalIdx1D tid < tid.gridDim.x * tid.blockDim.x := by
  simp [globalIdx1D]
  have h1 : tid.threadIdx.x < tid.blockDim.x := tid.h_tx
  have h2 : tid.blockIdx.x + 1 ≤ tid.gridDim.x := h_bx
  have h3 : (tid.blockIdx.x + 1) * tid.blockDim.x ≤ tid.gridDim.x * tid.blockDim.x := 
    Nat.mul_le_mul_right tid.blockDim.x h2
  have h4 : tid.blockIdx.x * tid.blockDim.x + tid.threadIdx.x < tid.blockIdx.x * tid.blockDim.x + tid.blockDim.x :=
    Nat.add_lt_add_left h1 _
  have h5 : tid.blockIdx.x * tid.blockDim.x + tid.blockDim.x = (tid.blockIdx.x + 1) * tid.blockDim.x := by
    rw [Nat.succ_mul]
  have h6 : tid.blockIdx.x * tid.blockDim.x + tid.threadIdx.x < (tid.blockIdx.x + 1) * tid.blockDim.x := by
    rw [← h5]
    exact h4
  exact Nat.lt_of_lt_of_le h6 h3

end LeanTensor.GPU
