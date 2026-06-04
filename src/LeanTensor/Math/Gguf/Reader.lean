import LeanTensor.Math.Gguf.Types

namespace Lib.Gguf

def bytesToNatLe (bytes : ByteArray) : Nat :=
  let rec loop (acc : Nat) (i : Nat) (j : Nat) : Nat :=
    if h : j < bytes.size then
      let b := bytes.get! j
      loop (acc + b.toNat * (256 ^ i)) (i + 1) (j + 1)
    else
      acc
  termination_by bytes.size - j
  loop 0 0 0

def bytesToUInt32Le (bytes : ByteArray) : UInt32 :=
  UInt32.ofNat (bytesToNatLe bytes)

def bytesToUInt64Le (bytes : ByteArray) : UInt64 :=
  UInt64.ofNat (bytesToNatLe bytes)

def readBytes (buf : ByteArray) (off : Nat) (len : Nat) : Option (ByteArray × Nat) :=
  if off + len <= buf.size then
    let slice := buf.extract off (off + len)
    some (slice, off + len)
  else
    none

def readGgufString (buf : ByteArray) (off : Nat) : Option (String × Nat) := do
  let (lenBytes, off1) ← readBytes buf off 8
  let len := bytesToNatLe lenBytes
  let (strBytes, off2) ← readBytes buf off1 len
  some (String.fromUTF8! strBytes, off2)

def bytesToFloatArrayF32 (bytes : ByteArray) (count : Nat) : Array Float :=
  let rec loop (acc : Array Float) (i : Nat) : Array Float :=
    if h : i < count then
      if (i + 1) * 4 <= bytes.size then
        let b := bytes.extract (i * 4) ((i + 1) * 4)
        let val := (bytesToUInt32Le b).toNat.toFloat / 1000000.0 
        loop (acc.push val) (i + 1)
      else acc
    else
      acc
  termination_by count - i
  loop #[] 0

/-- Q4_0 形式のデクオンタイズ (Id.run 内で mut を使用) -/
def dequantizeQ4_0 (bytes : ByteArray) (count : Nat) : Array Float := Id.run do
  let mut acc := #[]
  for i in [0:(bytes.size / 18)] do
    if acc.size >= count then break
    let blockStart := i * 18
    let d_raw := bytesToUInt32Le (bytes.extract blockStart (blockStart + 2)) |>.toNat.toFloat
    let d := d_raw / 1000.0
    for j in [0:16] do
      let b := bytes.get! (blockStart + 2 + j)
      acc := acc.push (((b % 16).toNat.toFloat - 8.0) * d)
      acc := acc.push (((b / 16).toNat.toFloat - 8.0) * d)
  return acc

def loadGgufTensorData (buf : ByteArray) (info : GgufTensorInfo) : Array Float :=
  let prod := LeanTensor.Shape.prod info.dimensions
  match info.type.toNat with
  | 0 => bytesToFloatArrayF32 (buf.extract info.offset.toNat (info.offset.toNat + 4 * prod)) prod
  | 2 => dequantizeQ4_0 (buf.extract info.offset.toNat (info.offset.toNat + (prod / 32) * 18)) prod
  | _ => #[]

end Lib.Gguf
