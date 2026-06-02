import LSpec
import LeanTensor.Math.Gguf.Parser

open LSpec LeanTensor.Gguf

namespace LeanTensor.Test

def ggufTests : IO (TestSeq) := do
  let home ← IO.getEnv "HOME"
  let modelPath := System.FilePath.mk (home.getD "/home/pc241139") / "models" / "gemma-4-E4B-it-Q4_K_M.gguf"
  
  if !(← modelPath.pathExists) then
    return test "GGUF model exists" false
  
  match (← parseGgufMetadata modelPath.toString) with
  | .ok (header, kvs) =>
    return group "GGUF Metadata Integrity" $
      test "magic match" (header.magic == "GGUF") $
      test "version v3" (header.version == 3) $
      test "has architecture" (kvs.any (fun (k, _) => k == "general.architecture")) $
      test "has tokens" (kvs.any (fun (k, _) => k == "tokenizer.ggml.tokens"))
  | .error e =>
    return test ("GGUF parse success: " ++ e) false

end LeanTensor.Test
