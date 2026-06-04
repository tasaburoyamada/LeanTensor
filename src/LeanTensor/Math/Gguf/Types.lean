import LeanTensor.Math.Shape

namespace Lib.Gguf

/-- GGUF メタデータの値の型定義 -/
inductive MetadataValue where
  | uint8 (v : UInt8)
  | int8 (v : Int)
  | uint16 (v : UInt16)
  | int16 (v : Int)
  | uint32 (v : UInt32)
  | int32 (v : Int)
  | float32 (v : Float)
  | bool (v : Bool)
  | string (v : String)
  | array (type : UInt32) (elements : Array MetadataValue)
  | uint64 (v : UInt64)
  | int64 (v : Int)
  | float64 (v : Float)
deriving Inhabited, Repr

/-- GGUF ヘッダー情報 -/
structure GgufHeader where
  magic : String
  version : UInt32
  tensorCount : UInt64
  metadataCount : UInt64
deriving Inhabited, Repr

end Lib.Gguf

/-- GGUF テンソル情報 -/
structure GgufTensorInfo where
  name : String
  dimensions : List Nat
  type : UInt32
  offset : UInt64
deriving Inhabited, Repr
