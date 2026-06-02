namespace LeanTensor.Gguf

/-- リトルエンディアンのバイト列を Nat に変換する -/
def bytesToNatLe (bytes : ByteArray) : Nat :=
  let rec loop (acc : Nat) (i : Nat) (j : Nat) : Nat :=
    if j < bytes.size then
      let b := bytes.get! j
      loop (acc + b.toNat * (256 ^ i)) (i + 1) (j + 1)
    else
      acc
  loop 0 0 0

/-- リトルエンディアンのバイト列を UInt32 に変換する -/
def bytesToUInt32Le (bytes : ByteArray) : UInt32 :=
  UInt32.ofNat (bytesToNatLe bytes)

/-- リトルエンディアンのバイト列を UInt64 に変換する -/
def bytesToUInt64Le (bytes : ByteArray) : UInt64 :=
  UInt64.ofNat (bytesToNatLe bytes)

/-- 
ByteArray から指定されたバイト数だけ読み込み、オフセットを更新する。
-/
def readBytes (buf : ByteArray) (off : Nat) (len : Nat) : Option (ByteArray × Nat) :=
  if off + len <= buf.size then
    let slice := buf.extract off (off + len)
    some (slice, off + len)
  else
    none

/-- GGUF 形式の文字列（length: uint64 + UTF-8）を読み込む -/
def readGgufString (buf : ByteArray) (off : Nat) : Option (String × Nat) := do
  let (lenBytes, off1) ← readBytes buf off 8
  let len := bytesToNatLe lenBytes
  let (strBytes, off2) ← readBytes buf off1 len
  some (String.fromUTF8! strBytes, off2)

end LeanTensor.Gguf
