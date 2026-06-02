Math.Tensor
Math.Gguf.Parser
Test.CustomTestFramework

namespace Lib.Test

open Lib LeanTensor.Gguf LeanTensor.Test.CustomTestFramework

def ggufTests : IO TestGroup := do
  let home ← IO.getEnv "HOME"
  let modelPath := System.FilePath.mk (home.getD "/home/pc241139") / "models" / "gemma-4-E4B-it-Q4_K_M.gguf"
  
  if !(← modelPath.pathExists) then
    return (← mkTestGroup "GGUF Metadata Integrity" [
      mkTest "model exists" false
    ])
  
  match (← parseGgufMetadata modelPath.toString) with
  | .ok (header, kvs) =>
    mkTestGroup "GGUF Metadata Integrity" [
      mkTest "magic match" (header.magic == "GGUF"),
      mkTest "version v3" (header.version == 3),
      mkTest "has architecture" (kvs.any (fun (k, _) => k == "general.architecture")),
      mkTest "has tokens" (kvs.any (fun (k, _) => k == "tokenizer.ggml.tokens"))
    ]
  | .error e =>
    mkTestGroup ("GGUF parse success: " ++ e) [
      mkTest "GGUF parse failure" false
    ]

end LeanTensor.Test
