-- LeanTensor/Backend/Compiler.lean
import LeanTensor.Math.Tensor
import LeanTensor.Math.Ops
import LeanTensor.Backend.LLVM

namespace LeanTensor.Backend

/--
Calculates the LLVM stack size needed for a Tensor of shape s.
-/
def getStackSize (s : Shape) : Nat := s.prod

/--
Transpiles a basic Tensor operation into LLVM instructions.
Now uses Shape information to determine loop bounds and memory layout.
-/
def compileAdd {s : Shape} (i1 i2 out : String) : List Instr :=
  let size := getStackSize s
  let v8d := LLVMType.vector .double 8
  [ .comment s!"AVX-512 Optimized addition of {size} elements" ] ++ 
    (List.range (size / 8)).flatMap (fun i => 
      [ .gep .double i1 (i * 8) s!"ptrA_{i}",
        .gep .double i2 (i * 8) s!"ptrB_{i}",
        .gep .double out (i * 8) s!"ptrOut_{i}",
        .bitcast (.ptr .double) (.ptr v8d) s!"ptrA_{i}" s!"vptrA_{i}",
        .bitcast (.ptr .double) (.ptr v8d) s!"ptrB_{i}" s!"vptrB_{i}",
        .bitcast (.ptr .double) (.ptr v8d) s!"ptrOut_{i}" s!"vptrOut_{i}",
        .load v8d s!"vptrA_{i}" (s!"va_{i}"),
        .load v8d s!"vptrB_{i}" (s!"vb_{i}"),
        .vaddpd (s!"res_{i}") (s!"va_{i}") (s!"vb_{i}"),
        .store v8d (s!"res_{i}") s!"vptrOut_{i}" ]
    ) ++ [ .ret_void ]

def compileMul {s : Shape} (i1 i2 out : String) : List Instr :=
  let size := getStackSize s
  let v8d := LLVMType.vector .double 8
  [ .comment s!"AVX-512 Optimized multiplication of {size} elements" ] ++ 
    (List.range (size / 8)).flatMap (fun i => 
      [ .gep .double i1 (i * 8) s!"ptrA_{i}",
        .gep .double i2 (i * 8) s!"ptrB_{i}",
        .gep .double out (i * 8) s!"ptrOut_{i}",
        .bitcast (.ptr .double) (.ptr v8d) s!"ptrA_{i}" s!"vptrA_{i}",
        .bitcast (.ptr .double) (.ptr v8d) s!"ptrB_{i}" s!"vptrB_{i}",
        .bitcast (.ptr .double) (.ptr v8d) s!"ptrOut_{i}" s!"vptrOut_{i}",
        .load v8d s!"vptrA_{i}" (s!"va_{i}"),
        .load v8d s!"vptrB_{i}" (s!"vb_{i}"),
        .vmulpd (s!"res_{i}") (s!"va_{i}") (s!"vb_{i}"),
        .store v8d (s!"res_{i}") s!"vptrOut_{i}" ]
    ) ++ [ .ret_void ]

def compileMatMul {m k n : Shape} (iA iB out : String) : List Instr :=
  [ .comment s!"AVX-512 Optimized MatMul",
    .load (.vector .double 8) iA "va",
    .load (.vector .double 8) iB "vb",
    .load (.vector .double 8) out "vc",
    .vfmaddpd "res" "va" "vb" "vc",
    .store (.vector .double 8) "res" out,
    .ret_void ]

end LeanTensor.Backend
