import LeanTensor.Math.Gguf.Types
import LeanTensor.Math.Gguf.Reader

namespace Lib.Gguf

/-- GGUF メタデータの値を再帰的に読み込む -/
partial def readMetadataValue (buf : ByteArray) (off : Nat) (type : UInt32) : Option (MetadataValue × Nat) := do
  match type.toNat with
  | 0 => -- UINT8
    let (b, next) ← readBytes buf off 1
    return (.uint8 (b.get! 0), next)
  | 1 => -- INT8
    let (b, next) ← readBytes buf off 1
    return (.int8 (b.get! 0).toNat, next)
  | 2 => -- UINT16
    let (b, next) ← readBytes buf off 2
    return (.uint16 (bytesToUInt32Le b |>.toNat |>.toUInt16), next)
  | 4 => -- UINT32
    let (b, next) ← readBytes buf off 4
    return (.uint32 (bytesToUInt32Le b), next)
  | 5 => -- INT32
    let (b, next) ← readBytes buf off 4
    return (.int32 (bytesToUInt32Le b |>.toNat), next)
  | 6 => -- FLOAT32
    let (_, next) ← readBytes buf off 4
    return (.float32 0.0, next)
  | 7 => -- BOOL
    let (b, next) ← readBytes buf off 1
    return (.bool (b.get! 0 != 0), next)
  | 8 => -- STRING
    let (s, next) ← readGgufString buf off
    return (.string s, next)
  | 9 => -- ARRAY
    let (innerTypeBytes, next1) ← readBytes buf off 4
    let innerType := bytesToUInt32Le innerTypeBytes
    let (countBytes, next2) ← readBytes buf next1 8
    let count := bytesToNatLe countBytes
    let mut elements := #[]
    let mut currentOff := next2
    for _ in [0:count] do
      let (val, next3) ← readMetadataValue buf currentOff innerType
      elements := elements.push val
      currentOff := next3
    return (.array innerType elements, currentOff)
  | 10 => -- UINT64
    let (b, next) ← readBytes buf off 8
    return (.uint64 (bytesToUInt64Le b), next)
  | 11 => -- INT64
    let (b, next) ← readBytes buf off 8
    return (.int64 (bytesToNatLe b), next)
  | 12 => -- FLOAT64
    let (_, next) ← readBytes buf off 8
    return (.float64 0.0, next)
  | _ => none

/-- GGUF ファイルの先頭からメタデータを全件パースする -/
partial def parseGgufMetadata (path : String) : IO (Except String (GgufHeader × List (String × MetadataValue))) := do
  let handle ← IO.FS.Handle.mk path .read
  let buf ← handle.read (1024 * 1024 * 10)
  
  if buf.size < 24 then
    return .error "File too small for GGUF header"

  let magicBytes := buf.extract 0 4
  let magic := String.fromUTF8! magicBytes
  if magic != "GGUF" then
    return .error s!"Invalid GGUF magic: {magic}"
  
  let version := bytesToUInt32Le (buf.extract 4 8)
  let tensorCount := bytesToUInt64Le (buf.extract 8 16)
  let metadataCount := bytesToUInt64Le (buf.extract 16 24)
  
  let header := { magic := magic, version := version, tensorCount := tensorCount, metadataCount := metadataCount }
  
  let mut off := 24
  let mut kvs := []
  
  for _ in [0:metadataCount.toNat] do
    match readGgufString buf off with
    | some (key, next1) =>
        match readBytes buf next1 4 with
        | some (typeBytes, next2) =>
            let type := bytesToUInt32Le typeBytes
            match readMetadataValue buf next2 type with
            | some (val, next3) =>
                kvs := (key, val) :: kvs
                off := next3
            | none => break
        | none => break
    | none => break

  return .ok (header, kvs.reverse)

/-- GGUF テンソルの情報を読み込む -/
def readTensorInfo (buf : ByteArray) (off : Nat) : Option (GgufTensorInfo × Nat) := do
  let (name, off1) ← readGgufString buf off
  let (n_dims_bytes, off2) ← readBytes buf off1 4
  let n_dims := bytesToUInt32Le n_dims_bytes |>.toNat
  let mut dims := []
  let mut currentOff := off2
  for _ in [0:n_dims] do
    let (dim_bytes, next) ← readBytes buf currentOff 8
    dims := bytesToNatLe dim_bytes :: dims
    currentOff := next
  let (type_bytes, off3) ← readBytes buf currentOff 4
  let (offset_bytes, off4) ← readBytes buf off3 8
  return ({ name := name, dimensions := dims.reverse, type := bytesToUInt32Le type_bytes, offset := bytesToUInt64Le offset_bytes }, off4)

/-- テンソル情報テーブルを全件パースする -/
def parseGgufTensorInfos (buf : ByteArray) (startOff : Nat) (count : Nat) : List GgufTensorInfo × Nat :=
  let rec loop (acc : List GgufTensorInfo) (off : Nat) (remaining : Nat) : List GgufTensorInfo × Nat :=
    if h : remaining = 0 then (acc.reverse, off)
    else match readTensorInfo buf off with
      | some (info, next) => 
          have : remaining - 1 < remaining := by
            match remaining with
            | 0 => contradiction
            | n + 1 => simp
          loop (info :: acc) next (remaining - 1)
      | none => (acc.reverse, off)
  termination_by remaining
  loop [] startOff count

end Lib.Gguf
