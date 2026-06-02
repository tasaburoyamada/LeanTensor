import LeanTensor.Math.Tensor
import LeanTensor.Math.Ops

namespace LeanTensor.Ecosystem

/--
A simplified Safetensors header info.
-/
structure TensorMetadata where
  name : String
  shape : Shape
  offset_start : Nat
  offset_end : Nat

@[extern "leantensor_bitcast_u64_f64"]
opaque bitcastU64ToF64 (bits : UInt64) : Float

/--
Decodes a Float64 from 8 bytes in little-endian format.
Uses physical bitcasting via C FFI for IEEE754 correctness.
-/
def decodeFloat64 (bytes : ByteArray) (off : Nat) : Float := Id.run do
  if off + 8 > bytes.size then return 0.0
  let mut bits : UInt64 := 0
  for i in [0:8] do
    let b := bytes.get! (off + i)
    bits := bits + b.toNat.toUInt64 * (256 ^ i).toUInt64
  bitcastU64ToF64 bits

/--
Loads a Tensor from a raw ByteArray.
Using ofFn for 100% formal size integrity.
-/
def loadFromBytes (data : ByteArray) (md : TensorMetadata) : Option (Tensor md.shape) :=
  let size := md.offset_end - md.offset_start
  let num_floats := size / 8
  if h_size : md.shape.prod = num_floats then
    let res := Array.ofFn (n := num_floats) (fun i => decodeFloat64 data (md.offset_start + i.val * 8))
    have h_res : res.size = md.shape.prod := by
      rw [Array.size_ofFn]
      exact h_size.symm
    some { val := res, prop := h_res }
  else
    none

@[extern "leantensor_mmap_load"]
opaque mmapLoad (path : String) : IO (Option (ByteArray × List TensorMetadata))

end LeanTensor.Ecosystem
